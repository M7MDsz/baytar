"""Deploys a built showcase site (build_site.py --out DIR) to Vercel as a static production deployment.

    VERCEL_TOKEN=... python site/deploy_vercel.py DIR [--project baytar] [--team TEAM_ID] [--go]

Without --go it only lists what would be uploaded and changes nothing. The token comes from the VERCEL_TOKEN environment
variable, is sent only in the Authorization header and is never printed. Nothing is built on Vercel: the files are
served as they are, with DIR/vercel.json for rewrites and headers. --project takes the project's name or id; a name
that does not exist yet becomes a new project.
"""

import argparse
import hashlib
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

API = os.environ.get('VERCEL_API_URL', 'https://api.vercel.com')  # overridable for tests only


def fail(message):
    sys.exit(f'deploy_vercel: {message}')


def site_files(out):
    files = []
    for path in sorted(out.rglob('*')):
        if path.is_file():
            data = path.read_bytes()
            files.append({'file': path.relative_to(out).as_posix(), 'sha': hashlib.sha1(data).hexdigest(),
                          'size': len(data), 'path': path})
    return files


class Vercel:
    def __init__(self, token, team):
        self.token, self.team = token, team

    def request(self, method, path, query=None, body=None, data=None, headers=None):
        query = dict(query or {})
        if self.team:
            query['teamId'] = self.team
        url = f'{API}{path}' + (f'?{urllib.parse.urlencode(query)}' if query else '')
        all_headers = {'Authorization': f'Bearer {self.token}', **(headers or {})}
        if body is not None:
            data = json.dumps(body).encode('utf-8')
            all_headers['Content-Type'] = 'application/json'
        req = urllib.request.Request(url, data=data, method=method, headers=all_headers)
        try:
            with urllib.request.urlopen(req, timeout=600) as response:
                text = response.read().decode('utf-8') or '{}'
                return json.loads(text)
        except urllib.error.HTTPError as error:
            try:
                detail = json.loads(error.read().decode('utf-8')).get('error', {})
            except ValueError:
                detail = {}
            fail(f'{method} {path} failed: HTTP {error.code} {detail.get("code", "")} {detail.get("message", "")}'.strip())

    def upload(self, item):
        self.request('POST', '/v2/files', data=item['path'].read_bytes(),
                     headers={'Content-Type': 'application/octet-stream', 'x-vercel-digest': item['sha'],
                              'Content-Length': str(item['size'])})

    def deploy(self, project, files):
        body = {
            'name': project if not project.startswith('prj_') else 'baytar',
            'target': 'production',
            'files': [{'file': f['file'], 'sha': f['sha'], 'size': f['size']} for f in files],
            'projectSettings': {'framework': None, 'buildCommand': None, 'installCommand': None,
                                'outputDirectory': None, 'devCommand': None},
        }
        if project.startswith('prj_'):
            body['project'] = project
        return self.request('POST', '/v13/deployments', query={'skipAutoDetectionConfirmation': '1'}, body=body)

    def deployment(self, deployment_id):
        return self.request('GET', f'/v13/deployments/{deployment_id}')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('out', type=Path, help='the folder build_site.py made')
    ap.add_argument('--project', default='baytar', help='Vercel project name or id (default: baytar)')
    ap.add_argument('--team', help='team id, when the project belongs to a team')
    ap.add_argument('--go', action='store_true', help='deploy (without it: list only)')
    a = ap.parse_args()

    out = a.out.resolve()
    if not (out / 'index.html').is_file() or not (out / 'app' / 'index.html').is_file():
        fail(f'{out} is not a built site (run site/build_site.py first)')
    if not (out / 'vercel.json').is_file():
        fail(f'{out} has no vercel.json')
    files = site_files(out)
    total = sum(f['size'] for f in files)
    print(f'{len(files)} files, {total / 1_000_000:.1f} MB from {out} to Vercel project {a.project} (production)')
    for f in sorted(files, key=lambda f: -f['size'])[:5]:
        print(f'  {f["size"] / 1_000_000:6.1f} MB  {f["file"]}')
    if not a.go:
        print('List only, nothing deployed. Add --go to deploy.')
        return

    token = os.environ.get('VERCEL_TOKEN', '').strip()
    if not token:
        fail('VERCEL_TOKEN is not set')
    if token.startswith('vck_'):
        fail('VERCEL_TOKEN is an AI Gateway key; deploying needs an access token (Account Settings > Tokens)')
    vercel = Vercel(token, a.team)

    for i, item in enumerate(files, 1):
        vercel.upload(item)
        if i % 20 == 0 or i == len(files):
            print(f'  uploaded {i}/{len(files)}', flush=True)
    created = vercel.deploy(a.project, files)
    print(f'deployment {created.get("id")} created, waiting for it to be ready', flush=True)
    state = created
    for _ in range(120):
        if state.get('readyState') in ('READY', 'ERROR', 'CANCELED'):
            break
        time.sleep(5)
        state = vercel.deployment(created['id'])
    if state.get('readyState') != 'READY':
        fail(f'deployment ended as {state.get("readyState")}: {state.get("errorMessage", "")}')
    aliases = state.get('alias') or []
    print('ready')
    print(f'  deployment: https://{state.get("url")}')
    for alias in aliases:
        print(f'  alias: https://{alias}')


if __name__ == '__main__':
    main()

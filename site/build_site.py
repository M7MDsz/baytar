"""Builds the Baytar showcase site: the page in site/ with the Flutter web app under app/.

    python site/build_site.py --out DIR [--base /baytar/] [--apk FILE | --apk-url URL --apk-size-mb N]

Settings come from the environment (the Pages workflow passes repository secrets):
  SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY  the hosted project, as in env.json
  BAYTAR_DEMO_ACCOUNTS                    {"password": "...", "ar": {"owner": "...", "vet": "...", "admin": "..."},
                                           "en": {...}}: the demo accounts the page shows and ?demo= signs in with
Locally, --env-file env.json can supply the two Supabase values.

The finished folder is checked before the script ends: no source maps, key or config files, secret keys, access
tokens or non-anon JWTs, and only the configured publishable key. Any finding stops the build with an error.
"""

import argparse
import base64
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
SITE = REPO / 'site'
PAGE_FILES = ['index.html', 'site.css', 'site.js']

# What may sit at the top of the published folder.
ALLOWED_TOP = set(PAGE_FILES) | {'app', 'baytar.apk', '.nojekyll'}
FORBIDDEN_NAMES = {'env.json', 'key.properties', 'local.properties', 'google-services.json', 'service-account.json',
                   'baytar-supabase.json', '.env', '.last_build_id'}
FORBIDDEN_SUFFIXES = {'.map', '.jks', '.keystore', '.p12', '.pem', '.key', '.dart'}
SECRET_PATTERNS = [
    ('Supabase secret key', re.compile(rb'sb_secret_[A-Za-z0-9_-]{16,}')),
    ('Supabase access token', re.compile(rb'sbp_[0-9a-f]{32,}')),
    ('GitHub token', re.compile(rb'gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}')),
    ('private key', re.compile(rb'-----BEGIN [A-Z ]*PRIVATE KEY-----')),
    ('Google API key', re.compile(rb'AIza[0-9A-Za-z_-]{35}')),
    ('webhook secret', re.compile(rb'whsec_[A-Za-z0-9+/=]{16,}')),
]
JWT = re.compile(rb'eyJ[A-Za-z0-9_-]{8,}\.eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}')
PUBLISHABLE = re.compile(rb'sb_publishable_[A-Za-z0-9_-]+')


def fail(message):
    sys.exit(f'build_site: {message}')


def settings(env_file):
    values = {}
    if env_file:
        values.update(json.loads(Path(env_file).read_text(encoding='utf-8')))
    for name in ('SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY', 'BAYTAR_DEMO_ACCOUNTS'):
        if os.environ.get(name):
            values[name] = os.environ[name]
    url, key = values.get('SUPABASE_URL', ''), values.get('SUPABASE_PUBLISHABLE_KEY', '')
    if not re.fullmatch(r'https://[a-z0-9]+\.supabase\.co', url):
        fail('SUPABASE_URL must be the project URL, https://<ref>.supabase.co')
    if not key.startswith('sb_publishable_'):
        fail('SUPABASE_PUBLISHABLE_KEY must be the publishable key (sb_publishable_...), never a secret key')
    demo = values.get('BAYTAR_DEMO_ACCOUNTS', '')
    try:
        accounts = json.loads(demo)
        ok = isinstance(accounts.get('password'), str) and all(
            isinstance(accounts.get(lang, {}).get(role), str) for lang in ('ar', 'en') for role in ('owner', 'vet', 'admin'))
    except (ValueError, AttributeError):
        ok = False
    if not ok:
        fail('BAYTAR_DEMO_ACCOUNTS must be JSON with "password" and owner/vet/admin emails under "ar" and "en"')
    return url, key, accounts


def prepare(out):
    """Empties [out] for a rebuild, but only if it holds nothing except an earlier site."""
    if out.exists() and any(out.iterdir()):
        if any(entry.name not in ALLOWED_TOP for entry in out.iterdir()):
            fail(f'{out} holds other files; choose an empty folder')
        shutil.rmtree(out)
    out.mkdir(parents=True)


def build_app(out, base, url, key, accounts, flutter):
    defines = {'SUPABASE_URL': url, 'SUPABASE_PUBLISHABLE_KEY': key,
               'BAYTAR_DEMO_ACCOUNTS': json.dumps(accounts, separators=(',', ':'))}
    tmp = Path(tempfile.mkdtemp(prefix='baytar-site-'))
    try:
        defines_file = tmp / 'defines.json'  # outside the output, deleted below
        defines_file.write_text(json.dumps(defines), encoding='utf-8')
        subprocess.run([flutter, 'build', 'web', '--release', '--base-href', f'{base}app/',
                        f'--dart-define-from-file={defines_file}', '--output', str(out / 'app')],
                       cwd=REPO, check=True)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    (out / 'app' / '.last_build_id').unlink(missing_ok=True)


def json_for_script(value):
    return json.dumps(value, ensure_ascii=False, separators=(',', ':')).replace('</', '<\\/')


def write_page(out, accounts, apk_url, apk_size_mb):
    page = (SITE / 'index.html').read_text(encoding='utf-8')
    page = page.replace('{{DEMO_ACCOUNTS}}', json_for_script(accounts))
    page = page.replace('{{SITE_CONFIG}}', json_for_script({'apkUrl': apk_url, 'apkSizeMb': apk_size_mb}))
    (out / 'index.html').write_text(page, encoding='utf-8', newline='\n')
    for name in PAGE_FILES[1:]:
        shutil.copyfile(SITE / name, out / name)
    (out / '.nojekyll').write_text('', encoding='utf-8')  # GitHub Pages: serve files as they are


def check(out, key):
    """Stops the build if anything in [out] must not be published."""
    problems = []
    for entry in out.iterdir():
        if entry.name not in ALLOWED_TOP:
            problems.append(f'unexpected top-level entry: {entry.name}')
    files = [p for p in out.rglob('*') if p.is_file()]
    for path in files:
        rel = path.relative_to(out).as_posix()
        if path.name in FORBIDDEN_NAMES or path.suffix.lower() in FORBIDDEN_SUFFIXES:
            problems.append(f'forbidden file: {rel}')
        if path.suffix.lower() == '.apk':
            continue  # compressed; built and checked separately
        data = path.read_bytes()
        for label, pattern in SECRET_PATTERNS:
            if pattern.search(data):
                problems.append(f'{label} in {rel}')
        for token in JWT.findall(data):
            try:
                payload = json.loads(base64.urlsafe_b64decode(token.split(b'.')[1] + b'=='))
            except ValueError:
                continue
            if payload.get('role') != 'anon':
                problems.append(f'JWT with role {payload.get("role")!r} in {rel}')
        for found in set(PUBLISHABLE.findall(data)):
            if found.decode() != key:
                problems.append(f'unknown publishable key in {rel}')
    if problems:
        fail('refusing to finish, the site would publish:\n  ' + '\n  '.join(sorted(set(problems))))
    total = sum(p.stat().st_size for p in files)
    return len(files), total


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--out', required=True, type=Path)
    ap.add_argument('--base', default='/baytar/', help='the path the site is served under, with slashes')
    ap.add_argument('--env-file', help='a local env.json with SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY')
    ap.add_argument('--apk', type=Path, help='an APK to publish next to the page as baytar.apk')
    ap.add_argument('--apk-url', help='or a link to an APK published elsewhere')
    ap.add_argument('--apk-size-mb', help='the size shown next to --apk-url')
    ap.add_argument('--flutter', default='flutter', help='the flutter command (3.47.8)')
    a = ap.parse_args()
    if not (a.base.startswith('/') and a.base.endswith('/')):
        fail('--base must start and end with /')
    out = a.out.resolve()
    if out == REPO or (REPO in out.parents and REPO / 'build' not in out.parents):
        fail('--out must be outside the repository (or under build/)')

    flutter = shutil.which(a.flutter) or fail(f'{a.flutter} not found')
    url, key, accounts = settings(a.env_file)
    prepare(out)
    build_app(out, a.base, url, key, accounts, flutter)
    apk_url, apk_size = a.apk_url, a.apk_size_mb
    if a.apk:
        shutil.copyfile(a.apk, out / 'baytar.apk')
        apk_url, apk_size = 'baytar.apk', str(round(a.apk.stat().st_size / 1_000_000))
    write_page(out, accounts, apk_url, apk_size)
    count, total = check(out, key)
    print(f'build_site: {count} files, {total / 1_000_000:.1f} MB in {out}; checks passed')


if __name__ == '__main__':
    main()

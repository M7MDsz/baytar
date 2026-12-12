// Unit tests for the email relay client. No network: run with
//   deno test supabase/functions/_shared/

import { assertEquals } from "jsr:@std/assert@1";
import {
  deliver,
  isDemoAddress,
  type Mail,
  MAX_TRIES,
  readReply,
  type RelayResult,
  SENDER_NAME,
  sendThroughRelay,
} from "./mail_relay.ts";

const mail: Mail = { id: "baytar-test-1", to: "someone@gmail.com", subject: "s", text: "t 123456", html: "<p>h</p>" };
const config = { url: "https://relay.invalid/exec", secret: "s3cret" };

/** A fake fetch that answers from a list and records every request body. */
function fakeFetch(answers: (string | Error)[]) {
  const bodies: string[] = [];
  const fetcher = ((_url: string, init?: RequestInit) => {
    bodies.push(String(init?.body));
    const next = answers.shift() ?? "<html>404</html>";
    if (next instanceof Error) return Promise.reject(next);
    return Promise.resolve(new Response(next, { status: next.startsWith("<") ? 404 : 200 }));
  }) as typeof fetch;
  return { fetcher, bodies };
}

const noSleep = { sleeps: [] as number[] };
function opts(fetcher: typeof fetch) {
  noSleep.sleeps = [];
  return { fetcher, sleep: (ms: number) => (noSleep.sleeps.push(ms), Promise.resolve()) };
}

Deno.test("example.com addresses are demo accounts; real addresses are not", () => {
  assertEquals(isDemoAddress("owner.demo@example.com"), true);
  assertEquals(isDemoAddress(" Reset.Demo@EXAMPLE.com "), true);
  assertEquals(isDemoAddress("a@mail.example.org"), true);
  assertEquals(isDemoAddress("new.owner@gmail.com"), false);
  assertEquals(isDemoAddress("a@notexample.com"), false);
  assertEquals(isDemoAddress("a@example.com.sa"), false);
});

Deno.test("relay replies: sent, duplicate, refused for good, or lost", () => {
  assertEquals(readReply(200, '{"ok":true}'), { kind: "sent", duplicate: false });
  assertEquals(readReply(200, '{"ok":true,"duplicate":true}'), { kind: "sent", duplicate: true });
  assertEquals(readReply(200, '{"ok":false,"error":"daily quota reached"}'), {
    kind: "refused",
    error: "daily quota reached",
  });
  assertEquals(readReply(200, '{"ok":false,"error":"unauthorized"}'), { kind: "refused", error: "unauthorized" });
  assertEquals(readReply(200, '{"ok":false,"error":"bad recipient"}'), { kind: "refused", error: "bad recipient" });
  assertEquals(readReply(200, '{"ok":false}'), { kind: "refused", error: "refused" });
  assertEquals(readReply(200, '{"ok":false,"error":"POST only"}'), { kind: "unknown", error: "answered_as_get" });
  const serverError = "Exception: Ein Serverfehler ist aufgetreten. Bitte versuchen Sie es später erneut.";
  assertEquals(readReply(200, JSON.stringify({ ok: false, error: serverError })), {
    kind: "unknown",
    error: serverError,
  });
  assertEquals(readReply(404, "<html>Not Found</html>"), { kind: "unknown", error: "no_json_reply_404" });
  assertEquals(readReply(200, "null"), { kind: "unknown", error: "odd_reply_200" });
});

Deno.test("nothing is tried without the relay settings", async () => {
  const { fetcher, bodies } = fakeFetch(['{"ok":true}']);
  assertEquals(await sendThroughRelay(mail, {}, opts(fetcher)), { ok: false, error: "relay_not_configured", tries: 0 });
  assertEquals(bodies.length, 0);
});

Deno.test("lost replies are retried with the same message id, and the third try lands", async () => {
  const { fetcher, bodies } = fakeFetch(["<html>404</html>", '{"ok":false,"error":"POST only"}', '{"ok":true}']);
  const r = await sendThroughRelay(mail, config, opts(fetcher));
  assertEquals(r, { ok: true, duplicate: false, tries: 3 });
  assertEquals(bodies.length, 3);
  assertEquals(new Set(bodies).size, 1, "every try sends the same body, so the relay can skip a repeat");
  assertEquals(noSleep.sleeps, [1500, 3000]);
  const sent = JSON.parse(bodies[0]);
  assertEquals(sent, { secret: "s3cret", name: SENDER_NAME, ...mail });
});

Deno.test("a clear refusal is final: no second try", async () => {
  const { fetcher, bodies } = fakeFetch(['{"ok":false,"error":"daily quota reached"}', '{"ok":true}']);
  assertEquals(await sendThroughRelay(mail, config, opts(fetcher)), {
    ok: false,
    error: "daily quota reached",
    tries: 1,
  });
  assertEquals(bodies.length, 1);
});

Deno.test("a Google server error the relay caught is retried with the same id, and the next try lands", async () => {
  const { fetcher, bodies } = fakeFetch([
    '{"ok":false,"error":"Exception: Server error occurred. Please try again later."}',
    '{"ok":true}',
  ]);
  assertEquals(await sendThroughRelay(mail, config, opts(fetcher)), { ok: true, duplicate: false, tries: 2 });
  assertEquals(bodies.length, 2);
  assertEquals(new Set(bodies).size, 1);
});

Deno.test("a retry the relay already sent comes back as a duplicate, which counts as sent", async () => {
  const { fetcher } = fakeFetch(["<html>404</html>", '{"ok":true,"duplicate":true}']);
  assertEquals(await sendThroughRelay(mail, config, opts(fetcher)), { ok: true, duplicate: true, tries: 2 });
});

Deno.test("network errors and timeouts are retried; after MAX_TRIES the last reason is given", async () => {
  const { fetcher, bodies } = fakeFetch([
    new TypeError("connection reset"),
    new DOMException("slow", "TimeoutError"),
    "<html>404</html>",
  ]);
  assertEquals(await sendThroughRelay(mail, config, opts(fetcher)), {
    ok: false,
    error: "no_json_reply_404",
    tries: MAX_TRIES,
  });
  assertEquals(bodies.length, MAX_TRIES);
});

function recorder(result: RelayResult) {
  const relayed: Mail[] = [];
  const outboxed: [string, string, string][] = [];
  return {
    relayed,
    outboxed,
    deps: {
      relay: (m: Mail) => (relayed.push(m), Promise.resolve(result)),
      outbox: (to: string, subject: string, body: string) => (outboxed.push([to, subject, body]), Promise.resolve()),
      log: () => {},
    },
  };
}

Deno.test("demo addresses go to the outbox and are never mailed", async () => {
  const r = recorder({ ok: true, duplicate: false, tries: 1 });
  assertEquals(await deliver({ ...mail, to: "reset.demo@example.com" }, r.deps), { via: "outbox" });
  assertEquals(r.relayed.length, 0);
  assertEquals(r.outboxed, [["reset.demo@example.com", "s", "t 123456"]]);
});

Deno.test("real addresses are mailed through the relay, and not written to the outbox", async () => {
  const r = recorder({ ok: true, duplicate: false, tries: 1 });
  const d = await deliver(mail, r.deps);
  assertEquals(d.via, "relay");
  assertEquals(r.relayed, [mail]);
  assertEquals(r.outboxed.length, 0);
});

Deno.test("a message the relay could not send is kept in the outbox", async () => {
  const r = recorder({ ok: false, error: "daily quota reached", tries: 1 });
  const d = await deliver(mail, r.deps);
  assertEquals(d, { via: "relay", result: { ok: false, error: "daily quota reached", tries: 1 } });
  assertEquals(r.outboxed, [["someone@gmail.com", "s", "t 123456"]]);
});

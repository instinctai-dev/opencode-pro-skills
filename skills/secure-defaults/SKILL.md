---
name: secure-defaults
description: Use at the start of a project and before every deploy. Sets the security defaults before the first line of code, gives the five minute pre-deploy gate, and names the places projects quietly leak. The deep pass is security-hardening-audit and the attack is security-pentest-and-fix; this is what you do so they find less.
---

# Secure by default

Security is a set of defaults, not a phase at the end. This skill is the standing discipline: what is true from the first commit, and what you check before every deploy.

The other three do different jobs. `security-no-secrets` guards a commit. `security-hardening-audit` is the deep 12 point pass before launch. `security-pentest-and-fix` attacks the thing and fixes what breaks. This one exists so those three have less to find.

## Defaults, before the first line of code

- Repo private until the first commit is clean. `.gitignore` written for the stack before `git init`, not after the first accident.
- `.env.example` committed with names and fake values. `.env` never, in any branch, in any history.
- One place for config, validated at boot. A missing required variable stops the app instead of running it half configured.
- The smallest key that works: the public key client-side, the service key server-side only, one key per environment, tokens with an expiry.
- The database denies by default. RLS on at table creation, not added after the first leak. Load `supabase-rls`.
- Auth defaults: email verification on, password length over symbol rules, MFA available, sessions that expire, logout that revokes server-side.
- Two middlewares from day one: one resolves the caller, one checks ownership. A new route gets both or it does not merge.
- Validation at the boundary: a schema per endpoint, unknown fields rejected, a body size cap.
- The framework's escaping left on. No raw HTML from user content, ever. A CSP from the first page, not after the first incident.
- HTTPS only. HSTS once HTTPS is confirmed working. Cookies `HttpOnly; Secure; SameSite`.
- Logs never carry a token, a password, a full card number, or a whole request body on an auth route.
- Error responses say nothing internal: no stack, no SQL, no library version, no file path.
- Dependencies installed from a lockfile, audited in CI, never `latest`.
- Staging with its own keys, and a rule that production data never comes to a laptop.

## The pre-deploy gate, five minutes, every time

```sh
git diff --cached --stat
git diff --cached | rg -i 'secret|token|api[_-]?key|password|BEGIN .*PRIVATE KEY'
rg -l -E 'service_role|sk_live_|sk-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{30,}|ghp_[A-Za-z0-9]{20,}' .next out dist build public 2>/dev/null
curl -sSI https://STAGING/ | rg -i 'strict-transport|content-security|x-frame'
curl -s -o /dev/null -w '%{http_code}\n' https://STAGING/api/admin/users
```

Then confirm, each one out loud:

- no secret, keystore, `.env` or debug flag in the diff
- the build output has no service key and no bot token in it
- every new route has an auth check and an ownership check
- migrations reviewed, and run against a copy with real sized data
- a forced 500 and a 404 show no stack trace
- CORS is still an allowlist, not a wildcard with credentials
- rate limits exist on login, register, reset, OTP and anything paid
- backups exist, and one restore has been tried

If any of these is a no, the deploy does not happen. Say which one and why, rather than shipping and hoping.

## The quiet leaks

The ones that actually bite, in the order they show up:

- A key in the client bundle because it was named `NEXT_PUBLIC_`, `VITE_` or passed with `--dart-define`. The prefix is the disclosure.
- The service key in a Worker variable that an error handler echoes back.
- `.env`, `.git` or a backup archive served by the static host because nothing denied the path.
- A source map published with the build, which hands over the source.
- A storage bucket that is public by default, holding invoices.
- A signed URL with no expiry, forwarded into a group chat.
- An admin panel behind a hidden link instead of a role check.
- A webhook with no signature verification, so anyone can post a fake event.
- A token in a log line, shipped to a log service with a long retention.
- A preview deployment of a private branch, public and unauthenticated.
- An old API version still live, with the old auth.
- A test account with a real role, left in production.
- A free tier project that pauses, then gets claimed by whoever finds it first.

## When you cannot do it now

Write it down as a known gap with a date and a reason, and say it in the report. A security gap that is written down is a decision. One that is not is a surprise waiting for the customer.

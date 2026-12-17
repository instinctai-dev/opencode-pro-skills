---
name: security-hardening-audit
description: Use when hardening an existing project end to end, or when the user asks for a security review before launch. Runs a 12-point audit in order - sessions, secrets, HTTPS, password hashing, database access control, server input validation, parameterised queries, rate limits, admin gating, debug off, dependency CVEs, final test and report - stops before large changes, and ends with a three-part report.
---

# Security hardening audit

This is the deep pass on a project that already exists. For the defaults to set at the start and the five minute gate before every deploy, use `secure-defaults`. To attack the result, use `security-pentest-and-fix`.

Twelve checks, in this order. For each one: inspect, say what you found, fix, verify with a command. Nothing outside these twelve.

## Before you touch code

1. Read the repo: `ls`, `README`, `AGENTS.md`, `package.json` / `pubspec.yaml` / `requirements.txt` / `go.mod`, then `rg -l "login|session|cookie|auth"`.
2. Identify the platform and write it down: hosting (`vercel.json`, `netlify.toml`, `wrangler.toml`, `Dockerfile`, `render.yaml`, `fly.toml`, `firebase.json`, `app.yaml`), and backend (`supabase/config.toml`, `firebase.json`, `prisma/schema.prisma`, `drizzle/`, `server/`, `api/`). A static site has no server-side items to fix - say that instead of inventing a backend.
3. Start `SECURITY-AUDIT.md` with the platform line and the twelve items marked `unknown`. Update it as you go, so the report at the end is a summary and not a memory test.
4. Message the user before the first fix: platform, stack, and the order you will work in. If the site runs on Vercel, Netlify, Cloudflare, Render, Railway, Supabase or Firebase, name it in that first message - several of these twelve are also dashboard settings, not only code.

## Stop rule

Stop and state what you are about to change, and why, before anything large or hard to undo:

- a database migration, or turning on RLS for tables that already hold data
- rewriting the auth or session layer, or changing how passwords are stored
- rewriting git history to remove a leaked secret
- a major-version dependency upgrade
- a change that touches production data, or more than about five files at once

Small localised patches (one middleware, one validation schema, one config value, one query) can go ahead. Still say what you changed and how you proved it.

## 1. Sessions and cookies

Find where the session is created (the login handler), what it stores, how long it lives, and what logout does.

```sh
rg -n "cookie|session|jwt|jose|jsonwebtoken|maxAge|expires|httpOnly|sameSite" -g '!node_modules'
rg -n "localStorage|sessionStorage" src app public
```

All of these must be true:

- `HttpOnly` on the session cookie, so JavaScript cannot read it.
- `Secure` in production.
- `SameSite=Lax` or `Strict`. `None` only when a real cross-site flow needs it, and then also `Secure`.
- An expiry: an idle timeout plus an absolute lifetime. A session that never expires fails this item.
- Logout that invalidates server-side (delete the session row, revoke the token), not only clearing the cookie.
- A new session id on login, so a fixed session id cannot be reused.
- No session token in `localStorage`, in a URL, or in a query string.

Where to set it:

- Next.js App Router: `cookies().set(name, value, { httpOnly: true, secure: process.env.NODE_ENV === 'production', sameSite: 'lax', path: '/', maxAge: 60 * 60 * 24 * 7 })`.
- Express: `app.set('trust proxy', 1)`, then `session({ cookie: { httpOnly: true, secure: true, sameSite: 'lax', maxAge: 7 * 24 * 3600 * 1000 } })`.
- Django: `SESSION_COOKIE_HTTPONLY = True`, `SESSION_COOKIE_SECURE = True`, `SESSION_COOKIE_SAMESITE = 'Lax'`, `SESSION_COOKIE_AGE`.
- Flask: `SESSION_COOKIE_HTTPONLY`, `SESSION_COOKIE_SECURE`, `SESSION_COOKIE_SAMESITE`, `PERMANENT_SESSION_LIFETIME`.
- Supabase Auth: use `@supabase/ssr` so tokens stay in HttpOnly cookies, set JWT expiry and refresh-token reuse detection in the dashboard, sign out on the server with `supabase.auth.signOut()`.
- Firebase: mint a session cookie with the Admin SDK and an `expiresIn`, and call `revokeRefreshTokens(uid)` on logout and password change.

Verify:

```sh
curl -si -X POST https://HOST/api/login -H 'content-type: application/json' -d '{"email":"...","password":"..."}' | grep -i set-cookie
```

The header must show `HttpOnly`, `Secure`, `SameSite` and an expiry, and the same cookie must be rejected after logout.

## 2. API keys and secrets

Nothing secret in client code, in the repo, or in git history. Secrets live in server environment variables only.

```sh
rg -n "api[_-]?key|apikey|secret|token|password|private[_-]?key|service_role" -g '!node_modules' -g '!*.lock'
git ls-files | xargs grep -nEI "(ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{30,}|eyJ[A-Za-z0-9_-]{20,}\.)" 2>/dev/null | head -30
git log -p -S "service_role" --oneline | head -40
git check-ignore -v .env
```

Then check the build output, because that is what the browser actually gets:

```sh
npm run build && rg -l "YOUR_KEY_PREFIX" .next out dist build public 2>/dev/null
```

Rules:

- `.env`, `.env.local`, `*.pem`, `service-account*.json`, keystores in `.gitignore`. Commit `.env.example` with names and fake values.
- A client-exposed prefix is public by definition: `NEXT_PUBLIC_`, `VITE_`, `REACT_APP_`, `PUBLIC_`, and anything passed with `--dart-define` into a web build. Only the Supabase `anon` key (with RLS on) or a Firebase web config belongs there. Never `service_role`, never an admin SDK key.
- Server-side only: Vercel project env, Cloudflare `wrangler secret put NAME`, GitHub Actions secrets, Render/Railway env, Supabase Edge Function secrets, Firebase Functions config.
- If a secret is already in history it is burned: rotate it first, then remove it from history (`git filter-repo`). Deleting the file is not a fix.

Verify: the scan above is clean, the fresh build output contains no key, and `git check-ignore -v .env` prints the ignore rule.

## 3. HTTPS everywhere

Every http request must end on https, and https must be pinned.

```sh
rg -n "http://" -g '!node_modules' -g '!*.lock' | rg -v "localhost|127\.0\.0\.1|w3\.org|schema"
rg -n "Strict-Transport-Security|trust proxy|force_ssl|SECURE_SSL_REDIRECT|https_redirect" -g '!node_modules'
```

- Platform handles the certificate: Vercel and Netlify do it automatically; on Cloudflare turn on "Always Use HTTPS"; on Render and Railway the URL is https by default.
- App-level redirect for anything behind a proxy: Express `app.set('trust proxy', 1)` plus a middleware that 301s `req.secure ? next() : res.redirect(301, 'https://' + req.headers.host + req.originalUrl)`. Next.js: the same check in `middleware.ts`.
- Django `SECURE_SSL_REDIRECT = True` and `SECURE_HSTS_SECONDS = 31536000`; Rails `config.force_ssl = true`; Flask-Talisman `Talisman(app, force_https=True)`.
- Send `Strict-Transport-Security: max-age=31536000; includeSubDomains` once https is confirmed working, not before.
- No mixed content: no `http://` asset, font, or API URL on an https page.

Verify:

```sh
curl -sI http://HOST/ | head -3          # expect 301 or 308 with a Location: https:// URL
curl -sI https://HOST/ | grep -i strict-transport-security
```

## 4. Password hashing

```sh
rg -n "md5|sha1|sha256|createHash|hashlib|bcrypt|argon2|scrypt|pbkdf2|password" -g '!node_modules' | head -40
```

- Accept Argon2id (first choice) or bcrypt with cost 10 or more (12 is better). Nothing else for passwords.
- Never store a password or a reversible encryption of one. Never log one. Never email one.
- Hashing in the browser is not a substitute for hashing on the server.
- Libraries: Node `argon2` or `bcryptjs`; Python `argon2-cffi` or `passlib[bcrypt]`; Go `golang.org/x/crypto/argon2` or `bcrypt`; PHP `password_hash($p, PASSWORD_ARGON2ID)`; Rust `argon2`; Dart `bcrypt` or `pointycastle` on the server only.
- Supabase Auth and Firebase Auth already hash passwords. Do not reimplement login on top of them, and do not copy password columns into your own table.
- Migration without forcing everyone to reset: on the next successful login, verify with the old scheme, then rehash with the new one and save. If the stored value is plaintext or a fast hash you cannot verify against, force a reset for those users and put it in "needs your decision".

Verify: a test that a new registration stores `$argon2id$...` or `$2b$...`, and that an existing user can still log in after the migration.

## 5. Database access control

Every user must only read and write their own rows. Enforce it where the data is, not only in the UI.

Supabase:

```sh
rg -n "service_role|SUPABASE_SERVICE" -g '!node_modules'
```

- RLS enabled on every table in `public`: `alter table public.t enable row level security;`
- A policy per table, for example `create policy "own rows" on public.t for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);`
- `service_role` key on the server only, never in the app bundle, never in a repo.
- Storage buckets private by default, with policies on `storage.objects`.
- Prove it as an anonymous user and as a second user: `curl "https://PROJECT.supabase.co/rest/v1/t?select=*" -H "apikey: $ANON" -H "Authorization: Bearer $ANON"` returns only public rows, never another user's.

Firebase:

- Rules check ownership: `allow read, write: if request.auth != null && request.auth.uid == resource.data.owner;` and on create `request.resource.data.owner == request.auth.uid`.
- Test with the rules simulator, and with the REST API once with a token and once without.

Own backend:

- Every query is scoped to the session user. Search for the pattern that skips it: `findById(req.params.id)`, `get(pk=id)`, `SELECT * FROM t WHERE id = $1` with no owner predicate.
- One helper used everywhere, e.g. `getOwnedRow(userId, id)` that returns 404 when the row is not the user's. 404 is better than 403 here: it does not confirm the row exists.
- Postgres RLS also works for a single app role: `enable row level security`, policies on `current_setting('app.user_id')::uuid`, and `set local app.user_id = ...` per transaction.

Verify: a script with two accounts. User A creates a row; user B requests it by id and must get 404 or 403, on read, update and delete. Keep that script in the repo as a test.

## 6. Server-side input validation

Validate on the server, not only in the form. Type, length, allowed values, shape.

```sh
rg -n "req\.body|req\.query|req\.params|request\.json\(|request\.form|searchParams" -g '!node_modules'
```

- One schema per endpoint: zod or valibot (TypeScript), pydantic (Python), class-validator (NestJS), Joi, or a hand-written validator. Reject unknown keys, do not strip silently.
- Bounds on everything: string max length, number range, enum for fixed choices, array max size, id must match the real id format (uuid).
- Cap the body size (`express.json({ limit: '100kb' })`, or the platform equivalent) so a huge payload cannot exhaust memory.
- Reject control characters and null bytes. Store plain text and escape on output; the framework's own escaping is the defence. If you must accept HTML, sanitise it server-side (`isomorphic-dompurify`) and never render user HTML with `dangerouslySetInnerHTML`, `innerHTML` or `v-html` unescaped.
- Validate uploads: mime type from the bytes, size limit, generated filename, never the client's path.
- Validation errors return 400 with a field list, never a stack trace.

Verify:

```sh
curl -s -o /dev/null -w "%{http_code}\n" -X POST https://HOST/api/thing -H 'content-type: application/json' -d '{"name":"<script>alert(1)</script>"}'
curl -s -o /dev/null -w "%{http_code}\n" -X POST https://HOST/api/thing -H 'content-type: application/json' -d '{"name":123456789}'
curl -s -o /dev/null -w "%{http_code}\n" -X POST https://HOST/api/thing -H 'content-type: application/json' -d '{"name":"x","admin":true}'
```

Expect 400, and a stored-and-rendered check that the script tag comes back as text.

## 7. Parameterised queries

No SQL built by joining strings. Ever.

```sh
rg -n "query\(|execute\(|raw\(|queryRaw|\\\$queryRawUnsafe|knex\.raw|createQuery|text\(" -g '!node_modules' | head -40
rg -n 'query\(\s*`|query\(\s*"|f"SELECT|f"INSERT|\+ *" *(WHERE|AND|ORDER)' -g '!node_modules'
```

- Placeholders: `db.query('select * from t where id = $1', [id])` for Postgres, `?` for MySQL and SQLite.
- Prisma: `Prisma.sql` tagged templates or the query builder, never `$queryRawUnsafe` with interpolation.
- Drizzle, Knex, TypeORM, SQLAlchemy, Django ORM, ActiveRecord: use the builder's parameters; a `.raw()` call with an interpolated string fails this item.
- Dynamic parts that cannot be parameterised (a column name, a sort direction) come from a whitelist map, never from the request.
- Supabase client builder methods (`.eq()`, `.in()`) are parameterised. Supabase RPC functions must not build SQL with `EXECUTE format(...)` from arguments unless the arguments are whitelisted.
- Firebase and Firestore have no SQL; skip this item and say so.

Verify: the grep is clean, and the injection payload returns no extra rows.

```sh
curl -s "https://HOST/api/search?q=%27%20OR%201%3D1%20--" | head -c 300
```

## 8. Rate limiting

At minimum on login, register, password reset and any one-time-code endpoint. Also on anything expensive or public.

- Express: `express-rate-limit` (memory store is fine for one instance; use a shared store or Upstash on serverless).
- Serverless and edge: `@upstash/ratelimit` with Redis, or Cloudflare's built-in Rate Limiting rules and WAF.
- Vercel: `@vercel/firewall` rules, or Upstash.
- Django `django-ratelimit`, Flask `Flask-Limiter`, FastAPI `slowapi`, Rails `rack-attack`, nginx `limit_req_zone`.
- Supabase: rate limits in the dashboard for auth, plus your own check in the Edge Function.
- Limit per IP and per account (email or user id). After N failures, slow down or lock for a window. Make login answers identical for "wrong password" and "no such user" so the endpoint cannot be used to enumerate accounts.
- Return 429 with `Retry-After`.

Verify:

```sh
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " -X POST https://HOST/api/login -H 'content-type: application/json' -d '{"email":"a@b.c","password":"wrong"}'; done; echo
```

Some of those must be 429.

## 9. Admin routes and admin APIs

```sh
rg -n "admin|isAdmin|role|superuser" -g '!node_modules' | head -40
```

- The check runs on the server, in one place, on every admin route and every admin API: a middleware that resolves the user's role from the database or from a server-verified claim, then 403 (or 404) when it is not admin.
- Hiding the admin link in the UI is not access control. An `isAdmin` flag in `localStorage`, a role in a request header, or a role in a query parameter all fail this item.
- Supabase: never trust `user_metadata` (the user can write it). Use `app_metadata` or a `profiles.role` column read through a policy, or a security-definer function. Storage and RLS policies need the same role check.
- Firebase: custom claims set with the Admin SDK, rules and API both check `request.auth.token.admin == true`.
- Admin actions that destroy data need their own confirmation and, ideally, an audit row.

Verify: call an admin endpoint with a normal user's cookie and expect 403 or 404, then with an admin's cookie and expect 200. Test both a page route and its API.

## 10. Debug off, errors without internals

```sh
rg -n "DEBUG|NODE_ENV|stack|console\.(log|error)|sourceMap|swagger|/debug" -g '!node_modules' | head -40
```

- Production runs with debug off: `DEBUG=False` (Django/Flask), `NODE_ENV=production`, Rails `consider_all_requests_local = false`.
- One error handler that logs the full error server-side and returns a generic message plus a request id to the visitor. No stack trace, no file paths, no SQL, no library versions in the response.
- Next.js: `productionBrowserSourceMaps: false`, and an `error.tsx` that shows a plain message.
- Remove or gate dev-only endpoints (`/api/debug`, seeded data, Swagger UI, GraphQL introspection in production).
- Logs must not contain tokens, cookies, passwords or full request bodies on auth routes.
- A 404 page that looks like the site, not a framework default.

Verify: force a 500 (bad id, unreachable dependency) and read the response body. It must contain no stack and no internal path. `curl -s https://HOST/api/does-not-exist | head -c 200`.

## 11. Vulnerable dependencies

Use the audit tool for the stack, and upgrade to safe versions without breaking the build.

```sh
npm audit --omit=dev          # or: pnpm audit / yarn npm audit
pip-audit -r requirements.txt # or: safety check
composer audit                # PHP
bundle audit check --update   # Ruby
govulncheck ./...             # Go
cargo audit                   # Rust
dart pub outdated             # Flutter/Dart
osv-scanner -r .              # any repo
```

- Fix order: patch and minor bumps first (`npm audit fix`), one package group at a time, running build and tests after each.
- Read the changelog before a major bump. If the fix needs a major version, a rewrite, or a paid upgrade, do not force it: put it in "needs your decision" with the advisory and the reason.
- Commit the lockfile. A repo without one cannot be audited reproducibly.
- Do not add a package to replace three lines of code. Do not pin to a version that does not exist.

Verify: the audit command reports no unresolved high or critical advisory, and the build plus tests are still green afterwards.

## 12. Test everything, then report

Run the whole list, not only what you changed: build, lint and tests, then every check from the items above - login cookie, http redirect and HSTS, the two-account ownership script, the bad-payload list, the injection payload, the rate-limit loop, admin endpoint as a normal user, a forced 500, and the dependency audit.

Then write `SECURITY-AUDIT.md` with these headings, in this order, and nothing invented outside them:

```
# Security audit - PROJECT - YYYY-MM-DD

Platform: HOSTING + DATABASE/AUTH SERVICE. One line on what was set there.

## Working already
## Fixed
## Needs your decision
```

- **Working already**: passed inspection, nothing changed.
- **Fixed**: what you changed, the file, and the command output that proves it.
- **Needs your decision**: a forced password reset for existing users, a breaking or major dependency upgrade, something that needs a paid plan, a dashboard or DNS setting only the owner can change, or a behaviour change the user has to accept.

One line per finding: item number, what, `file:line`, and the proof. Never list a fix under "Working already", never mark something fixed without a command that shows it, and never guess a result. If a check could not run (no production URL, no second account, no admin user), say that in one line.

## Settings that live in the dashboard

After the code fixes, the same twelve items must hold on the platform. List what you changed, or what the owner must change:

- **Vercel / Netlify / Cloudflare**: environment variables per environment (production vs preview), "Always Use HTTPS", HSTS, rate limiting rules, no public preview deployments of private branches.
- **Supabase**: RLS on for every table and storage bucket, `service_role` only on the server, Auth settings (session expiry, refresh-token reuse detection, password length, email confirmation), rate limits, and leaked-password protection if the plan has it.
- **Firebase**: security rules deployed (`firebase deploy --only firestore:rules,storage`), Auth providers and session length, App Check, and no permissive `allow read, write: if true` left in any rule.
- **Any VPS or Docker host**: TLS certificate and renewal, `NODE_ENV=production`/`DEBUG=False` in the service file, and a firewall that does not expose the database port.

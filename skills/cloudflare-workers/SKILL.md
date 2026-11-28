---
name: cloudflare-workers
description: Use to build, configure and deploy Cloudflare Workers (APIs, webhooks, cron) on the free tier with wrangler, KV, D1 and secrets handled safely.
---

# Cloudflare Workers (free tier)

Free tier limits to remember: 100k requests/day, 10 ms CPU per request, 1000 subrequests per request (50 on some plans), KV 100k reads/day and 1k writes/day, 25 MB per KV value, D1 5 GB.

Layout:
```
wrangler.toml.example   # committed, no secrets
src/worker.js           # export default { fetch, scheduled }
README.md
```

`wrangler.toml`: `name`, `main`, `compatibility_date`, `[[kv_namespaces]]` / `[[d1_databases]]` bindings, `[triggers] crons = ["*/30 * * * *"]`.

Commands: `npx wrangler login` (or `CLOUDFLARE_API_TOKEN` env), `npx wrangler dev`, `npx wrangler deploy`, `npx wrangler secret put NAME`, `npx wrangler tail`.

Rules:
- Secrets only via `wrangler secret put` or env. Never in code, `wrangler.toml` or git.
- Validate input, return proper status codes, add CORS only for needed origins.
- Keep CPU low: stream, avoid big JSON parsing on each request, cache in KV or the Cache API.
- Test a deployed worker with `curl -i https://NAME.SUBDOMAIN.workers.dev/` and report the real status.

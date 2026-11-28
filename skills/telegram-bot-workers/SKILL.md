---
name: telegram-bot-workers
description: Use to build a Telegram bot as a webhook on Cloudflare Workers: setup, webhook secret, commands, inline keyboards, owner/admin panel and safe deployment.
---

# Telegram bot on Workers

1. Token comes from @BotFather. Store with `wrangler secret put BOT_TOKEN`. Owner id in `OWNER_ID` (get it from a /myid command).
2. Worker `fetch` handles `POST /webhook/<WEBHOOK_SECRET>`; reject anything else with 404. Also check header `X-Telegram-Bot-Api-Secret-Token`.
3. Register: `curl "https://api.telegram.org/bot$BOT_TOKEN/setWebhook" -d url=https://HOST/webhook/SECRET -d secret_token=SECRET`. Check with `getWebhookInfo`.
4. Parse `update.message` and `update.callback_query`. Always answer callback queries (`answerCallbackQuery`).
5. Reply with `sendMessage` (use `parse_mode: HTML` and escape user text). Inline keyboards for navigation; edit messages instead of sending new ones.
6. Return 200 fast. Do slow work with `ctx.waitUntil`.
7. Admin panel: check `from.id` against owner/admin list stored in KV. Never trust text from users.
8. Limits: 30 messages/sec overall, 1/sec per chat. Max 4096 chars per message, 50 MB upload by bot API for files.

Keep a `/start` and `/help`. Log errors with `console.error`, watch with `wrangler tail`.
Content rule: link to sources, do not rehost copyrighted media.

---
name: api-design
description: Use when designing an HTTP API, adding endpoints, or when clients keep breaking on changes. Resources, status codes, error shape, pagination, idempotency, versioning and the auth model, chosen once so the second client does not force a rewrite.
---

# API design

An API is a contract with clients you have not written yet. Make the boring choices now and write them down.

## Shape

- Nouns for resources, plural: `GET /orders`, `GET /orders/{id}`, `GET /orders/{id}/items`. Verbs only for actions that are not CRUD: `POST /orders/{id}/cancel`.
- Methods mean what they say: GET is safe and cacheable, PUT replaces, PATCH changes part, DELETE is idempotent. Never mutate on a GET.
- One error shape, one list shape, the same on every endpoint. A client that learns one endpoint should not be surprised by the next.
- camelCase or snake_case, picked once. The database convention does not have to leak.

## Status codes that get chosen wrong

- `201` with the created object and a `Location` header.
- `204` for a delete with no body.
- `400` malformed request, `422` well-formed but breaks a rule.
- `401` no credentials or bad ones. `403` authenticated but not allowed.
- `404` for "not there" **and** for "not yours": a 403 confirms the row exists.
- `409` conflict (duplicate, stale version). `429` with `Retry-After`.
- `500` only for a bug. A validation failure is never a 500.

## Errors

```json
{"error":{"code":"stock_short","message":"Only 2 left","field":"quantity"}}
```

A stable machine `code`, a `message` safe to show a user, a `field` for validation. No stack, no SQL, no internal id, no library version. The `code` is the part clients branch on, so it must not change.

## Lists

```json
{"data":[...],"next_cursor":"eyJpZCI6..."
```

`?limit=20&cursor=...`, with a default and a hard max. Cursor on `(created_at, id)`, not offset: offset skips rows when something is inserted mid-scroll. Never return an unbounded list, and never return `count(*)` on every page.

## Idempotency

Anything that creates money, an order, a message or an email takes an `Idempotency-Key` header, stored with the response and replayed on a repeat. Retries happen whether you plan for them or not, and the mobile network is where you find out.

## Writes

- Validate the body and reject unknown fields, do not strip them silently.
- Accept only what a client may set. Never `role`, `user_id`, `created_at`, `credits`, `plan` from the body.
- Return the row you wrote, so the client does not need a second request.
- One transaction per request. If two writes must both land, they belong in one.

## Auth

Two middlewares and nothing else: one resolves the caller, one checks the object's owner. Every endpoint answers two questions in its doc line: who may call this, and whose rows can it touch. An id from the body is never an identity.

## Change without breaking clients

Additive only: a new optional field, a new endpoint, a new enum value the client tolerates. Anything else is breaking: a removed field, a type change, a new required field, a changed error code, a changed default. Breaking means `/v2` or a date-based version header, plus a deprecation window announced with a response header.

## Document it

`openapi.yaml`, or a README table with method, path, auth, request, response, errors and one example each. Generated from the code beats maintained by hand, because the hand-maintained one is wrong within a month. Load `docs-that-work`.

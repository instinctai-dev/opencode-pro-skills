---
name: saas-product
description: Use when turning working software into something people pay for. Accounts and organisations, plans and entitlements, billing and webhooks, trials, quotas, onboarding, the support surface, and the things that break the week real customers arrive.
---

# From working software to a product people pay for

Build in this order: identity, then tenancy, then entitlements, then billing, then lifecycle, then operations. Billing before tenancy is a rewrite with invoices attached.

## Accounts and tenancy

- Decide the unit now: a user, or an organisation. If a customer might ever have a team, put `org_id` on every row from the first commit. Retrofitting tenancy touches every query.
- Every row a customer owns carries `org_id`; every query scopes it; the database enforces it with RLS. Load `supabase-rls`.
- Roles: owner, admin, member. Decide what happens when the owner leaves or is deleted, before it happens to a real customer.
- Email verification before anything that costs money. Unverified accounts are how free tiers get farmed.

## Plans and entitlements

- Entitlements are server-side facts, never a client flag. One table, one function, used everywhere:
  ```sql
  plan_entitlements(plan, feature, limit_per_period)
  ```
  and one `can(org, feature)` that every endpoint calls.
- The client may hide a button. The server must refuse the action. A paywall that lives in the UI is a suggestion.
- Limits are per period, with a stated reset rule and a counter that survives a retry. "10 free per month" means nothing without knowing whose clock.

## Billing

- A provider holds the card (Stripe, Paddle, Play Billing). You hold the subscription state, mirrored from webhooks.
- Webhooks: verify the signature, be idempotent on the event id, tolerate out-of-order delivery, and reconcile nightly with a pull. Never grant access from a client-side callback.
- Handle every state, including the ones nobody tests: `trialing`, `active`, `past_due`, `canceled`, `unpaid`, and a payment that succeeds after the account was already downgraded.
- Tax: prices inclusive or exclusive, VAT/GST per country, an invoice with a legal entity on it. This is an accountant question, not a code question. Say so early instead of discovering it at the first sale.
- Refunds and chargebacks are a support path with a policy, not a button you add later.

## Trials and conversion

- A trial that ends must degrade, not lock: read-only beats locked out, and a locked out customer does not come back.
- Card at trial start or not changes both your abuse rate and your conversion. Pick one, write it down, and do not change it silently.

## Onboarding

- First run to first value in under five minutes. Seed an example so the product is not an empty room.
- One thing the customer must do, not a tour of everything. For screen-level polish and copy, load `app-product-polish`.

## The operational surface customers need

- A way to reach you that is not your personal Telegram.
- A status note, even if it is one page.
- Data export, and account deletion. Deletion is a legal requirement in many places, and "we deleted it" must mean the backups too.
- A password reset that actually arrives: check SPF, DKIM and deliverability, and use a mail provider rather than your own server.
- Backups, with one restore actually tried.
- Alerts on your own provider bill. A runaway loop is your invoice, and the free tier is not a ceiling on cost if you added a paid API.

## What breaks when real customers arrive

In roughly this order: signup spam and fake emails; duplicate accounts from two devices; a webhook that fires twice and double-credits; a shared link that lets the wrong person in; a cold start that makes the first load look broken; a support message at 2am; a refund request; a customer who deleted their organisation and wants it back; data that was not really deleted.

Each one is cheaper to design for than to answer by email.

## Free tier honesty

State the limits and what happens at them, from `free-hosting-picker`. A free tier without a limit is a bill with a delay. Say which limit they will hit first.

## Rules

- No dark patterns. Cancellation as easy as signup.
- The price shown is the price charged, including tax, at the moment they pay.
- Never ship a paywall you have not walked through with a test card.
- When a customer's data or money is involved, the server decides, always.

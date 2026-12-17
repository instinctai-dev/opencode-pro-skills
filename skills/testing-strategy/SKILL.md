---
name: testing-strategy
description: Use when adding tests, when a bug escaped to production, or when asked what to test. Picks the few tests that would catch a real regression, at the boundary where the bug lives, and skips tests that only mirror the implementation.
---

# Tests that catch regressions

A test that mirrors the implementation catches nothing: it breaks when you refactor and passes when you break the behaviour it was supposed to protect.

## What to test

- **Every bug you fixed.** The test failed before the fix and passes after. If it passes before, it does not test the bug.
- **Every rule that costs money or data.** Auth, ownership, validation, limits, totals, stock, credits.
- **The edges of every parser and formatter.** Empty, null, huge, unicode and Arabic, RTL, a date at a DST boundary, a negative number, a string that looks like a number.
- **One happy path per feature, end to end**, so a broken wire fails loudly instead of silently returning an empty list.

## What not to test

Getters. Framework wiring. Private helpers. The exact shape of a JSON body you control on both sides. Snapshots of things that change every week. A test that needs the network, production, or a real payment.

## Shape

- Unit tests for pure logic. Integration tests for anything crossing a boundary: database, HTTP, file, auth. One or two end-to-end tests on the money paths.
- Name the test after the behaviour, and keep the bug's name in it: `rejects an order over the stock count`, `does not let user B read user A's row`.
- Arrange, act, assert. One reason to fail per test. No shared mutable state between tests.
- No `sleep`. Wait on a condition or on the promise.
- Deterministic: a fixed clock, a seeded random, data the test creates and removes.

## Four tests that must exist in any app with users

```sh
# 1. two accounts: A cannot read, update or delete B's row
# 2. a rate limit: the 11th login attempt gets 429
# 3. validation: a bad payload gets 400, not a 500 and not a silent pass
# 4. the deploy config: required env vars are present at boot, and the app fails loudly if not
```

## Run the failure first

```sh
npm test -- --coverage
flutter test
pytest -q
```

Write the test, watch it fail for the right reason, then fix. A test you never saw fail is a test you do not know works.

## Rules

- Delete a test that has been skipped for months, or fix it. A `skip` is a lie in the count.
- Coverage is a map of what you never ran, not a target. 60 percent with the money paths covered beats 95 percent of getters.
- Do not mock the thing you are testing.
- A flaky test is a bug in the test or a race in the code. Both are worth knowing; neither is worth retrying until green.

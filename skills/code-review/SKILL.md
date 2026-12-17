---
name: code-review
description: Use when reviewing a diff, a pull request or your own change before merge. Finds the defects that matter - correctness, data loss, security, races - with file:line and the smallest fix, groups nits separately, and says plainly when a change is fine.
---

# Code review

Read the diff, then the surrounding code, then the tests. Review the change, not the author.

## Get the diff

```sh
git diff --stat main...HEAD
git diff main...HEAD
git log --oneline main..HEAD
rg -n 'console\.log|print\(|debugger|TODO|FIXME' $(git diff --name-only main...HEAD)
```

Read the full file around each hunk that touches auth, money, migrations, a public API or a query. A diff hides the context that makes a line wrong.

## Order of attention

1. **Correctness.** Does it do what the change says, on the edge cases: empty, one, many, null, huge, unicode and Arabic, a negative number, a duplicate, a missing row.
2. **Data and money.** Can this lose a row, double-charge, write a partial state, or leave a migration half applied. Is the write in one transaction. Is the total computed in integer minor units.
3. **Security.** A new route with no auth check, a query built from input, a permission checked only in the UI, a secret in the diff, a file path from the client.
4. **Failure handling.** A `catch` that swallows, a retry without idempotency, an error message with internals in it, a timeout with no limit.
5. **Performance.** A query in a loop, a missing index on a new filter, an unbounded list, a payload that carries the whole object graph.
6. **Readability.** Names that lie, a function doing three things, dead code, a comment that explains what instead of why.
7. **Tests.** Does the change have one, does it test behaviour, would it fail if the bug came back.

## Defects worth flagging, by name

Off-by-one in a slice or a range. Empty collection assumed non-empty. Money in a float. Timezone assumed. `parseInt` on a price. A `for` loop with an `await` inside over an unbounded list. A race between a read and a write. A unique constraint missing where the code assumes uniqueness. A soft-deleted row counted. An `update` without a `where` that scopes the owner. A migration with no down and no backfill. A breaking change to a response shape. A dependency added for three lines. A test that asserts nothing, or asserts the mock.

## Output

Ordered by severity, each item one block:

```
file:line - what breaks, in one sentence
Fix: the smallest change that removes it
```

Then a short list of nits, labelled as nits, so they are easy to ignore. Then one line on what you checked and did not find. If the change is fine, say so in one sentence and name what you read.

## Rules

- Do not rewrite the change unless you were asked to. Review it.
- A style preference is not a finding unless the repo has a rule about it.
- Never approve something you did not read. If the diff is too large to review properly, say so and ask for it split.
- Do not pad. Five real findings beat thirty observations.

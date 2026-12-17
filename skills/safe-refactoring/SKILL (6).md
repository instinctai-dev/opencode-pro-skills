---
name: safe-refactoring
description: Use when restructuring code that already works - splitting a file, renaming, extracting, replacing a library, moving a layer. Small steps with tests as the harness, a revert point after each step, and no behaviour change in the same commit.
---

# Refactor without breaking it

The rule is one line: behaviour does not change. If behaviour changes, that is a feature and it belongs in another commit, on another branch, with its own review.

## Before you start

- Tests green. If there are none, write the few that pin the behaviour you are about to move. No harness, no refactor.
- A clean commit, so `git revert` is the undo.
- One sentence: "this change preserves <behaviour>". If you cannot write it, you are not ready.

## Steps that stay safe

1. **Rename with the tool**, then hunt what the compiler cannot see: SQL, JSON keys, route names, config keys, log field names, analytics events.
   ```sh
   rg -n 'oldName' -g '!node_modules' -g '!*.lock'
   ```
2. **Extract without reordering.** Move the code, change nothing else. No "while I am here".
3. **Introduce the seam before the swap.** An interface or adapter next to the old implementation, callers moved one at a time.
4. **Strangler for a rewrite.** New path beside the old, switch one caller, prove it, switch the next, then delete the old path in its own commit.
5. **Delete dead code separately**, so a revert does not bring back the thing you were removing.

## Verify after every step

```sh
npm test && npm run build     # or flutter test / pytest / go test ./...
git diff --stat               # a step that touched 40 files is not a step
```

If a test fails, you changed behaviour. Revert the step. Do not edit the test to make the step pass, unless the test itself was pinning the thing you deliberately changed, and then say so out loud.

## When to stop and split

- More than about five files, or any migration, in one step.
- A rename that reaches serialised data, a public API, a config file in production, or a database column. That is a migration: add the new, dual-write, backfill, switch reads, drop the old.
- The old and new both need to exist for a while: that is fine, but the cleanup gets an issue number and a date, or it never happens.

## Rules

- No refactor and a feature in the same commit.
- No formatting churn mixed with logic changes: the diff becomes unreviewable and the bug hides in it.
- Keep the public surface stable, or version it.
- Never leave a half-migrated state deployed. Each deploy ends with one implementation live, not two.

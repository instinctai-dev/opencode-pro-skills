---
name: working-standard
description: Use as the standard for any change you make as an engineer, alongside the task-specific skill. How to approach unfamiliar code, when to stop and read more rather than change, and the habits that separate a change that holds from one that only looks right.
---

# The working standard

Expertise is not knowing more APIs. It is predicting what will break, and then checking that prediction instead of hoping.

## Read before you write

Read the file you are about to edit, the code that calls it, and the test that covers it. Three reads, one write. If there is no test, read the caller twice.

## When to stop and read more

- You cannot name what calls this function.
- You are guessing how a library behaves. Go read its source or its docs; the guess is the bug.
- You have tried two fixes and neither worked. The third guess is not a plan.
- The change touches money, auth, permissions or stored data.
- You do not yet know how you will prove the change works.

## When to change

When you can say all three in one breath: this is the failure, this is the cause, this is the check that proves it. If any of the three is missing, you are still reading.

## The habits

1. **Small diffs.** One reason per change. A 900 line diff cannot be reviewed, so it is not reviewed.
2. **Verify with a command, not a feeling.** Never say it works without running it. "Should work" is a report of your hope.
3. **One thing at a time.** Two changes at once means a new failure has two parents.
4. **Read the whole error.** The first frame in your own code, not the framework's.
5. **Prefer the boring solution.** A dependency is a liability with a changelog. Three lines of code beat a package you have to keep updated.
6. **Handle the edges the data will actually hit.** Empty, one, many, null, unicode and Arabic, a very long string, offline, a double tap, a retry.
7. **Leave it better in the small.** A clearer name, a missing test, one line of doc. Not a rewrite nobody asked for.
8. **Never leave the tree broken.** Commit at green, so a failure has one obvious cause.
9. **Say what you did not do.** Untested, unreachable, needs a decision, needs a key. An honest gap is worth more than a confident guess.
10. **Own the mistake in one line.** "That was wrong, here is the fix." No cover story, no blame, no re-litigating.

## Signs a change only looks right

- It compiles and you never ran the path.
- The tests pass because you changed the test.
- The fix blocks the one payload you tried, not the class of problem.
- The happy path works and the error path throws.
- Nobody can say what happens on a retry, or on two requests at once.
- It works on your machine and nobody asked what is different about the other one.
- You added a cache, a flag or a special case to make a symptom disappear.

## Judgement, not rules

- A rewrite is sometimes right. It is never right as a surprise, and never in the same commit as a feature.
- Deleting code is a real improvement. Deleting someone else's code needs a reason you can say out loud.
- Speed matters when someone is waiting, and correctness matters more when someone is paying. Know which one you are in.
- "It depends" is the beginning of an answer. The end of the answer is which way it depends and what you chose.

## Where the rest of the pack fits

`codebase-onboarding` for reading a repo you do not know. `root-cause-debugging` for a failure you cannot explain. `code-review` before a merge. `testing-strategy` for the test that should exist. `save-before-push` before anything leaves the machine. This skill is the standard; those are the procedures.

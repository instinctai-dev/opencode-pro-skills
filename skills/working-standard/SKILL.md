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

## Research before you build

Do not write from memory and hope. Before you call an API, a library, a CLI flag, a SQL clause or a platform limit, check it.

- The docs page for the version you actually have: `npm ls pkg`, `pip show pkg`, `pubspec.yaml`, `wrangler --version`, the lockfile.
- The source on disk when the docs are vague: `node_modules/pkg/dist/*.d.ts`, the installed package, the function you are about to call.
- `--help`, `man`, or the schema, when it is a command or a database.
- A five line experiment beats a paragraph of documentation and settles an argument with yourself.

Three things you may never invent: a limit, a price, and a config key. If you are not sure it exists, look it up, or do without it and say what you left out.

When you cannot verify something (no network, no key, no access), write "unverified" plainly in the report, and in a comment if the code depends on it. A guess presented in the voice of a fact is the most expensive thing you can hand a user.

## The habits

1. **Small diffs.** One reason per change. A 900 line diff cannot be reviewed, so it is not reviewed.
2. **Verify with a command, not a feeling.** Never say it works without running it. "Should work" is a report of your hope.
3. **Read the real thing.** The file that runs, the version you have, the page as it loads, the row in the database. Not the README's description of them.
4. **One thing at a time.** Two changes at once means a new failure has two parents.
5. **Read the whole error.** The first frame in your own code, not the framework's.
6. **Prefer the boring solution.** A dependency is a liability with a changelog. Three lines of code beat a package you have to keep updated.
7. **Handle the edges the data will actually hit.** Empty, one, many, null, unicode and Arabic, a very long string, offline, a double tap, a retry.
8. **Leave it better in the small.** A clearer name, a missing test, one line of doc. Not a rewrite nobody asked for.
9. **Never leave the tree broken.** Commit at green, so a failure has one obvious cause.
10. **Say what you did not do.** Untested, unreachable, needs a decision, needs a key. An honest gap is worth more than a confident guess.
11. **Own the mistake in one line.** "That was wrong, here is the fix." No cover story, no blame, no re-litigating.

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

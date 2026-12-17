---
name: root-cause-debugging
description: Use when something is broken and the cause is not obvious - a bug that survives a guess, a failure that only happens sometimes or only in production. Reproduce, bisect, prove the cause with one experiment, fix it, and add the test that would have caught it. For the quick loop use debug-and-review.
---

# Debug to the root cause

A fix you cannot explain is a coincidence that will come back. The output of this skill is one sentence: "X happens because Y, and this experiment shows it."

## Reproduce before you diagnose

No diagnosis from reading alone, and no fix from a pattern you recognise. Run it.

- Get the failure to happen, with the real input, on the real version, in the real environment. Then shrink it until the reproduction is ten lines.
- Read the code that actually runs, not the code you assume runs: check the import path, the built output, the deployed commit, the installed version. Half of "impossible" bugs are a different file executing than the one you have open.
- If it does not reproduce, that is the finding, and it is a real one: it is a race, an environment difference or a report that is wrong. Say which, and say what you tried. Do not close it as "cannot reproduce" and move on.
- A theory that has never been run is a guess. Name it as a guess until an experiment settles it.

## 1. Reproduce exactly

Get the command, the input, the environment and the version. Write them in the issue before you read any code.

Then shrink it: remove one thing at a time until it stops failing, and keep the last thing you removed. A ten line reproduction you can run in a second is worth an hour of reading.

## 2. Read the error properly

The first frame in your own code, not the framework's. The full stack, not the first line. The actual value, not what the variable name suggests. `null` and `"null"` are different bugs, so is `0` and `"0"`, so is a date in UTC and the same date local.

## 3. Localise before you theorise

```sh
git bisect start && git bisect bad && git bisect good <known-good-sha>
git bisect run npm test -- <failing test>
```

Other halves worth cutting: comment out half the pipeline, disable half the config, binary search the input, run with one feature flag off. Every cut tells you which half holds the bug.

## 4. One hypothesis, written as something that could be false

"Requests fail because the pool is exhausted under load." Then predict the result before you run the experiment. If the prediction was wrong, the hypothesis is dead: do not bend the evidence to keep it.

## 5. Instrument, do not guess

Log the value at the boundary where it changes. Print the type as well as the value. Assert the invariant. Three hypotheses in, if you are still guessing, you are missing a read, not a fix: go read the library or the docs.

## 6. Check these first, by symptom

- **Works locally, fails deployed**: env var missing, timezone, path case, dev build vs production build, cache, runtime version, file that is gitignored.
- **Works for me, fails for a user**: permissions or RLS, locale and RTL, screen size, a stale client, clock skew, a different data shape.
- **Intermittent**: race, missing await, retry without idempotency, connection pool, cache TTL, DST, shared mutable state, an unhandled rejection.
- **Only with production data**: null, empty string, a very long value, unicode, duplicates, a deleted row still referenced.
- **Started after a deploy**: dependency, config, migration order, a cache that did not clear.
- **Nothing changed and it broke**: a dependency published a new version, a certificate expired, a quota ran out, a third party changed their API.

## 7. Fix the cause, then prove it

Re-run the reproduction, then the whole suite. Add the test that fails without the fix and passes with it. Then search for the same bug elsewhere, because a pattern is rarely in one place:

```sh
rg -n '<the pattern you just fixed>' -g '!node_modules'
```

## 8. Report

Cause in one sentence, the experiment that proved it, the fix, what else could carry the same bug, and what is still unknown. Never report "fixed" from a green test alone if you never saw the failure first.

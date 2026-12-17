---
name: debug-and-review
description: Use when something is broken, tests fail, or code needs a review. Systematic root-cause debugging and a short review checklist.
---

# Debug and review

Debug:
1. Reproduce. Get the exact error and the command that triggers it.
2. Read the error fully; find the first failing frame in your own code.
3. Form one hypothesis, test it with the smallest experiment (log, print, minimal script). Change one thing at a time.
4. Fix the cause, not the symptom. Add a test that failed before and passes now.
5. Re-run the full check suite. Report cause, fix, proof.

If stuck after 3 hypotheses: summarise what is known, what was ruled out, and ask or search docs.

Review checklist: correctness on edge cases (empty, huge, Arabic text, offline), error handling, security (input, auth, secrets), performance (N+1, rebuilds, big loops), readability, tests, dead code. Give findings ordered by severity with file:line and a concrete fix.

For a deep hunt use `root-cause-debugging`. For a full review pass use `code-review`. This one is the quick loop.

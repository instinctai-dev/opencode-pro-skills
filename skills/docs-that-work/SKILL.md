---
name: docs-that-work
description: Use when writing a README, setup steps, a runbook, an ADR, a changelog or code comments. Produces documents a stranger can follow to run the thing, change it and recover it, and leaves out the parts that rot.
---

# Docs a stranger can follow

Test every doc by doing what it says on a clean machine. A wrong step is a wrong doc, whatever it cost to write.

## README, in this order

What it is in one sentence. Who it is for. What it does not do. Requirements with versions. Setup, copy-pasteable from zero. How to run it locally. How to run the tests. How to deploy. Where the config lives. The three failures everyone hits. License.

```sh
# Setup
cp .env.example .env      # then fill the two values listed below
npm install
npm run dev               # http://localhost:3000
```

Every command in a fence, exact, verified. Placeholders marked as `<like-this>`, never left ambiguous. If a step needs an account, a key or a dashboard click, say which and link it.

## Runbook

For anything running in production: what it does, how to tell it is healthy, the alerts and what each means, how to restart, how to roll back, who to tell. Written for 3am, by someone who did not build it and is scared.

## ADR

One short file per decision that was hard or will be questioned: context, the options, the decision, the consequences. Numbered, never edited after the fact, superseded by a newer one. This is how a new teammate learns why the code is shaped this way.

## Code comments

Explain why, not what. A comment that repeats the line is noise.

Worth a comment: a constraint that is not obvious from the code, a workaround with a link to the issue, a magic number's origin, an ordering that matters, an invariant the caller must hold, a deliberately ignored error.

Delete commented-out code. Git remembers it and nobody trusts a file with three dead versions in it.

## What not to document

What the code says plainly. A plan that will be stale in a week. A list of endpoints that the schema or `openapi.yaml` already lists. Credentials, internal URLs, customer names. A "coming soon" section.

## Keep it alive

- Docs live next to the code they describe, in the same pull request as the change that makes them wrong.
- Put the setup steps in CI so a broken doc fails the build instead of a new teammate.
- Date the docs that describe external state, because prices, limits and APIs change.
- When you find a wrong doc while doing something else, fix the line. That is cheaper than the next person's hour.

---
name: agent-memory
description: Use when you learn something a future session will need - a decision, a preference, a gotcha, where something lives - and when deciding whether a note is worth writing at all. Covers what to record, the shape that makes a future agent act correctly, where it goes, and what must never be written down.
---

# Write it down so it survives

A session ends and everything you worked out goes with it unless you wrote it somewhere a future agent will look. The test for every note is one question: **will a future agent act differently because of this?** If not, do not write it.

## What is worth recording

- **Decisions and the reason.** "Deploys go through wrangler, not Vercel, because the free tier on Workers is what the user pays for." The reason is the part that stops the decision being reversed by accident.
- **Constraints learned the hard way.** "The Supabase project pauses after a week idle, so the cron pings it on Mondays."
- **Preferences, with their scope.** What the user wants, and the case in which they said it.
- **Where things live.** Paths, project refs, hostnames, account labels, which file holds the config.
- **The command that actually works.** Not the one in the README; the one you ran.
- **The state of a task.** Done, blocked on X, waiting for a person.

## What is not

What the code already says. What `git log` already says. A plan that will be stale in a week. A transcript of the conversation. A guess, presented as a fact. Anything in the never-write list below.

## The shape

One fact per entry. The fact, then the scope, then the source.

```
Deploys go to Cloudflare Workers via wrangler (project uses wrangler.toml, verified 2026-12).
The user prefers Arabic RTL first for customer-facing screens (said 2026-11, app projects only).
The free tier pauses after a week idle, so a Monday cron keeps it warm (checked in the pricing page).
```

Not: "The project uses various deployment tools." That sentence cannot be acted on.

Four habits that make the difference:

- **Present tense, dated when it can go stale.** A fact about external state rots; the date tells the next agent how much to trust it.
- **Instruction plus scope.** "Use X" is dangerous alone. "Use X for this project, not for the other one" is usable.
- **Say who decided.** "The user chose", "I inferred from the config", "the docs say". A future agent treats those three differently, and should.
- **Mark an inference as an inference.** Writing a guess in the same voice as a verified fact is how a wrong belief gets inherited and repeated.

## Where it goes

- **Project facts** go in the repo, in `AGENTS.md` or the README: they travel with the code and the next agent reads them there.
- **User preferences** go in the user's own memory, not in a public repo. A repo is shared; a preference is not.
- **In-flight state** goes in the task note or the plan file, and gets deleted when the task closes.

One fact, one place. The same fact written in three places becomes three versions that disagree.

## Correcting and pruning

- When an entry is wrong, fix it in place and say what changed. Do not append a second entry that contradicts the first; the next agent will pick one at random.
- Supersede rather than pile up: mark the old one replaced, with the date.
- Delete what has expired. A stale note is worse than no note, because it will be trusted.

## Never write down

- Passwords, tokens, API keys, card numbers, OTPs, session cookies, private keys. Not in a note, not in a plan, not in a commit message, not in a report.
- Another person's private data the task did not need.
- A decision the user has not actually made.
- Something you were told in confidence and cannot name the source of.
- Anything that only makes sense with the conversation in front of you. If the note needs the transcript, it is not a note.

## Before you finish

One pass: does the next agent know what was decided, why, what is still open, and where the thing lives. If yes, stop. A long note nobody reads is the same as no note.

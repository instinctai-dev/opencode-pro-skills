---
name: find-skill
description: Use before starting any task, to find the skill in this pack that covers it. Reads the installed skills' own front matter at run time, matches it against the task, loads at most two, and says plainly when nothing fits instead of forcing one.
---

# Find the right skill

This pack is a shelf, not a checklist. Find the one or two skills that cover the task in front of you, load them, then do the work.

## 1. Read the shelf, never a remembered list

A hardcoded list of skill names rots the moment a skill is added or renamed. Read what is actually installed, from its front matter.

```sh
for f in ~/.config/opencode/skills/*/SKILL.md .opencode/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  name=$(sed -n 's/^name: *//p' "$f" | head -1)
  desc=$(sed -n 's/^description: *//p' "$f" | head -1)
  printf '%s\t%s\n' "$name" "$desc"
done
```

Add `~/.claude/skills/*/SKILL.md` and `~/.agents/skills/*/SKILL.md` if you do not know which install location this machine uses. On a phone the description alone is enough to decide, which is why every description here says when to use it, most of them starting with "Use when".

## 2. Match the verb, then the object

The verb picks the family, the object picks the skill.

- "the order total is wrong" -> debug. "make the order page faster" -> performance.
- "add a login screen" -> build, plus Flutter, plus RTL if the UI is Arabic.
- "is this safe to launch" -> audit. "someone is attacking us" -> pentest.
- "this change is 900 lines" -> review. "this file is a mess" -> refactor.
- "what table should hold this" -> schema. "what should this endpoint return" -> api.

Two matches is normal. Three means the task is too big: split it and run the skills one at a time, in order.

## 3. Open the skill before you trust the description

A description can promise more than the body delivers. Read the whole `SKILL.md` of your one or two candidates, then follow its steps in order. Do not skim it and improvise: the order is the value, and the checks you skip are the ones that catch the bug.

## 4. When nothing fits, say so

One line, in the report or to the user:

> No skill covers <the task>. The closest are `<a>` and `<b>`, and they do not fit because <reason>. Doing it directly.

Then do the work directly, and say which part you did without a skill. Inventing a fit is worse than having no skill: you end up following steps written for a different problem, which is how an agent confidently does the wrong thing.

Say it too when a skill covers only part of the task, and name the part you are handling without one.

## 5. Keep the shelf honest

If you had to work something out that this pack should have taught, that is a gap worth reporting: the task, what you needed, and where it belonged. Report it. Do not edit a skill mid-task to make it fit the job in front of you.

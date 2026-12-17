---
name: codebase-onboarding
description: Use when you open an unfamiliar repository, or come back to one after months, and have to change it. Builds a working model before touching anything - entry points, data flow, the five files that matter, what is fragile - and leaves a short map in the repo.
---

# Read an unfamiliar codebase

Do not edit on the first read. A map is cheap and it stops you from "fixing" the wrong layer.

## 1. Shape, five commands

```sh
ls -la; cat README.md AGENTS.md 2>/dev/null | head -60
git log --oneline -20
git log --format='%h %ad %an %s' --date=short | head -30
rg --files -g '!node_modules' -g '!.git' | head -60
cat package.json pubspec.yaml requirements.txt go.mod 2>/dev/null | head -60
```

Then the entry points: `main.dart`, `index.ts`, `src/worker.js`, `app/page.tsx`, `main.py`, `cmd/*/main.go`. Find them by content, not by guessing names:

```sh
rg -n 'export default|void main|def main|func main|createRoot|app.listen' -g '!node_modules'
rg -n 'router|Route\(|app\.get\(|urlpatterns|@app\.' -g '!node_modules' | head -20
```

## 2. Follow one path end to end

Pick the most important user action, the one the product is for. Trace it from the button to the database and back, and write the chain down as five to eight lines with `file:line`. If you cannot trace it, that is the finding: the code has no clear path.

That one trace teaches more than reading twenty files.

## 3. Find the risky parts, read those in full

```sh
rg -ln 'auth|session|token|password|payment|checkout|migration|webhook|cron|scheduled' -g '!node_modules' | head -30
```

Auth, money, migrations, scheduled jobs and webhooks are read line by line, not skimmed. Everything else can wait.

## 4. Read the tests and the recent history

Tests say what the author believed the code should do. `git log -10 --stat` says what is in flux, which is usually where the next change goes and where the bugs are. `git log -S 'thing'` finds when a behaviour was introduced.

## 5. Write the map

`CODEBASE.md` at the root, or a section in the repo's `AGENTS.md`. Ten lines, not a document:

```
What it is: <one sentence>
Run it: <the commands that actually work, verified>
Entry points: <file:line, file:line>
Data flow: UI -> <layer> -> <layer> -> DB
The five files that matter: ...
Fragile: <the parts that break if touched>
Dead or unused: <files, deps>
Open questions: <what you could not work out>
```

## 6. Rules

- Change nothing in the first pass. Not formatting, not a rename, not a "quick fix".
- Never trust the README: run its commands and correct them in your map.
- If it does not run, making it run is the first task, before any feature. Write down what was broken.
- Dead code and unused dependencies are notes, not deletions. Deleting is a separate change with its own approval.
- If two files disagree about the same behaviour, say so in the map instead of picking one.

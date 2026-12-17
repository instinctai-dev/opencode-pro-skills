---
name: git-and-release
description: Use when committing, branching, tagging, releasing, hotfixing or rolling back. Commit and branch hygiene, semver, changelog, the pre-release checklist, and an undo path you have actually tried.
---

# Git and release hygiene

History is documentation. A stranger should be able to read `git log` and understand what changed and why.

## Commits

- One reason per commit. The message says what changed and why, in the imperative: `Fix order total when a discount exceeds the subtotal`.
- A body when the why is not obvious: what was broken, what the fix is, what it costs.
- Never `wip`, `fix`, `update`, `changes`, `final`. Squash them before pushing.
- Never commit a secret, build output, `.env`, a keystore, or a lockfile you did not mean to change. Load `security-no-secrets` before the first push of any branch.

```sh
git status --short
git diff --stat
git add -p        # stage by hunk, not by folder
```

## Branches

`main` is always deployable. Work on `feat/...`, `fix/...`, `chore/...`. Rebase your own branch before asking for review; merge into main with `--no-ff` so the change is one readable unit in history. Delete the branch after the merge.

## Before a release

```sh
git status                                   # clean
git fetch --tags
git log --oneline $(git describe --tags --abbrev=0)..HEAD   # what is actually shipping
npm test && npm run build                    # or flutter test / flutter build / go test ./...
```

Then confirm each of these, out loud:

- version bumped in the one place it lives, and nowhere else
- changelog entry written for a user, not for a developer
- migrations reviewed, and run against a copy with real-sized data
- environment variables set for the target environment
- the rollback path exists and you have tried it
- a tag on the exact commit you released

## Versioning

Semver for anything with a consumer: breaking is `major`, new feature is `minor`, fix is `patch`. A public API or database change is breaking even when it feels small. Tag `v1.4.0`, annotated, on the released commit.

## Changelog

`CHANGELOG.md`, newest first, `Added` / `Changed` / `Fixed` / `Removed` per version. One line per change in the user's words. Link the pull request.

## Rollback and hotfix

Know the answer before you need it: revert the merge commit, redeploy the previous tag, or roll the migration back if it has a down. A hotfix branches from the released tag, not from main, and is merged back into both.

## Rules

- Never force-push a shared branch.
- Never rewrite history on main.
- Never `git add .` on a tree with untracked files you have not read.
- A tag you moved is a lie to everyone who already built from it.
- Commit often while working, so a killed terminal costs minutes and not a day.

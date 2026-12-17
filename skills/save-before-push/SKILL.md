---
name: save-before-push
description: Use before pushing, deploying, uploading or handing off anything you wrote. Save it to disk, verify the file really exists with the right content, keep a copy the push cannot take with it, and recover cleanly when a push fails partway.
---

# Save before you push

The remote is not your save button. A file that exists only in a push, an upload or a browser tab is a file you can lose, and losing it costs more than every shortcut it saved.

## Order of operations

1. Write the file to disk.
2. Verify it exists, at the path you will push from, with the content you meant.
3. Make a second copy that the push cannot take with it.
4. Commit locally. A commit is a save; a push is a copy.
5. Push, then check the remote really has it.
6. Deploy only after the remote check.

Never reverse 2 and 4. "I pushed it" is not a save, and a push that half worked is worse than no push, because you stop worrying.

## What "verify it exists" actually means

A tool reporting success is not the file existing. The write can land in another directory, on another machine, or in a session that is about to end. Check the real thing:

```sh
ls -l path/to/file            # exists, non-zero size, the date you expect
wc -l path/to/file            # plausible line count for what you wrote
head -20 path/to/file         # it starts with what you wrote
tail -5 path/to/file          # and ends with what you wrote, not cut off
sha256sum path/to/file        # for a copy: same hash on both sides
```

For a binary or generated file: `file path/to/file` and open it once. For a directory of files: `find . -newer marker` or `git status --short`, and count them.

Then check the thing that will consume it. If a build reads `dist/`, confirm `dist/` has it. If a workflow reads `skills/*/SKILL.md`, confirm the glob matches. The file existing is half the check; the path being the one the next step uses is the other half.

## The second copy

Something outside the directory the push reads from. Any of these is enough:

- a commit on a local branch, before you touch the remote
- a tarball in a different path: `tar czf ~/backup-$(date +%F-%H%M).tgz path/to/work`
- the user's own storage (Drive, a synced folder), when they have one
- a second machine, or the phone's shared storage if you are working in Termux

On a phone this matters more, not less: Termux can be killed by the system at any moment, and `~` is not backed up by anything.

## Push in a state you can retry

- Commit first, then push. `git status` clean before you push means the push carries everything.
- One push, one branch, one reason. A push that carries five unrelated changes is a push you cannot undo cleanly.
- Before a long upload or deploy, note what you are sending: the file list, the count, the size.

## When the push fails partway

Never assume "it probably went". Find out what the remote actually has.

```sh
git log --oneline origin/main..main    # what is local and not remote
git ls-remote origin refs/heads/main   # the sha the remote really holds
git status                             # anything uncommitted or unstaged
```

- **Rejected, non-fast-forward**: someone else pushed. `git fetch && git rebase origin/main`, then push again. Never `--force` on a shared branch.
- **Network died mid-transfer**: the remote ref is either updated or not; `git ls-remote` answers it. Re-push, nothing is lost.
- **Auth or permission error**: the commit is safe locally. Fix the credential, push again. Do not rebuild the work.
- **A web upload or API call that half succeeded** (several files, one commit): list the destination and compare it to what you sent, item by item. Then send only the missing ones. Do not resend the whole set blind: you get duplicates or overwrite something you already changed.
- **A deploy that failed after the upload**: the source is saved; the running version is the old one. Say which version is live instead of implying the new one is.

## Before you close the session

Three lines, checked, not assumed:

- the file exists locally, non-empty, content read back
- a second copy exists somewhere else
- the remote shows it, with a commit id, a URL or a listing

If the third one is not true yet, say so plainly. "Saved locally, not pushed" is an honest state; "done" when it is only local is how work gets lost.

## Rules

- Never delete the local copy because the remote has it.
- Never push from a directory you have not read.
- Never let a generated file overwrite a hand-written one without checking which is newer.
- When something is irreplaceable, say where the copy is, in the report, so the user can check it too.

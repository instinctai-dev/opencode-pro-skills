---
name: github-repo-setup
description: Use when creating or polishing a GitHub repository: structure, README, license, CI, topics, and a clean first push with gh CLI.
---

# GitHub repo setup

1. `git init -b main`; add `.gitignore` for the stack; add `LICENSE` (MIT unless told otherwise).
2. README sections: what it is, screenshot or demo link, features, run locally, deploy, configuration (env var names only), known limits, license. For Arabic-audience projects write the README in Arabic first.
3. Run `security-no-secrets` checks.
4. `gh repo create OWNER/NAME --public --source=. --remote=origin --push` (visibility as the user asked).
5. `gh repo edit --description "..." --add-topic flutter,arabic`.
6. Add CI (see `flutter-apk-github-actions` for Flutter). Pages: `gh api -X POST repos/OWNER/NAME/pages -f build_type=workflow` or use the Pages action.
7. Verify: `gh repo view --web` equivalent: print the URL, check CI status, confirm the default branch shows the README.

Token for pushing comes from env (`GH_TOKEN`), never written to a file in the repo or to `.git/config` remote URLs.

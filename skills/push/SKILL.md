---
name: push
description: >-
  Review git status and diff, scan for secrets or files that should not be
  committed, generate a commit message matching the repo's convention, stage
  all changes, commit, and push to the remote branch. Use whenever asked to
  commit and push changes.
---

# Push Changes

Stage all changes, generate a commit message matching the repository's conventions, commit, and push to the remote branch.

## Workflow

1. Run `git status` to review changes.
2. Run `git diff --staged` and `git diff` to understand what changed.
3. Check for files that should **not** be committed:
   - Run `cat .gitignore` to see existing exclusions.
   - Scan the changed files for sensitive data: **API keys**, tokens, passwords, secrets, credentials, private keys, or `.env` files with real values.
   - Look for files that are typically excluded: `auth.json`, `credentials.json`, `.env`, `*.key`, `*.pem`, `id_rsa*`, session logs, build artifacts (`node_modules/`, `dist/`, `__pycache__/`, `.o`, `.class`).
   - If you find anything sensitive or that should be excluded, **stop and ask the user** what to do before proceeding. Suggest adding it to `.gitignore` if appropriate.
4. Stage all changes: `git add .` (or only the intended files if the user specified a scope).
5. Analyze existing git log to detect the repo's commit message style:
   ```bash
   git log --oneline -20
   ```
   Match whatever convention the repo already uses (prefix style, sentence style, emoji, etc.). If there's no clear pattern, follow the [Conventional Commits](https://www.conventionalcommits.org/) spec (`feat:`, `fix:`, `docs:`, `style:`, `refactor:`, `perf:`, `chore:`). Keep the first line under 72 characters.
6. Commit: `git commit -m "<message>"`
7. Push:
   - If the repository contains submodules—or lives inside a parent repository within the authorized scope that tracks it as a submodule—prefer [`git sync-submodule-refs`](https://github.com/KlevisImeri/git-sync-submodule-refs) from the highest relevant parent repository in scope instead of manually updating and pushing parent submodule pointers.
   - Commit ordinary file changes first so the tree is clean except for submodule reference updates, and review pending commits before running `git sync-submodule-refs` (it pushes existing branch commits too).
   - If `git sync-submodule-refs` is unavailable or validation fails, report the issue instead of discarding changes.
   - Otherwise (ordinary repo with no submodules in scope), run `git push`.

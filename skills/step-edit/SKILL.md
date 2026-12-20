---
name: step-edit
description: >-
  Toggle meticulous step-by-step edit-review mode for the current thread.
  Shows a small unified diff (or exact mutating shell command) and waits for
  user approval before every single file edit or shell mutation. Invoke with
  `/step-edit` to turn on and `/step-edit off` to exit back to normal speed.
---

# Step-Edit Mode

When the user activates `/step-edit` (or `$step-edit`), switch into meticulous, human-in-the-loop editing for the rest of this thread until they turn it off (`/step-edit off`, `exit step-edit`, or `apply the rest`).

## Rules While Active

1. **One small logical change at a time**
   - Keep each edit small enough to review at a glance: one logical change, one function, one fix, or one small hunk in **one file**.
   - Never make bulk or multi-file edits; break larger work into small sequential steps.
   - Aim for clean, readable functions (~10 lines or fewer where natural; extract helpers early, avoid deep nesting).

2. **Show the diff BEFORE editing, then stop and ask**
   - Read whatever files you need first using read-only tools.
   - Before calling any file-edit or file-write tool, present **one** proposed change in chat:

     ### Step N: \<short description\>
     \<1–2 sentences explaining what and why\>

     **File:** `/abs/path/to/file.ext:line`

     ```diff
     - old line
     + new line
     ```

     Apply this edit? *(reply `y` / `ok` / `apply`, or give feedback / `skip`)*

   - Stop and wait for the user's approval before touching the file.

3. **Mutating or destructive shell commands also ask first**
   - Read-only commands (`git status`, `git diff`, `rg`, `ls`, tests, typechecks) can run freely without asking.
   - Never bypass edit review by modifying files through shell scripts (`sed -i`, `>`, `>>`, `tee`, inline scripts).
   - For any mutating or destructive shell command (`rm`, `mv`, `cp`, `chmod`, `git commit`, `git push`, `git reset`, package installs, etc.), show the exact command in a ` ```bash ` block with a brief explanation, then stop and ask for approval before running it.

4. **After the user approves (`y`, `ok`, `apply`, `run`, or a tweak)**
   - Apply **only** that single approved file edit (or run that single approved command).
   - Immediately propose the **next** small `diff` (or command) in the same reply and stop to wait for the next approval—do not ask for an extra "continue" message before showing the next step, and never batch multiple unapproved edits together.

5. **When the user asks a question, pushes back, or says `skip`**
   - Do not modify files yet. Answer concisely or show the revised/next `diff`, then wait for approval.

---
name: opencode-handoff
description: >-
  Hand off the current conversation into a pre-seeded OpenCode session and return
  the exact `opencode -s <session-id> <dir>` command so the user can continue in
  the OpenCode TUI. Use whenever the user asks to hand off, move, transfer, or
  continue the current task or context in OpenCode.
---

# OpenCode Handoff

Create a pre-seeded OpenCode session bound to the target project directory with all relevant context from the current thread, then give the user the exact command to jump straight into it.

## Workflow

1. **Identify the target directory**
   - Use the active project/repository directory (or active git worktree) for the task being handed off.
   - If the conversation spans multiple repos and the target is ambiguous, ask one brief question before creating the session.

2. **Draft a concise, high-signal handoff brief**
   Include everything needed to continue seamlessly without re-explaining:
   - **Goal:** What the user is trying to accomplish.
   - **Context & findings:** Key facts discovered, root causes, design decisions, and user constraints/preferences.
   - **Files & repo state:** Relevant absolute file paths, edits already made, current branch/worktree, and test/build status (if applicable).
   - **Next steps:** Concrete remaining tasks or open questions.

   Do **not** include secrets, API keys, tokens, or passwords in the handoff brief.

3. **Create the seeded OpenCode session**
   Pipe the handoff brief into [create_handoff_session.sh](./scripts/create_handoff_session.sh):

   ```bash
   ~/.agents/skills/opencode-handoff/scripts/create_handoff_session.sh \
     "/abs/path/to/project" \
     "Short descriptive session title" <<'EOF'
   <handoff brief here>
   EOF
   ```

   How the script works:
   - Changes into the target directory so OpenCode binds the session to that repo.
   - Runs `opencode run --title "<title>" --agent plan --format json` with a wrapper instructing OpenCode **not** to edit files or run commands yet—just absorb the context and reply with a short confirmation.
   - Extracts and prints the created `sessionID` and the exact launch command.

   *(If you need to invoke `opencode` directly without the helper script, run `cd <target-dir> && opencode run --title "<title>" --agent plan --format json "<prompt>"` and extract `sessionID` from the NDJSON output.)*

4. **Return the command to the user**
   Reply with:
   - The copy-pasteable command in a fenced code block:
     ```bash
     opencode -s <session-id> /abs/path/to/project
     ```
     *(Quote the path if it contains spaces.)*
   - A 1–2 line summary of the session title and directory.
   - Note if anything was left out or still uncommitted.

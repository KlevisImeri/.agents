#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <target-dir> <session-title> [handoff-file]" >&2
  echo "Reads handoff context from [handoff-file] or stdin." >&2
  exit 2
fi

TARGET_DIR="$1"
TITLE="$2"
HANDOFF_FILE="${3:-}"

if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: target directory does not exist: $TARGET_DIR" >&2
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

if [ -n "$HANDOFF_FILE" ]; then
  BODY="$(cat "$HANDOFF_FILE")"
else
  BODY="$(cat)"
fi

if [ -z "${BODY//[$' \t\r\n']}" ]; then
  echo "Error: handoff context is empty" >&2
  exit 1
fi

PROMPT="$(cat <<EOF
Context handoff from another session.

Instructions for this turn ONLY:
- Absorb the context below so we can continue seamlessly.
- Do NOT edit files, run commands, or take any actions yet.
- Reply in 1-2 sentences confirming you have the context and are ready for the user's next instruction.

---
$BODY
EOF
)"

RAW_OUT="$(cd "$TARGET_DIR" && opencode run --title "$TITLE" --agent plan --format json "$PROMPT")"

SESSION_ID="$(printf '%s\n' "$RAW_OUT" | python3 -c '
import json, sys
for line in sys.stdin:
    line = line.strip()
    if not line.startswith("{"):
        continue
    try:
        obj = json.loads(line)
    except Exception:
        continue
    sid = obj.get("sessionID") or obj.get("sessionId")
    if not sid and isinstance(obj.get("info"), dict):
        sid = obj["info"].get("id")
    if sid:
        print(sid)
        break
')"

if [ -z "$SESSION_ID" ]; then
  echo "Error: failed to extract sessionID from opencode run output:" >&2
  printf '%s\n' "$RAW_OUT" >&2
  exit 1
fi

printf 'SESSION_ID=%s\n' "$SESSION_ID"
printf 'COMMAND=opencode -s %s %q\n' "$SESSION_ID" "$TARGET_DIR"

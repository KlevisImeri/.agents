---
name: todobot
description: >-
  Manage Klevis's personal Discord todos, project forum tasks, channel notes, and
  scheduled calendar events via the global `todobot` CLI. Use whenever asked to
  check, add, reprioritize, update, complete, migrate, or schedule todos,
  reminders, or events.
---

# TodoBot (Discord Todos & Calendar)

Klevis manages his tasks, notes, and scheduled events in his personal Discord `TODO server` using the globally installed `todobot` CLI (`/usr/bin/todobot`, installed via RPM; source: `~/Projects/TodoBot`, GitHub: <https://github.com/KlevisImeri/TodoBot>).

The bot token is loaded automatically from `~/.config/todobot/.env`.

## Server Layout

Run `todobot channels` or `todobot forums` to see the live layout. Typical channels:
- **Todo Forums (`Todo's`):** `general` (general/personal/housing/misc todos) and `dentalhealth` (DentalHealth project todos), plus any new forums (`todobot forums` to check). One thread = one task.
- **Text Channels (`Genearl`):**
  - `#general` — general dumps / scratch notes.
  - `#to-call` — people Klevis wants to call consistently to maintain good relationships.
- **Events:** Discord Scheduled Events (`Europe/Zurich` default timezone).

## Priority & Status Tags

Default forum emoji tags (initialized with `todobot tags --init-all`):
- Priority: `🔴 P0 Urgent`, `🟠 P1 High`, `🟡 P2 Normal`, `⚪ P3 Low`
- Status: `🔵 In Progress`, `⏸️ Blocked`, `✅ Done`

Tag arguments accept an ID, full label, or unique prefix/word (e.g., `p0`, `p1`, `urgent`, `in-progress`, `done`).

## Common Commands

Pass `--json` whenever you need structured output to parse IDs or tags reliably.

```sh
todobot --help
todobot channels [--json]
todobot forums [--json]
todobot tags <forum> [--init] [--json]
todobot list [forum] [--tag TAG]... [--closed|--all] [--json]
todobot show <thread-id> [--limit N] [--json]
todobot add <forum> "<title>" [--body "<details>"] [--tag p1]... [--file <path>]... [--json]
todobot update <thread-id> [--title "<new>"] [--tag ...] [--add-tag ...] [--remove-tag ...] [--comment "<note>"] [--open|--close] [--json]
todobot done <thread-id> [--comment "<summary>"] [--json]
todobot reopen <thread-id> [--comment "<reason>"] [--json]
todobot read <channel> [--limit 25] [--json]
todobot post <channel> "<message>" [--json]
todobot message edit <channel> <msg-id> -- "<new text>" [--json]
todobot message delete <channel> <msg-id>
todobot event list [--json]
todobot event create "<title>" <start> [end|-] [location] [description]
todobot event import <file.ics>
todobot event delete <event-id>
```

## Guidelines

- Prefer forum threads over dumping new tasks into `#todo` or `#dental-health`.
- When finishing a task, use `todobot done <thread-id> --comment "..."` so it gets tagged `✅ Done` and archived cleanly.
- When a task has a concrete deadline or appointment, also create or link the corresponding Discord Scheduled Event URL inside the task thread.
- Do not modify or delete messages in `#general` or `#to-call` unless explicitly asked.

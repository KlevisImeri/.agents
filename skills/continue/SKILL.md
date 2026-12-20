---
name: continue
description: >-
  Continue implementing or refactoring in small, reviewable incremental steps
  (one logical change per edit, concise single-purpose functions, no bulk
  edits). Use whenever asked to continue editing in small reviewable steps.
---

# Small Reviewable Edits

Keep each edit small enough for a human to review at a glance:

- One logical change per edit: a single function, a single fix, or a single refactor.
- Aim for functions of 10 lines or fewer; extract helpers early, avoid deep nesting, and keep each function focused on one responsibility.
- Prefer complete, readable functions.
- Do not make large bulk edits — break the work into small, incremental steps.

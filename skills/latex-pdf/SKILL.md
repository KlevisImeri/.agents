---
name: latex-pdf
description: >-
  Write, compile, and live-view LaTeX documents (math equations, derivations,
  TikZ/PGFPlots/CircuiTikZ diagrams, and technical notes) as PDFs in Chromium.
  Saves persistent `.tex` sources in `~/.local/share/opencode/latex/` and puts
  disposable build artifacts and PDFs in `/tmp/opencode/latex/`. Use whenever
  asked to render math, proofs, diagrams, or visual LaTeX notes in the browser.
---

# LaTeX PDF Live Viewer

Write real LaTeX (`.tex`) notes and diagrams, compile them quickly to PDF in `/tmp`, and open or reload them live in Chromium via the `chrome-devtools` MCP server.

## File Layout

- **Persistent `.tex` sources:** `~/.local/share/opencode/latex/<YYYY-MM-DD>-<topic-slug>.tex`
  - Create one `.tex` file per topic/session and keep updating that same file as the conversation evolves (unless the user asks for a new document).
  - Never leave `.aux`, `.log`, or `.pdf` build files in this directory.
- **Disposable build output & PDFs:** `/tmp/opencode/latex/`
  - All compiled `.pdf`, `.aux`, `.log`, and `latexmk` files are written here so they can be deleted freely and regenerated anytime from the `.tex` source.

## Writing Good, Fast `.tex` Files

- Keep the preamble minimal so 1-pass `pdflatex` compiles in ~0.5–1s:
  ```tex
  \documentclass[11pt]{article}
  \usepackage[margin=1in]{geometry}
  \usepackage{amsmath,amssymb,mathtools}
  ```
- Only load heavier packages (`tikz`, `pgfplots`, `circuitikz`, `tikz-cd`, `booktabs`, `hyperref`, etc.) when the document actually uses them.
- When using `pgfplots`, include `\pgfplotsset{compat=1.18}` to avoid compatibility warnings and ensure modern axis styling.
- Give figures generous spacing and avoid overly wide equations or TikZ diagrams that clip past the page margins.

## Workflow

1. **Create or edit the `.tex` file** in `~/.local/share/opencode/latex/<YYYY-MM-DD>-<topic-slug>.tex`.
2. **Compile to `/tmp/opencode/latex/`** using `scripts/render.sh`:
   ```sh
   ~/.agents/skills/latex-pdf/scripts/render.sh ~/.local/share/opencode/latex/<file>.tex
   ```
   - Defaults to a fast single-pass `pdflatex`.
   - Pass `--full` when the document uses cross-references (`\ref`, `\eqref`), table of contents, or citations that need multiple passes (`latexmk -pdf`).
   - On success, the script prints the `file:///tmp/opencode/latex/<name>.pdf` URL.
   - On failure, inspect the printed LaTeX error lines, fix the `.tex` file, and re-run.
3. **Open or reload in Chromium (`chrome-devtools` MCP):**
   - Call `list_pages` on `chrome-devtools`.
   - If a tab is already open to `file:///tmp/opencode/latex/<name>.pdf`, reload it in place with `navigate_page({ pageId, type: "reload" })`.
   - Otherwise, open it with `new_page({ url: "file:///tmp/opencode/latex/<name>.pdf" })`.
   - For complex TikZ/PGFPlots diagrams, optionally run `take_screenshot` on the PDF tab to verify there are no overlapping labels or clipped figures.
   - If `chrome-devtools` is unavailable, return both the saved `.tex` path and the `file:///tmp/opencode/latex/<name>.pdf` URL.

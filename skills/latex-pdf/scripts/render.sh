#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="${OPENCODE_LATEX_TMP:-/tmp/opencode/latex}"
FULL=0

if [[ "${1:-}" == "--full" ]]; then
  FULL=1
  shift
fi

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 [--full] <path-to-file.tex>" >&2
  exit 2
fi

TEX_FILE="$1"
if [[ ! -f "$TEX_FILE" ]]; then
  echo "Error: file not found: $TEX_FILE" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

ABS_TEX="$(realpath "$TEX_FILE")"
STEM="$(basename "$ABS_TEX" .tex)"
PDF_PATH="$OUT_DIR/$STEM.pdf"
LOG_FILE="$OUT_DIR/$STEM.log"

if [[ "$FULL" -eq 1 ]]; then
  if ! latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir="$OUT_DIR" "$ABS_TEX" >/dev/null 2>&1; then
    grep -n -A 4 '^!' "$LOG_FILE" 2>/dev/null | head -n 40 >&2 || tail -n 30 "$LOG_FILE" 2>/dev/null >&2
    exit 1
  fi
else
  if ! pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$OUT_DIR" "$ABS_TEX" >/dev/null 2>&1; then
    grep -n -A 4 '^!' "$LOG_FILE" 2>/dev/null | head -n 40 >&2 || tail -n 30 "$LOG_FILE" 2>/dev/null >&2
    exit 1
  fi
fi

echo "file://$PDF_PATH"

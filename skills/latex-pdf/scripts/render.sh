#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="${OPENCODE_LATEX_TMP:-/tmp/opencode/latex}"
FULL=0
PREVIEW=""

usage() {
  echo "Usage: $0 [--full] [--preview[=PAGE]] <path-to-file.tex>"
  echo "  --full          Use latexmk for multiple passes."
  echo "  --preview       Render all pages as PNGs and print their paths after the PDF URL."
  echo "  --preview=PAGE  Render only the given page (numbered from 1)."
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --full) FULL=1 ;;
    --preview) PREVIEW=all ;;
    --preview=*)
      PREVIEW="${1#*=}"
      if [[ ! "$PREVIEW" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: --preview requires a positive page number." >&2
        exit 2
      fi
      ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*) usage >&2; exit 2 ;;
    *) break ;;
  esac
  shift
done

if [[ $# -ne 1 ]]; then
  usage >&2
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

grep -F -e 'Overfull \hbox' -e 'Overfull \vbox' "$LOG_FILE" >&2 || true
echo "file://$PDF_PATH"

if [[ -n "$PREVIEW" ]]; then
  if ! command -v pdftoppm >/dev/null; then
    echo "Error: --preview requires pdftoppm (Poppler)." >&2
    exit 1
  fi

  pages=()
  if [[ "$PREVIEW" != all ]]; then
    pages=(-f "$PREVIEW" -l "$PREVIEW")
  fi

  # Keep the previous previews intact if the requested page cannot be rendered.
  preview_dir="$OUT_DIR/$STEM-preview"
  mkdir -p -- "$preview_dir"
  staging="$(mktemp -d "$preview_dir/.render.XXXXXXXX")"
  trap 'rm -rf -- "$staging"' EXIT
  pdftoppm -png -r 150 "${pages[@]}" "$PDF_PATH" "$staging/page"

  shopt -s nullglob
  images=("$staging"/page-*.png)
  if (( ${#images[@]} == 0 )); then
    echo "Error: no preview images produced for $PDF_PATH." >&2
    exit 1
  fi
  for old in "$preview_dir"/page-*.png; do
    if [[ "${old##*/}" =~ ^page-[0-9]+\.png$ ]]; then
      rm -f -- "$old"
    fi
  done
  for image in "${images[@]}"; do
    path="$preview_dir/${image##*/}"
    mv -- "$image" "$path"
    echo "$path"
  done
fi

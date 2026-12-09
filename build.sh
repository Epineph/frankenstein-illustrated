#!/usr/bin/env bash
# Build the illustrated book from its editable Markdown source.
set -euo pipefail

# Interface ------------------------------------------------------------------
function usage() {
  cat <<'HELP'
Usage: ./build.sh [all|pdf|epub|md|cover|--help]

  all    Rebuild the cover, A5 PDF, EPUB 3 and portable Markdown (default).
  pdf    Typeset the book using Pandoc and WeasyPrint.
  epub   Build a reflowable ebook using Pandoc and the bundled cover.
  md     Embed the three plates in a standalone Markdown using Python.
  cover  Refresh the ebook's typographic cover from the book metadata.

Edit frankenstein.md. The finished reading copies go in dist/.
The original in raw/ is kept unchanged. All assets are included locally.
HELP
}

function need() {
  if ! command -v "$1" > /dev/null; then
    printf 'Missing program: %s\nSee README.md for installation.\n' "$1" >&2
    exit 1
  fi
}

# Renderers ------------------------------------------------------------------
function make_pdf() {
  need pandoc
  need weasyprint
  pandoc "${from[@]}" --to=html5 --standalone --section-divs \
    --template=styles/print.html frankenstein.md -o "$temp/print.html"
  weasyprint --base-url "$PWD/" "$temp/print.html" "$temp/book.pdf"
  mv -- "$temp/book.pdf" "$stem.pdf"
}

function make_cover() {
  need pandoc
  need weasyprint
  need pdftoppm
  pandoc "${from[@]}" --to=html5 --standalone \
    --template=styles/cover.html frankenstein.md -o "$temp/cover.html"
  weasyprint --base-url "$PWD/" "$temp/cover.html" "$temp/cover.pdf"
  pdftoppm -f 1 -l 1 -r 300 -singlefile -jpeg -jpegopt quality=91 \
    "$temp/cover.pdf" "$temp/cover"
  mv -- "$temp/cover.jpg" assets/cover.jpg
}

function make_epub() {
  need pandoc
  pandoc "${from[@]}" --to=epub3 --split-level=1 --toc-depth=2 \
    --epub-title-page=false --epub-cover-image=assets/cover.jpg \
    --css=styles/epub.css frankenstein.md -o "$temp/book.epub"
  mv -- "$temp/book.epub" "$stem.epub"
}

function make_md() {
  need python3
  python3 scripts/portable.py frankenstein.md "$temp/book.md"
  mv -- "$temp/book.md" "$stem.md"
}

# Entry point ----------------------------------------------------------------
if (( $# > 1 )); then usage >&2; exit 2; fi
case "${1:-all}" in
  -h|--help) usage; exit 0 ;;
  all|pdf|epub|md|cover) target="${1:-all}" ;;
  *) usage >&2; exit 2 ;;
esac
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
mkdir -p -- dist
temp=$(mktemp -d -- "$PWD/.build.XXXXXXXX")
trap 'rm -rf -- "$temp"' EXIT
stem=dist/frankenstein-illustrated
# Each plate has descriptive alt text and a separate, visible caption.
reader=markdown+gfm_auto_identifiers-smart-implicit_figures
from=(--from="${reader}-tex_math_dollars-raw_tex")
case "$target" in
  all) make_cover; make_epub; make_md; make_pdf ;;
  cover) make_cover ;;
  epub) make_epub ;;
  md) make_md ;;
  pdf) make_pdf ;;
esac
printf 'Built %s successfully.\n' "$target"

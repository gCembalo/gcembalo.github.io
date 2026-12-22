#!/usr/bin/env bash
# Compress the large PDFs of the site with Ghostscript.
#
# For every PDF above the size threshold it:
#   1. makes a compressed copy in a temporary file;
#   2. checks that the copy is a valid PDF with the same number of pages;
#   3. replaces the original only if the copy is at least MIN_SAVING% smaller,
#      after saving the original in the backup folder (same relative path).
#
# Usage (from the repository root):
#   scripts/compress_pdfs.sh -l                  # only list the candidates
#   scripts/compress_pdfs.sh                     # compress PDFs > 5 MB in files/
#   scripts/compress_pdfs.sh -t 20               # only PDFs > 20 MB
#   scripts/compress_pdfs.sh -q printer          # higher quality (300 dpi)
#   scripts/compress_pdfs.sh files/exercises/P1  # only this folder or file
#
# Options:
#   -t MB       size threshold in MB (default 5)
#   -q PRESET   screen (72 dpi) | ebook (150 dpi, default) | printer (300 dpi)
#   -s PERCENT  minimum saving to replace a file (default 15)
#   -b DIR      backup folder (default ../pdf-backup, outside the repository)
#   -l          list the candidates and exit
#
# Requires: ghostscript (gs), pdfinfo (poppler-utils). On macOS: brew install ghostscript poppler

set -euo pipefail

THRESHOLD_MB=5
PRESET=ebook
MIN_SAVING=15
BACKUP_DIR="../pdf-backup"
LIST_ONLY=0

while getopts "t:q:s:b:l" opt; do
  case "$opt" in
    t) THRESHOLD_MB="$OPTARG" ;;
    q) PRESET="$OPTARG" ;;
    s) MIN_SAVING="$OPTARG" ;;
    b) BACKUP_DIR="$OPTARG" ;;
    l) LIST_ONLY=1 ;;
    *) echo "unknown option" >&2; exit 1 ;;
  esac
done
shift $((OPTIND - 1))
TARGET="${1:-files}"

case "$PRESET" in screen|ebook|printer) ;; *) echo "preset must be screen, ebook or printer" >&2; exit 1 ;; esac
command -v gs >/dev/null || { echo "ghostscript (gs) not found" >&2; exit 1; }
command -v pdfinfo >/dev/null || { echo "pdfinfo not found (poppler-utils)" >&2; exit 1; }

size_bytes() { stat -c %s "$1" 2>/dev/null || stat -f %z "$1"; }
pages() { pdfinfo "$1" 2>/dev/null | awk '/^Pages:/ {print $2}'; }
mb() { awk -v b="$1" 'BEGIN { printf "%.1f", b / 1048576 }'; }

threshold=$((THRESHOLD_MB * 1048576))
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

total_before=0
total_after=0
replaced=0

while IFS= read -r -d '' f; do
  before=$(size_bytes "$f")
  [ "$before" -lt "$threshold" ] && continue

  if [ "$LIST_ONLY" -eq 1 ]; then
    printf '%8s MB  %s\n' "$(mb "$before")" "$f"
    continue
  fi

  out="$tmp/out.pdf"
  rm -f "$out"
  if ! gs -q -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 "-dPDFSETTINGS=/$PRESET" \
       -dDetectDuplicateImages=true -dCompressFonts=true -dSubsetFonts=true \
       -dNOPAUSE -dBATCH -dSAFER "-sOutputFile=$out" "$f" 2>"$tmp/gs.err"; then
    printf 'FAILED   %s (ghostscript error, original kept)\n' "$f"
    continue
  fi

  p_before=$(pages "$f"); p_after=$(pages "$out")
  if [ -z "$p_after" ] || [ "$p_before" != "$p_after" ]; then
    printf 'SKIPPED  %s (page count differs: %s vs %s, original kept)\n' "$f" "$p_before" "${p_after:-?}"
    continue
  fi

  after=$(size_bytes "$out")
  saving=$(( (before - after) * 100 / before ))
  if [ "$saving" -lt "$MIN_SAVING" ]; then
    printf 'KEPT     %s (%s MB, only %d%% smaller)\n' "$f" "$(mb "$before")" "$saving"
    continue
  fi

  mkdir -p "$BACKUP_DIR/$(dirname "$f")"
  [ -e "$BACKUP_DIR/$f" ] || cp "$f" "$BACKUP_DIR/$f"
  cp "$out" "$f"
  printf 'OK       %s: %s MB -> %s MB (-%d%%)\n' "$f" "$(mb "$before")" "$(mb "$after")" "$saving"
  total_before=$((total_before + before))
  total_after=$((total_after + after))
  replaced=$((replaced + 1))
done < <(find "$TARGET" -type f -iname '*.pdf' -print0 | sort -z)

if [ "$LIST_ONLY" -eq 0 ]; then
  echo
  echo "Replaced $replaced file(s): $(mb "$total_before") MB -> $(mb "$total_after") MB"
  echo "Originals saved in: $BACKUP_DIR"
  echo "Check a few PDFs by eye (handwriting, formulas, links) before committing."
fi

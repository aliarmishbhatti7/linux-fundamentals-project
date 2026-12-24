#!/usr/bin/env bash
# backup.sh: tar.gz backup of the site folder, keep only the last 3.
# Usage: ./backup.sh [site_folder]
# Exit codes: 0 ok, 1 bad input, 2 backup failed, 3 cleanup failed
set -u -o pipefail
SRC="${1:-$(cd "$(dirname "$0")/.." && pwd)/site}"
DEST="$HOME/backups"
if [[ $# -gt 1 || ! -d "$SRC" ]]; then
  echo "ERROR: site folder not found: $SRC" >&2; exit 1
fi
mkdir -p "$DEST" || { echo "ERROR: cannot create $DEST" >&2; exit 2; }
FILE="$DEST/site-$(date +%Y%m%d-%H%M%S).tar.gz"
if ! tar -czf "$FILE" -C "$(dirname "$SRC")" "$(basename "$SRC")"; then
  rm -f "$FILE"; echo "ERROR: backup failed" >&2; exit 2
fi
ls -1t "$DEST"/site-*.tar.gz | tail -n +4 | xargs -r rm -- \
  || { echo "ERROR: could not delete old backups" >&2; exit 3; }
echo "$(date '+%F %T') Backup created: $FILE"

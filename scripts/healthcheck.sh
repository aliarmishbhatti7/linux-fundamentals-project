#!/usr/bin/env bash
# healthcheck.sh: read the HTTP status of /health.txt and log the result.
# Usage: ./healthcheck.sh [url]
# Exit codes: 0 healthy (200), 1 unhealthy or bad input
set -u
URL="${1:-http://localhost/health.txt}"
if [[ $# -gt 1 || ! "$URL" =~ ^https?:// ]]; then
  echo "Usage: $0 [http://host/health.txt]" >&2; exit 1
fi
LOG="$HOME/logs/health.log"
mkdir -p "$(dirname "$LOG")" || { echo "ERROR: cannot create log folder" >&2; exit 1; }
CODE="$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$URL")"
if [[ "$CODE" == "200" ]]; then
  echo "$(date '+%F %T') OK status=$CODE" | tee -a "$LOG"
  exit 0
fi
echo "$(date '+%F %T') FAIL status=$CODE" >> "$LOG"
echo "ERROR: $URL is not healthy (status $CODE)" >&2
exit 1

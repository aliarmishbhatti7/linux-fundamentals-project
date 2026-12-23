#!/usr/bin/env bash
# deploy.sh: build the image, replace the old container, then check health.
# Usage: ./deploy.sh [version]   (default 1.0)
# Exit codes: 0 ok, 1 bad input, 2 build failed, 3 container failed, 4 health failed
set -u
VERSION="${1:-1.0}"
if [[ $# -gt 1 || ! "$VERSION" =~ ^[0-9]+\.[0-9]+$ ]]; then
  echo "Usage: $0 [version like 1.0]" >&2; exit 1
fi
DIR="$(cd "$(dirname "$0")/.." && pwd)"
if ! command -v docker >/dev/null || [[ ! -f "$DIR/Dockerfile" ]]; then
  echo "ERROR: docker or Dockerfile not found" >&2; exit 1
fi
docker build -t "mysite:$VERSION" "$DIR" || { echo "ERROR: build failed" >&2; exit 2; }
if docker container inspect mysite >/dev/null 2>&1; then
  docker rm -f mysite >/dev/null || { echo "ERROR: cannot remove old container" >&2; exit 3; }
fi
docker run -d --name mysite --restart unless-stopped -p 80:80 "mysite:$VERSION" \
  || { echo "ERROR: container did not start" >&2; exit 3; }
sleep 3
"$DIR/scripts/healthcheck.sh" || { echo "ERROR: health check failed" >&2; exit 4; }
echo "Deploy successful: mysite:$VERSION"

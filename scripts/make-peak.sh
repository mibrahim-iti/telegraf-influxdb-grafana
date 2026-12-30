#!/usr/bin/env bash
# Keeps all processor cores busy for three seconds, so the agents have something to see.
set -euo pipefail
cd "$(dirname "$0")/.."

docker compose exec -T telegraf-2s bash -c '
  for _ in $(seq "$(nproc)"); do
    timeout 3 sha256sum /dev/zero &
  done
  wait'

echo "Done. The peak is on the dashboard System in about 10 seconds."

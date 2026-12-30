#!/usr/bin/env bash
# Creates .env with your own random passwords and token. An existing .env stays as it is.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -f .env ]; then
  echo ".env exists already, nothing changed"
  exit 0
fi

umask 077
while IFS= read -r line; do
  case "$line" in
    *_PASSWORD= | *_TOKEN=) echo "${line}$(openssl rand -hex 24)" ;;
    *) echo "$line" ;;
  esac
done < .env.example > .env

echo "Created .env. Start with: docker compose up -d"

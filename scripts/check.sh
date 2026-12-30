#!/usr/bin/env bash
# Checks the running stack: each agent delivers values, and Grafana reaches both databases and has both dashboards.
set -euo pipefail
cd "$(dirname "$0")/.."

readonly TRIES=30
readonly PAUSE_SECONDS=3

setting() {
  sed -n "s/^$1=//p" .env
}

grafana() {
  printf 'user = "admin:%s"' "$(setting GRAFANA_PASSWORD)" | curl --silent --fail --config - "http://127.0.0.1:$(setting GRAFANA_PORT)/api/$1"
}

agent_delivers() {
  local query="from(bucket: \"$(setting INFLUXDB_BUCKET)\") |> range(start: -1m) |> filter(fn: (r) => r.host == \"$1\") |> limit(n: 1)"
  [[ "$(docker compose exec -T influxdb influx query --raw "$query")" == *"$1"* ]]
}

datasource_works() {
  [[ "$(grafana "datasources/uid/$1/health")" == *'"status":"OK"'* ]]
}

dashboard_exists() {
  [[ "$(grafana "dashboards/uid/$1")" == *'"dashboard"'* ]]
}

check() {
  local name="$1"
  shift
  for _ in $(seq "$TRIES"); do
    if "$@" > /dev/null 2>&1; then
      echo "ok      $name"
      return
    fi
    sleep "$PAUSE_SECONDS"
  done
  echo "FAILED  $name" >&2
  exit 1
}

for agent in agent-2s agent-5s agent-10s agent-postgres; do
  check "$agent delivers values" agent_delivers "$agent"
done
for datasource in influxdb postgres; do
  check "Grafana reaches $datasource" datasource_works "$datasource"
done
for dashboard in system postgres; do
  check "Grafana has the dashboard $dashboard" dashboard_exists "$dashboard"
done

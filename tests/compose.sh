#!/usr/bin/env bash
# Exercise each download in its own Compose project, without inheriting API keys.
set -euo pipefail
cd "$(dirname "$0")/.."
unset ANTHROPIC_API_KEY COMPOSE_PROFILES
file=${1:?Pass quick-start.yml, simple.yml or light-get-started.yaml}
case "$file" in
  quick-start.yml) databases=(postgresql postgresql-2) ;;
  light-get-started.yaml|simple.yml) databases=(postgresql) ;;
  *) exit 2 ;;
esac
args=(-p "smoke-$$-$RANDOM" -f "$file")
if [[ $# == 2 ]]; then
  [[ $2 == oci://127.0.0.1:* ]] || exit 2
  args=(-f "$2")
fi
compose() { docker compose --env-file /dev/null "${args[@]}" "$@"; }
broker() { compose exec -T redpanda-0 rpk "$@"; }
cleanup() {
  if [[ $? != 0 ]]; then
    compose ps -a || true
    compose logs --tail 40 || true
  fi
  compose down --volumes --timeout 10
}

# Published configurations carry explicit volume and network names. Never adopt
# or tear down a pre-existing installation when running this smoke test locally.
model=$(compose config --format json)
existing=$(docker volume ls -q && docker network ls --format '{{.Name}}')
jq -e --arg existing "$existing" '
  ($existing | split("\n")) as $used |
  all((.volumes[], .networks[]); .name as $name | $used | index($name) == null) and
  all(.services[]; .container_name == null) and
  all(.services[].ports[]?; .host_ip == "127.0.0.1") and
  ([.services[].ports[]?.target] | sort) ==
    (if .services["redpanda-0"] then [8080,8081,19092] else [8080] end) and
  .services["conduktor-console"].environment["CDK_MONITORING_CALLBACK-URL"]
    == "http://conduktor-console:8080/monitoring/api/"' <<< "$model"
trap cleanup EXIT

database_ids() {
  for db in "${databases[@]}"; do
    compose exec -T "$db" psql -U conduktor -d postgres -Atc "SELECT system_identifier FROM pg_control_system()"
  done
}

traffic_ready() {
  local registry
  registry="http://$(compose port redpanda-0 8081)"
  curl -fsS --max-time 5 "$registry/subjects/payments.transactions-value/versions" |
    jq -e 'length >= 3' >/dev/null || return 1
  broker group describe invoice-service sales-analytics sales-audit --format json |
    jq -e 'length == 3 and all(.[]; .state == "Stable" and .members > 0 and
      any(.partitions[]; .current_offset > 0))' >/dev/null || return 1
}

for run in first restart; do
  compose up -d --wait --wait-timeout 180
  curl -fsS --max-time 10 "http://$(compose port conduktor-console 8080)/api/health/ready" >/dev/null
  ids=$(database_ids)
  [[ -n "$ids" ]]
  if [[ $run == first ]]; then
    initial_ids=$ids
  else
    [[ "$ids" == "$initial_ids" ]]
  fi
  # A probe can reach the server before it has finished crash recovery.
  compose logs --no-color "${databases[@]}" | awk '
    /FATAL:/ && !/FATAL:[[:space:]]+the database system is starting up[[:space:]]*$/ { print; failed=1 }
    END { exit failed }
  '
  if [[ "$file" != simple.yml ]]; then
    broker cluster info -X brokers=127.0.0.1:19092 --format json |
      jq -e --arg address "$(compose port redpanda-0 19092)" '
        any(.brokers[]; "\(.host):\(.port)" == $address)'
    curl -fsS --max-time 5 "http://$(compose port redpanda-0 8081)/subjects" >/dev/null
    compose exec -T conduktor-console curl -fsS http://redpanda-0:8081/subjects >/dev/null
    if [[ $run == first ]]; then
      broker topic create restart-probe
    else
      broker topic describe restart-probe
    fi
  fi
  if [[ "$file" == quick-start.yml ]]; then
    deadline=$((SECONDS + 90))
    until traffic_ready; do
      if (( SECONDS >= deadline )); then
        broker group list
        echo "Expected schema versions and committed consumer offsets" >&2
        exit 1
      fi
      sleep 2
    done
  fi
  echo "$file: $run passed"
  if [[ $run == first ]]; then compose down --timeout 10; fi
done

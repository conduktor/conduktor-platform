#!/usr/bin/env bash
# Exercise the same OCI pull, restart and promotion on PRs without Docker Hub credentials.
set -euo pipefail
cd "$(dirname "$0")/.."
layout=${1:?Pass an output directory for the OCI layout}
work=$(mktemp -d)
registry_id=
cleanup() {
  if [[ -n $registry_id ]]; then docker stop "$registry_id" >/dev/null; fi
  rm -rf "$work"
}
trap cleanup EXIT

# Compose fetches OCI artifacts over HTTPS, including on loopback.
mkdir "$work/tls"
export SSL_CERT_FILE="$work/tls/cert.pem"
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=localhost \
  -addext 'subjectAltName=IP:127.0.0.1' -keyout "$work/tls/key.pem" -out "$SSL_CERT_FILE" 2>/dev/null
registry_id=$(docker run --rm -d -p 127.0.0.1::5000 -v "$work/tls:/tls:ro" \
  -e REGISTRY_HTTP_TLS_CERTIFICATE=/tls/cert.pem -e REGISTRY_HTTP_TLS_KEY=/tls/key.pem \
  registry:3@sha256:b16f50434f3fc0f545c4b340b166b0d80f229c027859729bff1407396d006586)
registry=$(docker port "$registry_id" 5000/tcp)
curl -fsS --retry 5 --retry-connrefused --cacert "$SSL_CERT_FILE" "https://$registry/v2/" >/dev/null
repo="$registry/conduktor/demo"

# Keep the optional model key and port overrides on the end user's machine.
unset ANTHROPIC_API_KEY CONDUKTOR_CONSOLE_PORT CONDUKTOR_SCHEMA_REGISTRY_PORT CONDUKTOR_KAFKA_PORT
for tag in latest console; do
  case "$tag" in
    latest) file=quick-start.yml; project=conduktor-demo ;;
    console) file=simple.yml; project=conduktor-console-local ;;
  esac
  docker compose --env-file /dev/null -p "$project" -f "$file" config --resolve-image-digests > "$work/compose.yaml"
  docker compose --env-file /dev/null -f "$work/compose.yaml" config --format json |
    jq -e --arg name "$project" '
      .name == $name and all(.services[]; .image | test("@sha256:[a-f0-9]{64}$")) and
      (.services["conduktor-console"].environment | has("ANTHROPIC_API_KEY") and .ANTHROPIC_API_KEY == null)'
  docker compose --env-file /dev/null -f "$work/compose.yaml" publish --yes "$repo:candidate-$tag"
  digest=$(oras resolve "$repo:candidate-$tag")
  bash tests/compose.sh "$file" "oci://$repo@$digest"
  oras cp --to-oci-layout "$repo@$digest" "$layout:$tag"
  [[ $(oras resolve --oci-layout "$layout:$tag") == "$digest" ]]
done

bash scripts/promote-compose.sh "$layout" "$repo" test
for ref in "$repo" "$repo:console"; do
  ANTHROPIC_API_KEY=runtime-check docker compose --env-file /dev/null -f "oci://$ref" config --format json |
    jq -e '.services["conduktor-console"].environment.ANTHROPIC_API_KEY == "runtime-check"'
done

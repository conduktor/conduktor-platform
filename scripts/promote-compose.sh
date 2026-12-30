#!/usr/bin/env bash
# Publish the manifests that passed the smoke tests without re-rendering their images.
set -euo pipefail
layout=${1:?Pass the tested OCI layout}
repo=${2:?Pass the destination repository}
revision=${3:?Pass the source revision}
declare -A digests
for tag in latest console; do
  digest=$(oras resolve --oci-layout "$layout:$tag")
  snapshot="git-$revision"
  if [[ $tag == console ]]; then snapshot="console-$snapshot"; fi
  oras cp --from-oci-layout "$layout@$digest" "$repo:$snapshot"
  [[ $(oras resolve "$repo:$snapshot") == "$digest" ]]
  digests[$tag]=$digest
done

# Both snapshots must be available before either public entry point moves.
for tag in console latest; do
  oras tag "$repo@${digests[$tag]}" "$tag"
  [[ $(oras resolve "$repo:$tag") == "${digests[$tag]}" ]]
done

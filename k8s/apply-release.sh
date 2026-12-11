#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
sha="${1:?Usage: bash k8s/apply-release.sh FULL_COMMIT_SHA}"
[[ "$sha" =~ ^[a-f0-9]{40}$ ]] || { echo "Expected a full 40-character Git SHA" >&2; exit 1; }
kubectl --context kind-conduit apply -f namespace.yaml
k=(kubectl --context kind-conduit -n conduit)
"${k[@]}" get secret conduit web >/dev/null
"${k[@]}" apply -f db.yaml
"${k[@]}" rollout status statefulset/db --timeout=180s
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for file in migrate api web; do
  sed "s/RELEASE_SHA/$sha/g" "$file.yaml" > "$tmp/$file.yaml"
done
"${k[@]}" delete job migrate --ignore-not-found --wait=true
"${k[@]}" apply -f "$tmp/migrate.yaml"
"${k[@]}" wait --for=condition=complete job/migrate --timeout=180s
"${k[@]}" apply -f "$tmp/api.yaml"
"${k[@]}" rollout status deployment/api --timeout=180s
"${k[@]}" apply -f "$tmp/web.yaml"
"${k[@]}" rollout status deployment/web --timeout=180s
"${k[@]}" get pods,pvc,services
"${k[@]}" exec deployment/api -- curl -fsS http://127.0.0.1:8000/api/health-check

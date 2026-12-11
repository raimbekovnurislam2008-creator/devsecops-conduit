# Lesson 09 · local Kubernetes

Run from Ubuntu/WSL, with Docker Desktop, kind, kubectl and openssl installed. Use a full SHA whose main-branch build-images job passed. Packages must be publicly readable, or use authorized registry credentials locally.

```bash
kind create cluster --config k8s/kind-cluster.yaml
kubectl --context kind-conduit apply -f k8s/namespace.yaml
kubectl --context kind-conduit -n conduit create secret generic conduit \
  --from-literal=APP_ENV=prod \
  --from-literal=SECRET_KEY="$(openssl rand -hex 32)" \
  --from-literal=JWT_SECRET_KEY="$(openssl rand -hex 32)" \
  --from-literal=POSTGRES_USER=conduit \
  --from-literal=POSTGRES_PASSWORD="$(openssl rand -hex 16)" \
  --from-literal=POSTGRES_DB=conduit \
  --from-literal=POSTGRES_PORT=5432
kubectl --context kind-conduit -n conduit create secret generic web \
  --from-literal=SESSION_SECRET="$(openssl rand -hex 32)"
git fetch origin main
bash k8s/apply-release.sh "$(git rev-parse origin/main)"
```

The script renders the three image manifests with the chosen SHA without changing tracked files. Secrets are created once; do not recreate them on a cluster with existing data. Open http://localhost:8080, sign up, publish an article, and follow the failure/recovery exercises in [Lesson 09](../lessons/09.md). The cluster uses a separate database from production.

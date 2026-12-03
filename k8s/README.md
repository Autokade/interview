# Phase 3: Kubernetes Deployment (`k8s/`)

## What It Does
Deploys the containerized Flask app to a Kubernetes cluster with 2 replicas and exposes it via a `NodePort` service.

## How It Works
- **`deployment.yaml`**:
  - Creates a `Deployment` named `flask-app` with `replicas: 2`.
  - Uses `DOCKERHUB_USER/flask-app:latest` (replaced at apply time by `run_phases.sh` or `Jenkinsfile`).
  - Configures `livenessProbe` and `readinessProbe` against `GET /health` on port `5000`.
- **`service.yaml`**:
  - Creates a `NodePort` `Service` named `flask-app-service`.
  - Maps port `80` (service) -> `5000` (container) and exposes node port `30080`.

## Usage
```bash
sed "s|DOCKERHUB_USER/flask-app:latest|<dockerhub-user>/flask-app:latest|g" k8s/deployment.yaml | kubectl apply -f -
kubectl apply -f k8s/service.yaml
kubectl get pods,svc
```

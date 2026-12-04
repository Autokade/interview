# Phase 3: Kubernetes Deployment (`k8s/`)

## What It Does
Deploys the containerized Flask app to a Kubernetes cluster with 2 replicas and exposes it via a `NodePort` service.

## How It Works
- **`deployment.yaml`**:
  - Creates a `Deployment` named `flask-app` with `replicas: 2`.
  - Uses `autokade/flask-app:latest` (the Jenkins pipeline replaces the tag with the build number).
  - Configures `livenessProbe` and `readinessProbe` against `GET /health` on port `5000`.
- **`service.yaml`**:
  - Creates a `NodePort` `Service` named `flask-app-service`.
  - Maps port `80` (service) -> `5000` (container) and exposes node port `30080`.

## Usage
```bash
minikube start --driver=docker
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/flask-app
kubectl get pods,svc
```

## Open in the Browser
```bash
minikube service flask-app-service --url
```
Open the printed URL and keep the terminal open while using it.

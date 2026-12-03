# DevOps Interview Project

A small end-to-end DevOps demo: a Flask web app, containerized with Docker, built and deployed to Kubernetes by a Jenkins pipeline, with optional Azure Blob Storage integration and a system-monitoring script.

## Project Structure

```
.
├── flask-app/
│   ├── app.py              # Flask application
│   ├── requirements.txt    # Python dependencies (Flask, Gunicorn)
│   ├── Dockerfile          # Image based on python:3.11-slim, served by Gunicorn
│   └── .dockerignore
├── k8s/
│   ├── deployment.yaml     # 2 replicas, liveness/readiness probes on /health
│   └── service.yaml        # NodePort service (80 -> 5000, nodePort 30080)
├── azure/
│   └── setup_storage.sh    # Provisions resource group, storage account, blob container
├── scripts/
│   └── system_monitor.sh   # Logs CPU / memory / disk usage, optionally uploads to Azure
├── Jenkinsfile             # CI/CD pipeline: checkout -> build/push image -> deploy
└── .gitignore
```

## Flask App

| Endpoint  | Description |
|-----------|-------------|
| `/`       | HTML landing page |
| `/health` | Health check, returns `{"status": "ok"}` (used by the Kubernetes probes) |
| `/status` | Reports whether the app runs in `azure` or `local` mode, based on the `AZURE_STORAGE_ACCOUNT` / `AZURE_CONTAINER_NAME` environment variables |

### Run locally

```bash
cd flask-app
pip install -r requirements.txt
python app.py            # http://localhost:5000
```

### Run with Docker

```bash
docker build -t flask-app ./flask-app
docker run -p 5000:5000 flask-app
```

## Kubernetes

The manifests in `k8s/` deploy the app with two replicas and expose it on NodePort `30080`.

Before applying manually, replace the `DOCKERHUB_USER` placeholder in `deployment.yaml` with your Docker Hub username:

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/flask-app
```

Then open `http://<node-ip>:30080`.

The deployment optionally loads environment variables from a Secret named `azure-creds` (the app still starts if it does not exist). To enable Azure mode:

```bash
kubectl create secret generic azure-creds \
  --from-literal=AZURE_STORAGE_ACCOUNT=<account> \
  --from-literal=AZURE_CONTAINER_NAME=<container>
```

## Jenkins Pipeline

The `Jenkinsfile` runs three stages:

1. **Checkout**: pulls the source from SCM.
2. **Build & Push Docker Image**: builds `flask-app`, tags it with the build number and `latest`, and pushes both to Docker Hub.
3. **Deploy to Kubernetes**: substitutes the build-numbered image into `deployment.yaml`, applies the manifests, and waits for the rollout to finish.

### Setup required

- Replace `DOCKERHUB_USER` in the `Jenkinsfile` (`DOCKER_IMAGE`) with your Docker Hub username.
- Create these Jenkins credentials:
  - `dockerhub-creds`: Username with password (Docker Hub)
  - `kubeconfig-file`: Secret file (kubeconfig for the target cluster)
- The Jenkins agent needs `docker` and `kubectl` installed.

## Azure Blob Storage (optional)

`azure/setup_storage.sh` uses the Azure CLI to create a resource group, a Standard_LRS storage account, and a blob container, uploads a sample file, and writes the resulting settings to a local `.env` file.

```bash
az login
./azure/setup_storage.sh
```

Defaults can be overridden through environment variables:

| Variable | Default |
|----------|---------|
| `AZURE_RESOURCE_GROUP`  | `devops-interview-isc-rg` |
| `AZURE_LOCATION`        | `indiasouthcentral` |
| `AZURE_STORAGE_ACCOUNT` | `devopsstorage<random>` (must be globally unique, lowercase, 3-24 chars) |
| `AZURE_CONTAINER_NAME`  | `sample-blobs` |

To remove everything afterwards:

```bash
az group delete --name <resource-group> --yes --no-wait
```

## System Monitor

`scripts/system_monitor.sh` appends a timestamped snapshot of CPU, memory, and root-disk usage to `~/logs/system_monitor.log`. If `AZURE_STORAGE_ACCOUNT` is set (for example via `.env`) and the `az` CLI is installed, it also uploads the log to Blob Storage.

```bash
./scripts/system_monitor.sh
```

To run it every 5 minutes via cron:

```cron
*/5 * * * * /path/to/scripts/system_monitor.sh
```

## Configuration

Local settings live in a `.env` file at the project root (git-ignored). The Azure setup script creates it, and the monitor script loads it automatically.

## Prerequisites

Python 3.11+, Docker, `kubectl` with a Kubernetes cluster, Jenkins, and the Azure CLI (the last only for the optional Azure features).
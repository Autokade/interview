# DevOps Project

This repository is organized into 5 phases, orchestrated by [run_phases.sh](run_phases.sh), with an interactive credential helper in [update_credentials.sh](update_credentials.sh) and a CI/CD pipeline in [Jenkinsfile](Jenkinsfile).

## Structure

- [scripts/](scripts/README.md) — **Phase 1**: Linux system monitoring script (`system_monitor.sh`) and cron scheduling.
- [flask-app/](flask-app/README.md) — **Phase 2**: Containerized Python Flask web app (`app.py`, `Dockerfile`, `requirements.txt`).
- [k8s/](k8s/README.md) — **Phase 3**: Kubernetes `Deployment` and `NodePort` `Service` manifests.
- [azure/](azure/README.md) — **Phase 4**: Azure CLI script (`setup_storage.sh`) to provision a Resource Group, Storage Account, and Blob Container.
- `Jenkinsfile` — **Phase 5**: Declarative Jenkins pipeline that builds, pushes to Docker Hub, and deploys to Kubernetes.

## Quick Start

- Run phases interactively:
  ```bash
  ./run_phases.sh
  ```
- Update Docker Hub, Azure, Git, or custom `.env` credentials:
  ```bash
  ./update_credentials.sh
  ```

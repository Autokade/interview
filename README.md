# DevOps Interview Project

A Flask web app containerized with Docker, deployed to Kubernetes (minikube) by a Jenkins pipeline, plus a system monitoring script and Azure Blob Storage setup.

## Tasks

| Task | Topic | README |
|------|-------|--------|
| 1 | Linux and shell scripting | [scripts/](scripts/README.md) |
| 2 | Containerisation | [flask-app/](flask-app/README.md) |
| 3 | Kubernetes | [k8s/](k8s/README.md) |
| 4 | Microsoft Azure | [azure/](azure/README.md) |
| 5 | CI/CD with Jenkins | [jenkins/](jenkins/README.md) |

## Project Structure
```
.
├── scripts/      # CPU, memory and disk monitor (cron, every 15 minutes)
├── flask-app/    # Flask app and Dockerfile
├── k8s/          # Deployment and NodePort Service
├── azure/        # Resource group, storage account, blob container
├── jenkins/      # Jenkins image and setup guide
└── Jenkinsfile   # Pipeline: checkout, build and push, deploy
```

All data used is sample data. Secrets are not committed.

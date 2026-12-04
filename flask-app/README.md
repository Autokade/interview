# Phase 2: Containerized Flask App (`flask-app/`)

## What It Does
A lightweight Python Flask web application packaged in a Docker image using `gunicorn`.

## How It Works
- **`app.py`**:
  - `GET /`: Returns an HTML page (`Hello from Flask!`).
  - `GET /health`: Returns `{"status": "ok"}` with HTTP `200` (used by Kubernetes liveness/readiness probes).
- **`Dockerfile`**:
  - Uses `python:3.11-slim` as the base image.
  - Installs dependencies from `requirements.txt`.
  - Exposes port `5000` and starts `gunicorn --bind 0.0.0.0:5000 --workers 2 app:app`.

## Usage
```bash
cd flask-app
docker build -t autokade/flask-app:latest .
docker run -d --name flask-app -p 5000:5000 autokade/flask-app:latest
```
Then visit `http://localhost:5000` or `http://localhost:5000/health`.

## Push to Docker Hub
```bash
docker login
docker push autokade/flask-app:latest
```
Image: https://hub.docker.com/r/autokade/flask-app

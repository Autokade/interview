# Phase 5: CI/CD with Jenkins (`jenkins/`)

## What It Does
Jenkins runs in a Docker container. The `flask-pipeline` job pulls this repository from GitHub, builds and pushes the Docker image, and deploys it to minikube.

## Flow
GitHub → Jenkins → Docker Hub → minikube

| Stage | Action |
|-------|--------|
| Checkout | Pulls the `main` branch |
| Build & Push | Builds `autokade/flask-app`, tags it with the build number and `latest`, pushes both |
| Deploy | Applies the manifests with the new tag and waits for the rollout |

## Setup

### 1. Build the Jenkins image
The `Dockerfile` here adds the Docker CLI and `kubectl` to `jenkins/jenkins:lts`.
```bash
docker build -t jenkins-docker ./jenkins
```

### 2. Run Jenkins
```bash
docker run -d --name jenkins -p 8080:8080 -p 50000:50000 -u root \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins-docker
docker network connect minikube jenkins
```
- `jenkins_home` keeps jobs and credentials across restarts.
- The Docker socket lets Jenkins build images using the host's Docker.

### 3. Create a kubeconfig for Jenkins
```bash
kubectl config view --raw --minify --flatten > ~/jenkins-kubeconfig.yaml
sed -i "s|server: .*|server: https://$(minikube ip):8443|" ~/jenkins-kubeconfig.yaml
```
The default server address is not reachable from the Jenkins container, so it is replaced with the minikube IP. This file contains cluster keys and is not committed.

### 4. Unlock Jenkins
```bash
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```
Open `http://localhost:8080` and complete the setup.

### 5. Add credentials
Under **Manage Jenkins → Credentials**:

| ID | Kind | Purpose |
|----|------|---------|
| `dockerhub-creds` | Username with password | Docker Hub login |
| `kubeconfig-file` | Secret file | Cluster access |

The `Jenkinsfile` refers to these by ID, so no secrets are stored in the repository.

### 6. Create the job
- Type: **Pipeline**, name `flask-pipeline`
- Definition: **Pipeline script from SCM** (Git)
- Repository: `https://github.com/Autokade/interview.git`
- Branch: `*/main`, Script Path: `Jenkinsfile`

## Run
```bash
minikube start
docker start jenkins
```
Open `http://localhost:8080`, select `flask-pipeline` and click **Build Now**.

## Verify
```bash
kubectl get deployment flask-app -o wide
kubectl get pods,svc
minikube service flask-app-service --url
```

## Limitations
This is a local demo setup. Jenkins runs as root with access to the host's Docker socket, which should not be done in production.

# DevOps Automated Deployment Script
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## Overview
This project contains a Bash script (`deploy.sh`) that automates the deployment of a Dockerized application to a remote Linux server. It handles repository cloning, server setup, Docker container deployment, Nginx reverse proxy configuration, and validation of application accessibility.

The script is production-ready, idempotent, and includes logging and error handling to ensure reliable deployments.

---

## Features
- Fully automated deployment to a remote Linux server
- Supports both Dockerfile and Docker Compose applications
- Installs Docker, Docker Compose, and Nginx if missing
- Configures Nginx as a reverse proxy
- Transfers project files safely to the remote server
- Cleans up old containers and avoids port conflicts
- Logs every step of deployment with timestamps
- Validates that the application is running and accessible
- Idempotent: safe to run multiple times without breaking existing setup

---

## Requirements
- Linux or WSL environment
- Git installed
- SSH key access to remote server
- GitHub Personal Access Token (PAT) for private repositories
- Remote server running Ubuntu 24.04 LTS (tested)
- Ports 80 (HTTP) and your app’s internal port accessible on the server

---

## Setup

1. Clone this repository:

```bash
git clone https://github.com/AzubuikeGodfirst/devops-deploy-script.git
cd devops-deploy-script
````

2. Make the script executable:

```bash
chmod +x deploy.sh
```

3. Ensure your SSH key has proper permissions:

```bash
chmod 400 ~/.ssh/stage0-key.pem
```

---

## Usage

Run the script and follow the prompts:

```bash
./deploy.sh
```

**Inputs required:**

* Git repository URL
* GitHub Personal Access Token (PAT)
* Branch name (default: main)
* Remote SSH username
* Remote server IP
* SSH key path
* Application port (e.g., 3000)

---

## Example Input

```text
Git Repo URL: https://github.com/AzubuikeGodfirst/devops-test-app.git
Personal Access Token: [hidden]
Branch: main
SSH User: ubuntu
Server IP: 13.51.70.127
SSH Key Path: ~/.ssh/stage0-key.pem
App Internal Port: 3000
```

---

## Logs

All deployment steps and errors are logged in a timestamped file:

```text
deploy_YYYYMMDD_HHMMSS.log
```

---

## Validation

The script verifies:

* Docker container is running
* Nginx is serving traffic correctly
* Application is accessible via the server’s public IP

Manual test:

```text
http://<REMOTE_SERVER_IP>/
```

---

## Optional Cleanup

To remove all deployed resources:

```bash
./deploy.sh --cleanup
```

---

## Author

Azubuike Godfirst
[GitHub Profile](https://github.com/AzubuikeGodfirst)

---

## License

MIT License
[See License](https://opensource.org/licenses/MIT)



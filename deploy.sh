#!/bin/bash
# =========================================
# deploy.sh — Automated Docker App Deployment
# Version: 1.0
# Author: Azubuike Godfirst
# Description: Automates deployment of a Dockerized app
# =========================================

set -euo pipefail

# ----------- Logging Setup -----------
LOG_FILE="deploy_$(date +%Y%m%d_%H%M%S).log"
log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}
trap 'log "Script failed at line $LINENO"; exit 1' ERR

# ----------- Step 1: Collect User Input -----------
read -p "Git Repo URL: " GIT_URL
read -s -p "Personal Access Token: " PAT
echo ""
read -p "Branch (default main): " BRANCH
BRANCH=${BRANCH:-main}
read -p "Remote SSH username: " SSH_USER
read -p "Remote server IP: " SSH_IP
read -p "SSH key path: " SSH_KEY
read -p "App internal port (e.g. 3000): " APP_PORT

log "User inputs collected."

REPO_NAME=$(basename "$GIT_URL" .git)

# ----------- Step 2: Clone or Update Repository -----------
if [ -d "$REPO_NAME" ]; then
    log "Repository exists, pulling latest changes..."
    cd "$REPO_NAME"
    git checkout "$BRANCH"
    git pull origin "$BRANCH"
else
    log "Cloning repository..."
    git clone -b "$BRANCH" "$GIT_URL"
    cd "$REPO_NAME"
fi

# ----------- Step 3: Verify Docker Files -----------
if [[ ! -f Dockerfile && ! -f docker-compose.yml ]]; then
  log "Error: No Dockerfile or docker-compose.yml found!"
  exit 1
fi
log "Docker configuration file found."

# ----------- Step 4: Prepare Remote Server -----------
log "Preparing remote server..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_IP" << 'EOF'
sudo apt update -y
sudo apt install -y docker.io docker-compose nginx
sudo systemctl enable docker
sudo systemctl start docker
sudo usermod -aG docker $USER
EOF

# ----------- Step 5: Transfer Files -----------
log "Transferring project files..."
rsync -avz -e "ssh -i $SSH_KEY" ./ "$SSH_USER@$SSH_IP:~/$REPO_NAME/"

# ----------- Step 6: Deploy Docker App -----------
log "Deploying Docker container..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_IP" << EOF
cd ~/$REPO_NAME
docker rm -f app 2>/dev/null || true

if [ -f docker-compose.yml ]; then
    docker-compose down || true
    docker-compose up -d --build
else
    docker build -t app .
    docker run -d --name app -p $APP_PORT:80 app
fi
EOF

log "Docker app deployed."

# ----------- Step 7: Configure Nginx -----------
log "Configuring Nginx..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_IP" << EOF
if ! command -v nginx &> /dev/null; then
    sudo apt update -y
    sudo apt install -y nginx
fi

sudo systemctl stop nginx || true
sudo rm -f /etc/nginx/sites-enabled/app
sudo rm -f /etc/nginx/sites-available/app

sudo tee /etc/nginx/sites-available/app > /dev/null << 'NGINX_CONF'
server {
    listen 80;
    server_name _;
    location / {
        proxy_pass http://127.0.0.1:$APP_PORT;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
NGINX_CONF

sudo ln -s /etc/nginx/sites-available/app /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
EOF

log "Nginx configured."

# ----------- Step 8: Validate Deployment -----------
log "Validating deployment..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_IP" "docker ps"
if curl -s --max-time 5 http://$SSH_IP/ > /dev/null; then
  log "App is accessible!"
else
  log "Warning: App may not be accessible."
fi

log "Deployment complete. See $LOG_FILE for details."

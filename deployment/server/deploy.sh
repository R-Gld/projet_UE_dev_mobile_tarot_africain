#!/bin/bash

# Tarot Africain - Deployment Script
# This script is executed on the server when a deployment webhook is received

set -e

PROJECT_DIR="/mnt/30 - Dev/20 - Projects/projet_UE_dev_mobile_tarot_africain"
LOG_FILE="/var/log/tarot-africain-deploy.log"

log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "========== Starting deployment =========="

cd "$PROJECT_DIR" || exit 1

log "Pulling latest changes from git..."
git pull origin main

log "Building Flutter web application..."
/opt/flutter/bin/flutter build web --release

log "Setting proper permissions..."
sudo chown -R Rgld_:Rgld_ build/web
sudo chmod -R 755 build/web

log "Restarting Apache2..."
sudo systemctl restart apache2

log "Deployment completed successfully!"
log "=========================================="

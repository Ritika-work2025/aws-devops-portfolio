#!/bin/bash
# Runs once when the EC2 server is first created (Terraform user_data).
# Installs Docker, Nginx and Certbot on Ubuntu 24.04.
set -euxo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y ca-certificates curl git nginx certbot python3-certbot-nginx

# Docker from the official repository
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  > /etc/apt/sources.list.d/docker.list
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Let the ubuntu user run docker without sudo
usermod -aG docker ubuntu
systemctl enable --now docker nginx

# Folder the deploy pipeline copies the app into
mkdir -p /opt/app
chown ubuntu:ubuntu /opt/app

# 1 GB swap so small instances don't run out of memory during docker builds
if [ ! -f /swapfile ]; then
  fallocate -l 1G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

#!/usr/bin/env bash
set -Eeuo pipefail

APP_NAME="${APP_NAME:-nebulas}"
APP_USER="${APP_USER:-ubuntu}"
DEPLOY_PATH="${DEPLOY_PATH:-/var/www/nebulas}"

sudo apt update
sudo apt install -y git curl nginx

if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  sudo apt install -y nodejs
fi

sudo mkdir -p "${DEPLOY_PATH}/releases" "${DEPLOY_PATH}/shared"
sudo chown -R "${APP_USER}:${APP_USER}" "${DEPLOY_PATH}"

cat <<EOF | sudo tee "/etc/systemd/system/${APP_NAME}.service" >/dev/null
[Unit]
Description=Nebulas application service
After=network.target

[Service]
Type=simple
User=${APP_USER}
WorkingDirectory=${DEPLOY_PATH}/current
ExecStart=/usr/bin/env bash -lc 'node server.js'
Restart=always
RestartSec=5
Environment=NODE_ENV=production
Environment=PORT=3000
EnvironmentFile=${DEPLOY_PATH}/shared/.env.production

[Install]
WantedBy=multi-user.target
EOF

cat <<EOF | sudo tee "/etc/nginx/sites-available/${APP_NAME}" >/dev/null
server {
  listen 80;
  server_name _;
  location / {
    proxy_pass http://127.0.0.1:3000;
    proxy_http_version 1.1;
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;
  }
}
EOF

sudo ln -sfn "/etc/nginx/sites-available/${APP_NAME}" "/etc/nginx/sites-enabled/${APP_NAME}"
sudo systemctl daemon-reload
sudo systemctl enable "${APP_NAME}"
sudo nginx -t
sudo systemctl restart nginx

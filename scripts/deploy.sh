#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${APP_DIR:-/home/ubuntu/school}"
WEB_ROOT="${WEB_ROOT:-/var/www/school}"
VITE_API_URL="${VITE_API_URL:-http://13.49.221.43/api}"

export PATH="/snap/bin:/usr/local/bin:$PATH"

cd "$APP_DIR"
git fetch origin
git reset --hard origin/main

cd "$APP_DIR/Backend"
# shellcheck disable=SC1091
source venv/bin/activate
pip install -r requirements.txt
sudo systemctl restart school-backend
sudo systemctl is-active --quiet school-backend

cd "$APP_DIR/frontend"
npm ci
VITE_API_URL="$VITE_API_URL" npm run build
sudo mkdir -p "$WEB_ROOT"
sudo rsync -a --delete dist/ "$WEB_ROOT/"
sudo systemctl reload nginx

curl -fsS http://127.0.0.1:8000/api/health
echo "Deploy complete."

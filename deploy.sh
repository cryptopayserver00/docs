#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/app/cryptopayserver-docs"
APP_DIR_DOCS="/app/cryptopayserver-docs/docs"
SERVICE_NAME="cryptopayserverdocs"

echo "==> Deploy started at $(date)"
cd "$APP_DIR"

echo "==> git pull"
git pull --ff-only

echo "==> remove export zip file"
rm -f export.zip

echo "==> mintlify export"
mintlify export --output export.zip

echo "==> replace docs"
rm -rf "$APP_DIR_DOCS"
mkdir -p "$APP_DIR_DOCS"
unzip -o export.zip -d "$APP_DIR_DOCS"

echo "==> restart service: $SERVICE_NAME"
systemctl restart "$SERVICE_NAME"

echo "==> service status"
systemctl --no-pager --full status "$SERVICE_NAME" || true

echo "==> Deploy finished at $(date)"

#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MISP_DIR="$REPO_ROOT/misp-docker"

if [[ ! -f "$MISP_DIR/template.env" || ! -f "$MISP_DIR/docker-compose.yml" ]]; then
  echo "MISP Docker files were not found at: $MISP_DIR"
  echo "Open the Codespace created from this repository and wait for its setup to finish."
  exit 1
fi

cd "$MISP_DIR"

if [[ -f .env ]]; then
  echo "A .env file already exists. Nothing was changed."
  echo "For safety, this script will not overwrite existing credentials."
  exit 1
fi

command -v openssl >/dev/null || { echo "OpenSSL is required but was not found."; exit 1; }

umask 077
cp template.env .env

set_env() {
  local key="$1"
  local value="$2"
  if grep -qE "^\${key}=" .env; then
    sed -i "s|^\${key}=.*|\${key}=\${value}|" .env
  else
    printf '%s=%s\n' "$key" "$value" >> .env
  fi
}

ADMIN_EMAIL="admin@admin.test"
ADMIN_PASSWORD="$(openssl rand -hex 24)"
MYSQL_PASSWORD="$(openssl rand -hex 24)"
MYSQL_ROOT_PASSWORD="$(openssl rand -hex 24)"
REDIS_PASSWORD="$(openssl rand -hex 24)"

set_env ADMIN_EMAIL "$ADMIN_EMAIL"
set_env ADMIN_PASSWORD "$ADMIN_PASSWORD"
set_env BASE_URL "http://localhost"
set_env MYSQL_USER "misp"
set_env MYSQL_PASSWORD "$MYSQL_PASSWORD"
set_env MYSQL_ROOT_PASSWORD "$MYSQL_ROOT_PASSWORD"
set_env MYSQL_DATABASE "misp"
set_env REDIS_PASSWORD "$REDIS_PASSWORD"
set_env DISABLE_PRINTING_PLAINTEXT_CREDENTIALS "true"

CREDENTIALS_FILE="$HOME/misp-admin-credentials.txt"
{
  printf 'MISP local URL: http://localhost\n'
  printf 'Admin email: %s\n' "$ADMIN_EMAIL"
  printf 'Admin password: %s\n' "$ADMIN_PASSWORD"
} > "$CREDENTIALS_FILE"
chmod 600 "$CREDENTIALS_FILE"

docker compose config --quiet

echo "MISP environment prepared successfully."
echo "Compose configuration validation: passed."
echo "Admin credentials saved privately to: $CREDENTIALS_FILE"
echo "No containers have been started yet."

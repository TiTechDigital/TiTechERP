#!/usr/bin/env bash
#
# TiTechERP — bare-metal development setup for ERPNext v15
# Target: Ubuntu 22.04 / 24.04 (or WSL2 on Windows). Needs sudo.
# Review the script before running: set the variables below first.
#
set -euo pipefail

# ------------------------------------------------------------------
# CONFIG — change these before running
# ------------------------------------------------------------------
BENCH_DIR="tittech-bench"        # where the bench is created
SITE_NAME="tittech.local"        # local dev site name
BRANCH="version-15"              # ERPNext / Frappe branch
ADMIN_PASS="ChangeMe_1234"       # site administrator password
DB_ROOT_PASS="ChangeMe_1234"     # MariaDB root password (set below)
# ------------------------------------------------------------------

log() { echo -e "\n==> $*\n"; }

# 1. System packages -------------------------------------------------
log "Installing system packages"
sudo apt-get update
sudo apt-get install -y \
  build-essential git curl wget \
  python3 python3-dev python3-pip python3-setuptools python3-wheel \
  libffi-dev libssl-dev \
  mariadb-server mariadb-client \
  redis-server \
  xvfb libfontconfig \
  wkhtmltopdf \
  fonts-cantarell

# 2. Node.js 18 via nvm ---------------------------------------------
if ! command -v node >/dev/null 2>&1; then
  log "Installing Node.js 18 (nvm)"
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
  export NVM_DIR="$HOME/.nvm"
  # shellcheck disable=SC1091
  . "$NVM_DIR/nvm.sh"
  nvm install 18
else
  log "Node.js already present: $(node -v)"
fi
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1091
. "$NVM_DIR/nvm.sh" 2>/dev/null || true
npm install -g yarn

# 3. MariaDB configuration for Frappe --------------------------------
log "Configuring MariaDB (utf8mb4)"
sudo tee /etc/mysql/mariadb.conf.d/99-frappe.cnf >/dev/null <<EOF
[mysqld]
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

[mysql]
default-character-set = utf8mb4
EOF
sudo systemctl restart mariadb

# Set MariaDB root password (idempotent-ish)
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASS}'; FLUSH PRIVILEGES;" || true

# 4. bench CLI -------------------------------------------------------
log "Installing frappe-bench"
pip3 install --user frappe-bench || pip3 install --break-system-packages --user frappe-bench
export PATH="$HOME/.local/bin:$PATH"

# 5. Create the bench + apps ----------------------------------------
log "Creating bench '${BENCH_DIR}' (frappe ${BRANCH})"
bench init "$BENCH_DIR" --frappe-branch "$BRANCH"
cd "$BENCH_DIR"

log "Getting ERPNext ${BRANCH}"
bench get-app erpnext --branch "$BRANCH"

log "Creating site ${SITE_NAME}"
bench new-site "$SITE_NAME" \
  --mariadb-root-password "$DB_ROOT_PASS" \
  --admin-password "$ADMIN_PASS" \
  --install-app erpnext

log "Enabling developer mode"
bench --site "$SITE_NAME" set-config developer_mode 1
bench use "$SITE_NAME"

# 6. Done ------------------------------------------------------------
log "Setup complete!"
echo ""
echo "  cd ${BENCH_DIR}"
echo "  bench start"
echo ""
echo "  Site:       http://${SITE_NAME}:8000  (add '127.0.0.1 ${SITE_NAME}' to /etc/hosts)"
echo "  Login user: Administrator"
echo "  Password:   ${ADMIN_PASS}"
echo ""
echo "  NOTE: install.sh contains passwords — keep this repo private."

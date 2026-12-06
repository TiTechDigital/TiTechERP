# TiTechERP Setup Guide

## 1. Requirements

- Ubuntu 22.04 or 24.04 (native, VM, or WSL2 on Windows). macOS also works with minor differences.
- Minimum **4 GB RAM** (8 GB comfortable), ~10 GB disk.
- An account with `sudo`.

## 2. Development install (bare metal, no Docker)

Run `install.sh` from the repo root (read it first, edit the CONFIG section), or follow the steps manually:

```bash
# system packages
sudo apt update
sudo apt install -y build-essential git python3 python3-dev python3-pip \
  mariadb-server redis-server xvfb libfontconfig wkhtmltopdf

# node 18 + yarn (via nvm)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
source ~/.nvm/nvm.sh && nvm install 18 && npm install -g yarn

# bench CLI
pip3 install frappe-bench

# stack
bench init tittech-bench --frappe-branch version-15
cd tittech-bench
bench get-app erpnext --branch version-15
bench new-site tittech.local --install-app erpnext
bench --site tittech.local set-config developer_mode 1
bench start
```

Open `http://localhost:8000`, log in as `Administrator`, complete the setup wizard.

## 3. Troubleshooting

| Symptom | Fix |
| --- | --- |
| `new-site` fails on DB creation | MariaDB needs utf8mb4 config: run `bench setup mariadb` then `sudo systemctl restart mariadb`. The `install.sh` writes it to `/etc/mysql/mariadb.conf.d/99-frappe.cnf`. |
| MariaDB root access denied | Run `sudo mysql_secure_installation`, then recreate the site. |
| `yarn` not found | `npm install -g yarn`; make sure nvm is loaded in your shell (`source ~/.nvm/nvm.sh`). |
| `bench: command not found` | `export PATH="$HOME/.local/bin:$PATH"`. |
| Port 8000 already in use | `bench start` uses 8000 (web), 9000 (socketio), 8001... free them or edit `Procfile`. |
| PDF print fails / blank PDFs | Ubuntu's `wkhtmltopdf` needs `xvfb-run`: ensure `xvfb` is installed (install.sh does this). |
| Slow first boot | Frappe compiles JS/CSS on first start; a few minutes is normal. |
| WSL2: site unreachable from Windows browser | Use `http://localhost:8000`, and make sure the WSL port is not blocked by a VPN/firewall. |

## 4. Production hosting (later)

Two supported paths from this repo:

1. **Docker** — `docker/docker-compose.yml` brings up the full stack (MariaDB, Redis, backend, nginx frontend, websocket, scheduler). Put a reverse proxy (Caddy/Nginx + TLS) in front on a VPS.
2. **Bare-metal bench** — `bench setup production` installs Nginx + Supervisor configs; works well on a dedicated Ubuntu server.

Hardware baseline for a small team (10–20 users): 2 vCPU / 4 GB RAM VPS (~€10–20/month) is enough to start.

## 5. Updating ERPNext

```bash
cd tittech-bench
bench update            # updates frappe + all apps (back up first: bench backup)
```

Because we never modify ERPNext core (see `customization-plan.md`), updates are usually painless.

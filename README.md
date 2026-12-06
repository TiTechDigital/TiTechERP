# TiTechERP

Personalized ERP built on top of **ERPNext v15** (Frappe framework).

## What this is

- **Base stack:** Frappe framework + ERPNext + MariaDB + Redis (installed separately, see below)
- **This repo:** your personalization layer — a custom Frappe app (`tittech_erp`) plus deployment configs and documentation
- We do **not** modify ERPNext core code directly; all customization lives here so upstream updates stay easy

## Repository structure

```
TiTechERP/
├── install.sh                  # Bare-metal dev setup (Ubuntu 22.04/24.04)
├── docker/
│   └── docker-compose.yml      # Optional containerized stack (dev/prod)
├── docs/
│   ├── setup-guide.md          # Full setup + troubleshooting guide
│   └── customization-plan.md   # How personalization is structured
└── README.md
```

## Quick start (development, no Docker)

```bash
cp .env.example .env   # if present, adjust site name / passwords
cat install.sh         # always read a script before running it!
chmod +x install.sh
./install.sh
```

Then:

```bash
cd tittech-bench
bench start
# open http://localhost:8000
```

## Quick start (Docker)

```bash
cd docker
docker compose up -d
# open http://localhost:8080
```

## Architecture decision (why Frappe stays)

ERPNext is a "Frappe app" — it runs **on** the Frappe framework the way a plugin runs on an engine.
Frappe provides the ORM, REST API, auth, permissions and Desk UI. ERPNext cannot run without it.
What we control 100% is:

1. **Where it runs** — self-hosted anywhere (VPS, Docker, on-prem). No Frappe Cloud required.
2. **How it looks / behaves** — custom app + custom frontend over the REST API (see `docs/customization-plan.md`).

## License note

ERPNext and Frappe are GPLv3. Running and customizing them is free, including for commercial use.

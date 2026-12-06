# TiTechERP

Personalized ERP built on top of **ERPNext v15** (Frappe framework).

```
TiTechERP/
├── backend/                  # YOUR backend: tittech_erp — custom Frappe app
│   └── tittech_erp/
│       ├── pyproject.toml
│       └── tittech_erp/
│           ├── __init__.py
│           ├── hooks.py      # app hooks: fixtures, custom fields, events
│           ├── api.py        # whitelisted REST endpoints (/api/method/...)
│           └── modules.txt
├── frontend/                 # YOUR frontend: Next.js UI over the ERPNext REST API
│   ├── app/
│   ├── lib/erpnext.ts
│   └── package.json
├── install.sh                # Bare-metal dev setup (Ubuntu 22.04/24.04)
├── docker/
│   └── docker-compose.yml    # Containerized Frappe+ERPNext engine
└── docs/
    ├── setup-guide.md
    └── customization-plan.md
```

## How the pieces fit

- **The engine** (Frappe framework + ERPNext + MariaDB + Redis) is installed separately by `install.sh` or `docker/docker-compose.yml`. ERPNext cannot run without Frappe — it is the engine, like a kernel. We never edit engine code.
- **backend/** is a Frappe app that plugs into the engine: custom DocTypes, fields, business logic, and extra API endpoints. Install with `bench get-app <repo-url>` (point `apps_path` / `bench` at `backend/`).
- **frontend/** is a standalone Next.js app that talks to the engine's REST API (`/api/resource/...`, `/api/method/...`). Run it with `npm run dev`.

## Quick start (development)

1. Engine: `./install.sh` (or `docker compose -f docker/docker-compose.yml up -d`), then `bench start`
2. Backend: `bench get-app <this-repo-url> backend/tittech_erp` then `bench --site tittech.local install-app tittech_erp`
3. Frontend:
   ```bash
   cd frontend
   cp .env.example .env   # point at your site, add API token
   npm install
   npm run dev
   ```

## API auth (frontend ↔ ERPNext)

Create an API user in ERPNext (User → API Access → generate keys), put `ERPNEXT_API_KEY` / `ERPNEXT_API_SECRET` in `frontend/.env`. Requests send `Authorization: token <key>:<secret>`.

## License note

ERPNext and Frappe are GPLv3. Running and customizing them is free, including for commercial use.

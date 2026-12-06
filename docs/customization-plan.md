# TiTechERP Customization Plan

Goal: personalize ERPNext **without forking or editing its core code**, so upstream updates remain easy.

## Option A — Custom Frappe app (recommended, start here)

Everything custom lives in its own app inside the bench, and *this repo* holds its code:

```bash
cd tittech-bench
bench new-app tittech_erp          # your personalization app
bench --site tittech.local install-app tittech_erp
```

What you can build in `tittech_erp`:

- **Custom DocTypes** — your own entities (e.g. service contracts, projects, integrations)
- **Custom fields & validations** on ERPNext documents (Sales Invoice, Customer, Item...) via hooks
- **Server/client scripts** — business logic, auto-numbering, custom workflows
- **Print formats & reports** — branded invoices, custom dashboards
- **Portal pages** — customer/supplier-facing pages using Frappe's templating
- **Overrides** — replace forms or workflows selectively via `override_doctype_class`

The app's Python/JS files are then synced into this repo (e.g. as `apps/tittech_erp/` or a git subtree).

## Option B — Custom frontend over the REST API (later, if you want your own UI)

ERPNext exposes a complete REST API:

```
GET    /api/resource/Sales Invoice
POST   /api/resource/Customer
POST   /api/method/<python_path>
```

- Auth: token-based (`Authorization: token <key>:<secret>`) or session login.
- Build a Next.js/Vue app anywhere (Vercel, your VPS) that talks to the ERPNext backend.
- Keep the standard Desk at `/app` for admin/backoffice; users only see your UI.

Typical evolution: start with Option A, add Option B once the data model is stable.

## What NOT to do

- Do not edit files inside `apps/frappe` or `apps/erpnext` — changes get overwritten on `bench update`.
- Do not fork `frappe/erpnext` for customization — maintain the fork forever, or lose upstream updates.
- Keep passwords/credentials out of git (use `.env` / bench site configs, which are git-ignored).

## Repo ↔ bench workflow

1. Develop the custom app in the local bench.
2. Commit `tittech_erp` code into this repo.
3. On a new machine: clone this repo, run `install.sh`, then `bench get-app <url-of-tittech_erp>`.

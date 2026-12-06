import frappe


@frappe.whitelist()
def ping():
    """Health check: GET /api/method/tittech_erp.api.ping"""
    return "pong"


@frappe.whitelist()
def get_items(limit: int = 20):
    """Example endpoint the frontend can call.

    GET /api/method/tittech_erp.api.get_items?limit=20
    Returns ERPNext Items (respects the caller's permissions).
    """
    return frappe.get_all(
        "Item",
        fields=["name", "item_name", "item_code", "stock_uom"],
        limit=limit,
    )


@frappe.whitelist()
def get_open_invoices(customer: str | None = None):
    """Example domain endpoint: open sales invoices, optionally by customer."""
    filters = {"status": ("in", ["Unpaid", "Partly Paid", "Overdue"])}
    if customer:
        filters["customer"] = customer
    return frappe.get_all(
        "Sales Invoice",
        filters=filters,
        fields=["name", "customer", "grand_total", "outstanding_amount", "due_date"],
        order_by="due_date asc",
    )

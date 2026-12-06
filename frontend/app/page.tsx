import { getItems, ErpNextError } from "@/lib/erpnext";

export const dynamic = "force-dynamic";

export default async function Home() {
  let items: Awaited<ReturnType<typeof getItems>> = [];
  let error: string | null = null;

  try {
    items = await getItems();
  } catch (e) {
    error = e instanceof ErpNextError ? e.message : "Could not reach ERPNext backend";
  }

  return (
    <main style={{ fontFamily: "system-ui", margin: "2rem auto", maxWidth: 800 }}>
      <h1>TiTech ERP</h1>
      <p>Dashboard &mdash; connected to ERPNext v15 backend.</p>

      {error && (
        <p style={{ color: "crimson" }}>
          {error} <small>(check frontend/.env and that ERPNext is running)</small>
        </p>
      )}

      <h2>Items ({items.length})</h2>
      <table style={{ width: "100%", borderCollapse: "collapse" }}>
        <thead>
          <tr>
            {"Code | Name | UOM".split("|").map((h) => (
              <th key={h} style={{ textAlign: "left", borderBottom: "1px solid #ccc", padding: "6px" }}>
                {h.trim()}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {items.map((it) => (
            <tr key={it.name}>
              <td style={{ padding: "6px" }}>{it.item_code}</td>
              <td style={{ padding: "6px" }}>{it.item_name}</td>
              <td style={{ padding: "6px" }}>{it.stock_uom}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <p style={{ marginTop: "2rem", fontSize: "0.9rem", color: "#555" }}>
        Admin backoffice stays at <code>http://localhost:8000/app</code> (Frappe Desk).
      </p>
    </main>
  );
}

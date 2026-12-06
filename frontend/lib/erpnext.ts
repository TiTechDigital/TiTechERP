export class ErpNextError extends Error {}

const BASE = process.env.ERPNEXT_URL ?? "http://localhost:8000";
const KEY = process.env.ERPNEXT_API_KEY ?? "";
const SECRET = process.env.ERPNEXT_API_SECRET ?? "";

if (!KEY || !SECRET) {
  console.warn("[erpnext] ERPNEXT_API_KEY / ERPNEXT_API_SECRET not set; API calls will fail.");
}

async function api<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(`${BASE}${path}`, {
    ...init,
    headers: {
      "Content-Type": "application/json",
      Authorization: `token ${KEY}:${SECRET}`,
      ...(init?.headers ?? {}),
    },
    cache: "no-store",
  });
  if (!res.ok) {
    let detail = `${res.status} ${res.statusText}`;
    try {
      const body = await res.json();
      if (body?.exception) detail = body.exception;
      else if (body?._server_messages) detail = body._server_messages;
    } catch {
      /* keep status text */
    }
    throw new ErpNextError(`ERPNext API error: ${detail}`);
  }
  return (await res.json()) as T;
}

export interface Item {
  name: string;
  item_name: string;
  item_code: string;
  stock_uom: string;
}

export async function getItems(limit = 50): Promise<Item[]> {
  const data = await api<{ data: Item[] }>(
    `/api/resource/Item?fields=["name","item_name","item_code","stock_uom"]&limit_page_length=${limit}`
  );
  return data.data;
}

export async function callMethod<T>(method: string, params?: Record<string, unknown>): Promise<T> {
  const qs = params ? `?${new URLSearchParams(Object.entries(params).map(([k, v]) => [k, String(v)]))}` : "";
  return api<T>(`/api/method/${method}${qs}`);
}

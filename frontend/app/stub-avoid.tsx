import { getItems } from "@/lib/erpnext";

const config = await getItems();

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return children;
}

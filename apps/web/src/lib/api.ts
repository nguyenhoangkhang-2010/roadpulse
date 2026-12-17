export type Label = "pothole" | "crack" | "flood" | "other";

export type Report = {
  id: number;
  lat: number;
  lng: number;
  label: Label;
  confidence: number | null;
  source: "manual" | "detector";
  note: string | null;
  created_at: string;
};

export const API_URL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000";

export async function fetchReports(signal?: AbortSignal): Promise<Report[]> {
  const res = await fetch(`${API_URL}/reports`, { signal, cache: "no-store" });
  if (!res.ok) throw new Error(`API ${res.status}`);
  return res.json();
}

export const LABELS: Record<Label, { name: string; color: string }> = {
  pothole: { name: "Ổ gà", color: "#d9480f" },
  crack: { name: "Nứt đường", color: "#e8a317" },
  flood: { name: "Ngập", color: "#1c7ed6" },
  other: { name: "Khác", color: "#6c757d" },
};

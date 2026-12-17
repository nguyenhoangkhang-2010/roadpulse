"use client";

import dynamic from "next/dynamic";
import { useEffect, useState } from "react";
import { fetchReports, LABELS, type Label, type Report } from "@/lib/api";

// Leaflet reads `window` when imported, so it must skip the server render.
const ReportsMap = dynamic(() => import("./ReportsMap"), {
  ssr: false,
  loading: () => <div className="map map-loading">Đang tải bản đồ…</div>,
});

const POLL_MS = 5000;

export default function Dashboard() {
  const [reports, setReports] = useState<Report[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    const load = () =>
      fetchReports(controller.signal)
        .then((data) => {
          setReports(data);
          setError(null);
        })
        .catch((e: unknown) => {
          if (!controller.signal.aborted) setError(String(e));
        });
    load();
    const timer = setInterval(load, POLL_MS);
    return () => {
      controller.abort();
      clearInterval(timer);
    };
  }, []);

  const counts = (Object.keys(LABELS) as Label[]).map((label) => ({
    label,
    count: reports.filter((r) => r.label === label).length,
  }));

  return (
    <div className="layout">
      <aside className="panel">
        <h1>RoadPulse</h1>
        <p className="subtitle">Bản đồ hư hỏng mặt đường do người dân báo cáo</p>

        {error ? (
          <p className="error">Không kết nối được API. Kiểm tra backend đã chạy chưa.</p>
        ) : (
          <p className="total">{reports.length} báo cáo</p>
        )}

        <ul className="legend">
          {counts.map(({ label, count }) => (
            <li key={label}>
              <span className="dot" style={{ background: LABELS[label].color }} />
              <span>{LABELS[label].name}</span>
              <span className="count">{count}</span>
            </li>
          ))}
        </ul>

        <h2>Mới nhất</h2>
        <ul className="recent">
          {reports.slice(0, 8).map((r) => (
            <li key={r.id}>
              <span className="dot" style={{ background: LABELS[r.label].color }} />
              <span>{LABELS[r.label].name}</span>
              <time>{new Date(r.created_at).toLocaleTimeString("vi-VN")}</time>
            </li>
          ))}
          {reports.length === 0 && !error && <li className="empty">Chưa có báo cáo nào.</li>}
        </ul>
      </aside>
      <main className="map-wrap">
        <ReportsMap reports={reports} />
      </main>
    </div>
  );
}

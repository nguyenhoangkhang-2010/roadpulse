"use client";

import "leaflet/dist/leaflet.css";
import { CircleMarker, MapContainer, Popup, TileLayer } from "react-leaflet";
import { LABELS, type Report } from "@/lib/api";

// Default view: Ho Chi Minh City.
const CENTER: [number, number] = [10.7769, 106.7009];

export default function ReportsMap({ reports }: { reports: Report[] }) {
  return (
    <MapContainer center={CENTER} zoom={13} className="map" scrollWheelZoom>
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      />
      {reports.map((r) => (
        <CircleMarker
          key={r.id}
          center={[r.lat, r.lng]}
          radius={8}
          pathOptions={{ color: LABELS[r.label].color, fillOpacity: 0.7 }}
        >
          <Popup>
            <strong>{LABELS[r.label].name}</strong>
            <br />
            {new Date(r.created_at).toLocaleString("vi-VN")}
            {r.confidence !== null && (
              <>
                <br />
                Độ tin cậy: {Math.round(r.confidence * 100)}%
              </>
            )}
            {r.note && (
              <>
                <br />
                {r.note}
              </>
            )}
          </Popup>
        </CircleMarker>
      ))}
    </MapContainer>
  );
}

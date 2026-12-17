# RoadPulse

Crowdsourced road-damage and flood map: phones detect damage on-device, a streaming pipeline cleans the reports, and a web map and voice assistant serve them.

## Four pillars

| Pillar | What it proves | Target metric |
|---|---|---|
| **Computer vision** | On-device YOLO detects potholes, cracks and flooding from a dashboard-mounted phone | mAP@0.5 at N FPS on a real phone |
| **Data engineering** | Kafka stream, H3 de-duplication, late data, lakehouse, live heatmap | report-to-map latency (p95) |
| **AI engineering** | Voice assistant ("Which roads near me are flooded?"), RAG + agent with citations and evals | answer accuracy, hallucination rate, voice latency |
| **Software engineering** | High-throughput ingest API: idempotency, rate limiting, queueing, k6 load tests | max RPS at p99 under target |

Full direction, trade-offs and definition of done (Vietnamese): [docs/RoadPulse_DinhHuong.docx](docs/RoadPulse_DinhHuong.docx).
Brand identity (logo, app icon, colour, type, usage): [docs/brand](docs/brand/roadpulse-brand-board.png).

```
apps/mobile  (Flutter)  ──POST /reports──►  services/api (FastAPI)  ◄──GET /reports──  apps/web (Next.js)
                                                   │
                                          SQLite (dev) / PostGIS (docker)
```

## Repository layout

| Path | What it is | Stack |
|---|---|---|
| `apps/mobile` | Camera + GPS reporting app, map of reports | Flutter (Dart) |
| `apps/web` | Live map and stats dashboard | Next.js (TypeScript), Leaflet |
| `services/api` | Report ingest and query API | FastAPI, SQLAlchemy |
| `ml` | Detector training and export (phase 1b) | Ultralytics YOLO |
| `infra` | Local stack: PostGIS + API | Docker Compose |

## Run locally (Windows / PowerShell)

### 1. API

```powershell
cd services/api
python -m venv .venv
.\.venv\Scripts\pip install -r requirements-dev.txt
.\.venv\Scripts\uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Docs: http://localhost:8000/docs. Tests: `.\.venv\Scripts\python -m pytest -q`.

To use PostGIS instead of SQLite: `docker compose -f infra/docker-compose.yml up --build`.

### 2. Web

```powershell
cd apps/web
pnpm install
pnpm dev
```

Open http://localhost:3000. Set `NEXT_PUBLIC_API_URL` if the API is not on `http://localhost:8000`.

### 3. Mobile

```powershell
cd apps/mobile
flutter pub get
flutter run --dart-define=API_URL=http://<your-computer-LAN-IP>:8000
```

- Android emulator: the default `http://10.0.2.2:8000` already points at your computer.
- Real phone: phone and computer on the same Wi-Fi, use the computer's LAN IP (`ipconfig`), and allow port 8000 through Windows Firewall.
- iOS: build from the MacBook (Xcode required).

## Roadmap

| Phase | Scope | Status |
|---|---|---|
| 1 | Manual report from phone (camera + GPS) → API → web map; iOS-style mobile UI | ✅ done |
| 1b | On-device YOLO detector fills label + confidence automatically; measure mAP/FPS (CV) | next |
| 2 | Kafka/Redpanda stream, de-duplicate reports (PostGIS + H3), lakehouse, live heatmap (DE) | |
| 2b | Idempotency keys, rate limiting, Alembic migrations + indexes, k6 load tests (SWE) | |
| 3 | Voice assistant with RAG + agent, citations and an eval set (AI) | |
| 4 | Cloud deploy, full CI/CD, on-device face/plate blurring, Core ML module in Swift | |

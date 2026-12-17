import os

os.environ["DATABASE_URL"] = "sqlite:///./test_roadpulse.db"

from fastapi.testclient import TestClient  # noqa: E402

from app.db import Base, engine  # noqa: E402
from app.main import app  # noqa: E402

client = TestClient(app)


def setup_function() -> None:
    Base.metadata.drop_all(bind=engine)
    Base.metadata.create_all(bind=engine)


def test_health() -> None:
    assert client.get("/health").json() == {"status": "ok"}


def test_create_and_list_report() -> None:
    body = {"lat": 10.7769, "lng": 106.7009, "label": "pothole", "source": "manual"}
    created = client.post("/reports", json=body)
    assert created.status_code == 201
    assert created.json()["id"] == 1

    listed = client.get("/reports").json()
    assert len(listed) == 1
    assert listed[0]["label"] == "pothole"
    # Timestamps must carry a UTC marker so clients don't read them as local time.
    assert listed[0]["created_at"].endswith("Z") or listed[0]["created_at"].endswith("+00:00")


def test_rejects_invalid_coordinates() -> None:
    res = client.post("/reports", json={"lat": 200, "lng": 0, "label": "pothole"})
    assert res.status_code == 422


def test_cors_allows_flutter_web_dev_port() -> None:
    res = client.get("/health", headers={"Origin": "http://localhost:53127"})
    assert res.headers.get("access-control-allow-origin") == "http://localhost:53127"


def test_rejects_unknown_label() -> None:
    res = client.post("/reports", json={"lat": 10, "lng": 106, "label": "dragon"})
    assert res.status_code == 422

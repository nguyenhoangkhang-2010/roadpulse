"""RoadPulse API.

Receives road-damage reports from the mobile app and serves them to the web map.
"""

from fastapi import Depends, FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import select
from sqlalchemy.orm import Session

from .db import Base, engine, get_session
from .models import Report
from .schemas import ReportCreate, ReportOut
from .settings import settings

Base.metadata.create_all(bind=engine)

app = FastAPI(title="RoadPulse API", version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_origin_regex=settings.cors_origin_regex,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/reports", response_model=ReportOut, status_code=201)
def create_report(payload: ReportCreate, session: Session = Depends(get_session)) -> Report:
    report = Report(**payload.model_dump())
    session.add(report)
    session.commit()
    session.refresh(report)
    return report


@app.get("/reports", response_model=list[ReportOut])
def list_reports(
    limit: int = Query(500, ge=1, le=5000),
    session: Session = Depends(get_session),
) -> list[Report]:
    stmt = select(Report).order_by(Report.created_at.desc()).limit(limit)
    return list(session.scalars(stmt))


@app.get("/reports/{report_id}", response_model=ReportOut)
def get_report(report_id: int, session: Session = Depends(get_session)) -> Report:
    report = session.get(Report, report_id)
    if report is None:
        raise HTTPException(status_code=404, detail="Report not found")
    return report

from datetime import datetime, timezone
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator

Label = Literal["pothole", "crack", "flood", "other"]
Source = Literal["manual", "detector"]


class ReportCreate(BaseModel):
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)
    label: Label
    confidence: float | None = Field(default=None, ge=0, le=1)
    source: Source = "manual"
    note: str | None = Field(default=None, max_length=280)


class ReportOut(ReportCreate):
    model_config = ConfigDict(from_attributes=True)

    id: int
    created_at: datetime

    @field_validator("created_at")
    @classmethod
    def _assume_utc(cls, value: datetime) -> datetime:
        # SQLite drops tzinfo; values are always stored in UTC, so mark them as such.
        return value if value.tzinfo else value.replace(tzinfo=timezone.utc)

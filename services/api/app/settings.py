import os
from dataclasses import dataclass, field


def _split(value: str) -> list[str]:
    return [item.strip() for item in value.split(",") if item.strip()]


@dataclass(frozen=True)
class Settings:
    # SQLite works out of the box; docker-compose switches this to Postgres/PostGIS.
    database_url: str = os.getenv("DATABASE_URL", "sqlite:///./roadpulse.db")
    cors_origins: list[str] = field(
        default_factory=lambda: _split(os.getenv("CORS_ORIGINS", "http://localhost:3000"))
    )
    # Flutter Web dev server picks a random port, so allow any localhost port in dev.
    cors_origin_regex: str | None = os.getenv(
        "CORS_ORIGIN_REGEX", r"http://(localhost|127\.0\.0\.1)(:\d+)?"
    )


settings = Settings()

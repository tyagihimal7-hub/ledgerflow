import calendar
from datetime import date, datetime, timezone

from fastapi import HTTPException

from app.schemas import validate_month_str


def current_month_str() -> str:
    """Return current UTC year-month as YYYY-MM."""
    return datetime.now(timezone.utc).strftime("%Y-%m")


def parse_month_bounds(month: str) -> tuple[str, date, date]:
    """Validate YYYY-MM and return (normalized_month, first_day, last_day)."""
    try:
        normalized = validate_month_str(month)
    except ValueError as exc:
        raise HTTPException(
            status_code=422,
            detail=str(exc),
        ) from exc

    year_str, month_str = normalized.split("-")
    year = int(year_str)
    month_num = int(month_str)
    last_day_num = calendar.monthrange(year, month_num)[1]
    return normalized, date(year, month_num, 1), date(year, month_num, last_day_num)

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.auth import get_current_user
from app.database import get_db
from app.models import Transaction, User
from app.schemas import CategoryTotal, SummaryOut
from app.utils import current_month_str, parse_month_bounds

router = APIRouter(prefix="/summary", tags=["Summary"])


@router.get("", response_model=SummaryOut)
def get_monthly_summary(
    month: str | None = Query(default=None, description="Month in YYYY-MM format"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SummaryOut:
    target_month = month if (month and month.strip()) else current_month_str()
    normalized_month, start_date, end_date = parse_month_bounds(target_month)

    type_rows = db.execute(
        select(Transaction.type, func.coalesce(func.sum(Transaction.amount), 0.0))
        .where(
            Transaction.user_id == current_user.id,
            Transaction.occurred_at >= start_date,
            Transaction.occurred_at <= end_date,
        )
        .group_by(Transaction.type)
    ).all()

    totals = {"income": 0.0, "expense": 0.0}
    for tx_type, total in type_rows:
        totals[tx_type] = round(float(total), 2)

    category_rows = db.execute(
        select(
            Transaction.category,
            Transaction.type,
            func.coalesce(func.sum(Transaction.amount), 0.0).label("total"),
            func.count(Transaction.id).label("tx_count"),
        )
        .where(
            Transaction.user_id == current_user.id,
            Transaction.occurred_at >= start_date,
            Transaction.occurred_at <= end_date,
        )
        .group_by(Transaction.category, Transaction.type)
        .order_by(func.sum(Transaction.amount).desc())
    ).all()

    by_category = [
        CategoryTotal(
            category=row.category,
            type=row.type,
            total=round(float(row.total), 2),
            count=int(row.tx_count),
        )
        for row in category_rows
    ]

    total_income = totals["income"]
    total_expense = totals["expense"]
    balance = round(total_income - total_expense, 2)

    return SummaryOut(
        month=normalized_month,
        total_income=total_income,
        total_expense=total_expense,
        balance=balance,
        by_category=by_category,
    )

from fastapi import APIRouter, Depends, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.auth import get_current_user
from app.database import get_db
from app.models import Budget, User
from app.schemas import BudgetOut, BudgetUpsert
from app.utils import current_month_str, parse_month_bounds

router = APIRouter(prefix="/budget", tags=["Budget"])


@router.get("", response_model=BudgetOut)
def get_budget(
    month: str | None = Query(default=None, description="Month in YYYY-MM format"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> BudgetOut:
    target_month = month if (month and month.strip()) else current_month_str()
    normalized_month, _, _ = parse_month_bounds(target_month)

    budget = db.scalar(
        select(Budget).where(
            Budget.user_id == current_user.id,
            Budget.month == normalized_month,
        )
    )
    if budget is None:
        return BudgetOut(
            id=None,
            user_id=current_user.id,
            month=normalized_month,
            limit_amount=None,
        )
    return BudgetOut.model_validate(budget)


@router.put("", response_model=BudgetOut)
def upsert_budget(
    payload: BudgetUpsert,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> BudgetOut:
    budget = db.scalar(
        select(Budget).where(
            Budget.user_id == current_user.id,
            Budget.month == payload.month,
        )
    )
    rounded_limit = round(payload.limit_amount, 2)
    if budget is None:
        budget = Budget(
            user_id=current_user.id,
            month=payload.month,
            limit_amount=rounded_limit,
        )
        db.add(budget)
    else:
        budget.limit_amount = rounded_limit

    db.commit()
    db.refresh(budget)
    return BudgetOut.model_validate(budget)

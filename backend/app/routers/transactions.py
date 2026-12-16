from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.auth import get_current_user
from app.database import get_db
from app.models import Transaction, User
from app.schemas import TransactionCreate, TransactionOut, TransactionUpdate
from app.utils import parse_month_bounds

router = APIRouter(prefix="/transactions", tags=["Transactions"])


def _get_user_transaction_or_404(
    db: Session, transaction_id: int, user_id: int
) -> Transaction:
    tx = db.scalar(
        select(Transaction).where(
            Transaction.id == transaction_id,
            Transaction.user_id == user_id,
        )
    )
    if tx is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Transaction not found",
        )
    return tx


@router.get("", response_model=list[TransactionOut])
def list_transactions(
    month: str | None = Query(default=None, description="Filter by month (YYYY-MM)"),
    category: str | None = Query(default=None, description="Filter by category"),
    type: str | None = Query(default=None, description="Filter by 'expense' or 'income'"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[TransactionOut]:
    stmt = select(Transaction).where(Transaction.user_id == current_user.id)

    if month and month.strip():
        _, start_date, end_date = parse_month_bounds(month)
        stmt = stmt.where(
            Transaction.occurred_at >= start_date,
            Transaction.occurred_at <= end_date,
        )

    if category and category.strip():
        stmt = stmt.where(
            func.lower(Transaction.category) == category.strip().lower()
        )

    if type and type.strip():
        cleaned_type = type.strip().lower()
        if cleaned_type not in ("expense", "income"):
            raise HTTPException(
                status_code=422,
                detail="type must be 'expense' or 'income'",
            )
        stmt = stmt.where(Transaction.type == cleaned_type)

    stmt = stmt.order_by(Transaction.occurred_at.desc(), Transaction.created_at.desc(), Transaction.id.desc())
    rows = db.scalars(stmt).all()
    return [TransactionOut.model_validate(row) for row in rows]


@router.post(
    "",
    response_model=TransactionOut,
    status_code=status.HTTP_201_CREATED,
)
def create_transaction(
    payload: TransactionCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TransactionOut:
    tx = Transaction(
        user_id=current_user.id,
        title=payload.title,
        amount=round(payload.amount, 2),
        type=payload.type,
        category=payload.category,
        occurred_at=payload.occurred_at,
        notes=payload.notes,
    )
    db.add(tx)
    db.commit()
    db.refresh(tx)
    return TransactionOut.model_validate(tx)


@router.patch("/{transaction_id}", response_model=TransactionOut)
def update_transaction(
    transaction_id: int,
    payload: TransactionUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> TransactionOut:
    tx = _get_user_transaction_or_404(db, transaction_id, current_user.id)
    updates = payload.model_dump(exclude_unset=True)

    non_nullable_fields = {"title", "amount", "type", "category", "occurred_at"}
    for field in non_nullable_fields:
        if field in updates and updates[field] is None:
            raise HTTPException(
                status_code=422,
                detail=f"{field} cannot be null",
            )

    if "amount" in updates:
        updates["amount"] = round(updates["amount"], 2)

    for key, value in updates.items():
        setattr(tx, key, value)

    db.commit()
    db.refresh(tx)
    return TransactionOut.model_validate(tx)


@router.delete("/{transaction_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_transaction(
    transaction_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Response:
    tx = _get_user_transaction_or_404(db, transaction_id, current_user.id)
    db.delete(tx)
    db.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)

import re
from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator

MONTH_REGEX = re.compile(r"^\d{4}-(0[1-9]|1[0-2])$")
TransactionType = Literal["expense", "income"]


def validate_month_str(value: str) -> str:
    cleaned = value.strip()
    if not MONTH_REGEX.match(cleaned):
        raise ValueError("month must be in YYYY-MM format (e.g. 2026-12)")
    return cleaned


class UserCreate(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=6, max_length=128)
    full_name: str | None = Field(default=None, max_length=120)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, v: EmailStr) -> str:
        return str(v).strip().lower()

    @field_validator("full_name")
    @classmethod
    def clean_full_name(cls, v: str | None) -> str | None:
        if v is None:
            return None
        cleaned = v.strip()
        return cleaned or None


class UserLogin(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=1, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, v: EmailStr) -> str:
        return str(v).strip().lower()


class UserOut(BaseModel):
    id: int
    email: EmailStr
    full_name: str | None = None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


class TransactionBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=120)
    amount: float = Field(..., gt=0)
    type: TransactionType
    category: str = Field(..., min_length=1, max_length=64)
    occurred_at: date
    notes: str | None = Field(default=None, max_length=500)

    @field_validator("title", "category")
    @classmethod
    def strip_non_empty(cls, v: str) -> str:
        cleaned = v.strip()
        if not cleaned:
            raise ValueError("must not be empty or whitespace")
        return cleaned

    @field_validator("notes")
    @classmethod
    def clean_notes(cls, v: str | None) -> str | None:
        if v is None:
            return None
        cleaned = v.strip()
        return cleaned or None


class TransactionCreate(TransactionBase):
    pass


class TransactionUpdate(BaseModel):
    title: str | None = Field(default=None, min_length=1, max_length=120)
    amount: float | None = Field(default=None, gt=0)
    type: TransactionType | None = None
    category: str | None = Field(default=None, min_length=1, max_length=64)
    occurred_at: date | None = None
    notes: str | None = Field(default=None, max_length=500)

    @field_validator("title", "category")
    @classmethod
    def strip_if_provided(cls, v: str | None) -> str | None:
        if v is None:
            return None
        cleaned = v.strip()
        if not cleaned:
            raise ValueError("must not be empty or whitespace")
        return cleaned

    @field_validator("notes")
    @classmethod
    def clean_notes(cls, v: str | None) -> str | None:
        if v is None:
            return None
        cleaned = v.strip()
        return cleaned or None


class TransactionOut(BaseModel):
    id: int
    user_id: int
    title: str
    amount: float
    type: TransactionType
    category: str
    occurred_at: date
    notes: str | None = None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class CategoryTotal(BaseModel):
    category: str
    type: TransactionType
    total: float
    count: int


class SummaryOut(BaseModel):
    month: str
    total_income: float
    total_expense: float
    balance: float
    by_category: list[CategoryTotal]


class BudgetUpsert(BaseModel):
    month: str
    limit_amount: float = Field(..., gt=0)

    @field_validator("month")
    @classmethod
    def check_month(cls, v: str) -> str:
        return validate_month_str(v)


class BudgetOut(BaseModel):
    id: int | None = None
    user_id: int
    month: str
    limit_amount: float | None = None

    model_config = ConfigDict(from_attributes=True)


class ErrorResponse(BaseModel):
    detail: str
    errors: list[dict] | None = None

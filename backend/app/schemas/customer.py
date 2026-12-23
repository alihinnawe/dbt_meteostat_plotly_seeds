
"""Pydantic response schemas for customer spending endpoints."""

from decimal import Decimal

from pydantic import BaseModel, ConfigDict


class SpendingSummaryResponse(BaseModel):
    club_member_status: str
    customer_count: int
    mean_spending: float
    median_spending: float
    spending_stddev: float
    total_recorded_spending: float
    avg_transaction_lines: Decimal
    min_spending: float
    max_spending: float


class SpendingConcentrationResponse(BaseModel):
    segment: str
    share_pct: Decimal
    top_customer_count: Decimal
    total_customer_spending: Decimal
    top_customers_spending: Decimal
    spending_contribution_pct: Decimal


class CustomerSpendingRecord(BaseModel):
    customer_id: str
    club_member_status: str | None
    age: float | None
    total_recorded_spending: float
    transaction_line_count: int


class CustomerSpendingPage(BaseModel):
    items: list[CustomerSpendingRecord]
    total: int
    limit: int
    offset: int


"""Business logic for H&M customer spending analytics."""

from typing import Any

from sqlalchemy.orm import Session

from backend.app.repositories.customer_repository import (
    get_spending_summary,
    get_spending_concentration,
    get_customer_spending_records,
)


def retrieve_spending_summary(
    db: Session,
) -> list[dict[str, Any]]:
    """Return spending statistics grouped by membership status."""

    return get_spending_summary(db)


def retrieve_spending_concentration(
    db: Session,
) -> list[dict[str, Any]]:
    """Return customer spending concentration statistics."""

    return get_spending_concentration(db)


def retrieve_customer_spending(
    db: Session,
    limit: int = 50,
    offset: int = 0,
    club_member_status: str | None = None,
) -> dict[str, Any]:
    """Return paginated customer spending records."""

    return get_customer_spending_records(
        db=db,
        limit=limit,
        offset=offset,
        club_member_status=club_member_status,
    )


"""Read-only data access for H&M customer spending analytics."""

from typing import Any

from sqlalchemy import text
from sqlalchemy.orm import Session


def get_spending_summary(db: Session) -> list[dict[str, Any]]:
    """Retrieve spending statistics grouped by membership status."""

    query = text("""
        SELECT
            club_member_status,
            customer_count,
            mean_spending,
            median_spending,
            spending_stddev,
            total_recorded_spending,
            avg_transaction_lines,
            min_spending,
            max_spending
        FROM s_alihinnawe.mart_customer_spending_summary
        ORDER BY club_member_status
    """)

    result = db.execute(query)
    return [dict(row) for row in result.mappings().all()]


def get_spending_concentration(db: Session) -> list[dict[str, Any]]:
    """Retrieve customer spending concentration segments."""

    query = text("""
        SELECT
            segment,
            share_pct,
            top_customer_count,
            total_customer_spending,
            top_customers_spending,
            spending_contribution_pct
        FROM s_alihinnawe.mart_customer_spending_concentration
        ORDER BY share_pct ASC
    """)

    result = db.execute(query)
    return [dict(row) for row in result.mappings().all()]


def get_customer_spending_records(
    db: Session,
    limit: int = 50,
    offset: int = 0,
    club_member_status: str | None = None,
) -> dict[str, Any]:
    """
    Retrieve paginated customer spending records.

    Optionally filter by membership status.
    """

    if not 1 <= limit <= 100:
        raise ValueError("limit must be between 1 and 100")

    if offset < 0:
        raise ValueError("offset cannot be negative")

    base_query = """
        FROM s_alihinnawe.prep_customer_spending
    """

    parameters: dict[str, Any] = {
        "limit": limit,
        "offset": offset,
    }

    if club_member_status is not None:
        base_query += " WHERE club_member_status = :club_member_status"
        parameters["club_member_status"] = club_member_status

    count_query = text(
        "SELECT COUNT(*) " + base_query
    )

    records_query = text(
        """
        SELECT
            customer_id,
            club_member_status,
            age,
            total_recorded_spending,
            transaction_line_count
        """
        + base_query
        + """
        ORDER BY total_recorded_spending DESC, customer_id ASC
        LIMIT :limit
        OFFSET :offset
        """
    )

    total = db.execute(
        count_query,
        parameters,
    ).scalar_one()

    records = db.execute(
        records_query,
        parameters,
    ).mappings().all()

    return {
        "items": [dict(row) for row in records],
        "total": total,
        "limit": limit,
        "offset": offset,
    }

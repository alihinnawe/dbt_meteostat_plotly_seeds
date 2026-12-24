
"""FastAPI application for H&M Customer Spending Intelligence."""

from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, Query
from sqlalchemy import text
from sqlalchemy.orm import Session

from backend.app.database.connection import get_db
from backend.app.schemas.customer import (
    SpendingSummaryResponse,
    SpendingConcentrationResponse,
    CustomerSpendingPage,
)
from backend.app.services.customer_service import (
    retrieve_spending_summary,
    retrieve_spending_concentration,
    retrieve_customer_spending,
)
from backend.app.core.config import settings
import logging
from backend.app.core.logging_config import configure_logging
from fastapi import Request
from fastapi.responses import JSONResponse

configure_logging()

logger = logging.getLogger(__name__)

app = FastAPI(
    title=settings.APP_NAME,
    description=(
        "Read-only API providing customer spending summaries, "
        "spending concentration and customer-level spending records."
    ),
    version=settings.APP_VERSION,
    debug=settings.DEBUG,
)

@app.exception_handler(Exception)
async def global_exception_handler(
    request: Request,
    exc: Exception,
):
    """Handle unexpected application errors."""

    logger.exception(
        "Unhandled API error on %s %s",
        request.method,
        request.url.path,
    )

    return JSONResponse(
        status_code=500,
        content={
            "detail": "An unexpected internal server error occurred."
        },
    )


DatabaseSession = Annotated[Session, Depends(get_db)]


@app.get("/", tags=["General"])
def root():
    return {
        "message": "H&M Customer Spending Intelligence API",
        "status": "running",
        "docs": "/docs",
    }


@app.get("/health", tags=["General"])
def health_check(db: DatabaseSession):
    """Check API and database connectivity."""

    try:
        db.execute(text("SELECT 1"))

        logger.debug("Database health check successful")

        return {
            "status": "healthy",
            "database": "connected",
        }

    except Exception:
        logger.exception("Database health check failed")

        raise HTTPException(
            status_code=503,
            detail="Database connection unavailable.",
        )


@app.get(
    "/api/v1/customers/spending-summary",
    response_model=list[SpendingSummaryResponse],
    tags=["Customer Spending"],
)
def spending_summary(db: DatabaseSession):
    """Return spending statistics grouped by membership status."""

    return retrieve_spending_summary(db)


@app.get(
    "/api/v1/customers/spending-concentration",
    response_model=list[SpendingConcentrationResponse],
    tags=["Customer Spending"],
)
def spending_concentration(db: DatabaseSession):
    """Return customer spending concentration statistics."""

    return retrieve_spending_concentration(db)


@app.get(
    "/api/v1/customers/spending",
    response_model=CustomerSpendingPage,
    tags=["Customer Spending"],
)
def customer_spending(
    db: DatabaseSession,
    limit: Annotated[int, Query(ge=1, le=100)] = 50,
    offset: Annotated[int, Query(ge=0)] = 0,
    club_member_status: str | None = None,
):
    """Return paginated customer spending records."""

    return retrieve_customer_spending(
        db=db,
        limit=limit,
        offset=offset,
        club_member_status=club_member_status,
    )

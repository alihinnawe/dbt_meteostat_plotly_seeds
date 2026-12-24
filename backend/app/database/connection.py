
"""SQLAlchemy engine and session management."""

from collections.abc import Generator

from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL, Engine
from sqlalchemy.orm import Session, sessionmaker

from backend.app.core.config import settings


# --------------------------------------------------
# Validate database configuration
# --------------------------------------------------

if not settings.database_configured:
    raise RuntimeError(
        "Database configuration is incomplete. "
        "Check the DB_USER, DB_PASSWORD, DB_HOST and DB_NAME "
        "variables in your root .env file."
    )


# --------------------------------------------------
# Database connection
# --------------------------------------------------

database_url = URL.create(
    drivername="postgresql+psycopg2",
    username=settings.DB_USER,
    password=settings.DB_PASSWORD,
    host=settings.DB_HOST,
    port=settings.DB_PORT,
    database=settings.DB_NAME,
)


engine: Engine = create_engine(
    database_url,
    pool_pre_ping=True,
    pool_size=5,
    max_overflow=5,
    pool_recycle=1800,
)


# --------------------------------------------------
# Session management
# --------------------------------------------------

SessionLocal = sessionmaker(
    bind=engine,
    autoflush=False,
    autocommit=False,
    expire_on_commit=False,
)


def get_db() -> Generator[Session, None, None]:
    """Provide a database session and close it after use."""

    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()


# --------------------------------------------------
# Connection health check
# --------------------------------------------------

def check_database_connection() -> bool:
    """Check whether PostgreSQL is reachable."""

    with engine.connect() as connection:
        result = connection.execute(text("SELECT 1"))

        return result.scalar_one() == 1

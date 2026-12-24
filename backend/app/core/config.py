
"""Central application configuration."""

import os
from pathlib import Path

from dotenv import load_dotenv


# Locate the project root.
PROJECT_ROOT = Path(__file__).resolve().parents[3]

# Load environment variables from the project root.
load_dotenv(PROJECT_ROOT / ".env")


class Settings:
    """Application settings loaded from environment variables."""

    # Application
    APP_NAME: str = os.getenv(
        "APP_NAME",
        "H&M Customer Spending Intelligence API",
    )

    APP_VERSION: str = os.getenv("APP_VERSION", "1.0.0")

    APP_ENV: str = os.getenv("APP_ENV", "development")

    DEBUG: bool = os.getenv(
        "DEBUG",
        "false",
    ).lower() == "true"

    # Database
    DB_USER: str = os.getenv("DB_USER", "")
    DB_PASSWORD: str = os.getenv("DB_PASSWORD", "")
    DB_HOST: str = os.getenv("DB_HOST", "")
    DB_PORT: int = int(os.getenv("DB_PORT", "5432"))
    DB_NAME: str = os.getenv("DB_NAME", "")

    @property
    def database_configured(self) -> bool:
        """Check whether all required database settings exist."""

        return all(
            [
                self.DB_USER,
                self.DB_PASSWORD,
                self.DB_HOST,
                self.DB_NAME,
            ]
        )


settings = Settings()

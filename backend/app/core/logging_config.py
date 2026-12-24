
"""Central logging configuration."""

import logging
import sys

from backend.app.core.config import settings


def configure_logging() -> None:
    """Configure application-wide logging."""

    log_level = (
        logging.DEBUG
        if settings.DEBUG
        else logging.INFO
    )

    logging.basicConfig(
        level=log_level,
        format=(
            "%(asctime)s | "
            "%(levelname)s | "
            "%(name)s | "
            "%(message)s"
        ),
        handlers=[
            logging.StreamHandler(sys.stdout),
        ],
        force=True,
    )

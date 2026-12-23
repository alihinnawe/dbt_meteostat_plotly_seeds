# Database connection

This module reuses the SQLAlchemy + psycopg2 + `URL.create()` approach from the
project notebooks. It creates one pooled engine for the application process and
provides a SQLAlchemy session per FastAPI request through `get_db()`.

Required environment variables (keep the real values in the repository-root
`.env`, which must not be committed):

```dotenv
DB_USER=your_read_only_database_user
DB_PASSWORD=your_password
DB_HOST=your_postgresql_host
DB_PORT=5432
DB_NAME=your_database_name
```

The API should use a dedicated PostgreSQL read-only account. Do not use the
notebook's general-purpose credentials in production if they have write access.

From the repository root, test the connection with:

```bash
python -c "from backend.app.database.connection import check_database_connection; print(check_database_connection())"
```

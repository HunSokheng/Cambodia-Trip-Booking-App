# Cambodia Trip Booking API

Python 3.12 / FastAPI service for the Cambodia Trip Booking mobile app.

## Local development

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

The development default uses SQLite. For PostgreSQL, set `DATABASE_URL` to a
PostgreSQL connection URL. Set a strong `JWT_SECRET` outside source control.
In production, set `ENVIRONMENT=production`; the app requires a 32+ character
secret and runs database migrations before deployment.

## Database

```bash
alembic upgrade head
```

## Test and lint

```bash
ruff check app tests alembic
pytest -q
```

Never commit a real `.env` file, credentials, or production data. Do not
publish fictional catalogue entries. The current booking API creates requests
only; it does not confirm operator inventory or process payments.

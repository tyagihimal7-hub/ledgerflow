# LedgerFlow Backend (FastAPI)

REST API for **LedgerFlow**, a personal expense tracker built with FastAPI, SQLAlchemy, Pydantic, and JWT authentication.

## Features
- SQLite database by default, configurable via `DATABASE_URL` (e.g., PostgreSQL)
- JWT bearer authentication (`POST /auth/register`, `POST /auth/login`, `GET /auth/me`)
- User-scoped transactions (`GET /transactions`, `POST /transactions`, `PATCH /transactions/{id}`, `DELETE /transactions/{id}`)
- Monthly summary (`GET /summary?month=YYYY-MM`)
- Monthly budget (`GET /budget?month=YYYY-MM`, `PUT /budget`)
- CORS middleware & consistent JSON error responses (`{"detail": "..."}`)

## Setup & Run

```bash
cd backend
python -m venv .venv
```

Activate the virtual environment:

- **Windows (PowerShell):**
  ```powershell
  .\.venv\Scripts\Activate.ps1
  ```
- **macOS / Linux:**
  ```bash
  source .venv/bin/activate
  ```

Install dependencies and start the server:

```bash
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Interactive API docs will be available at:
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

## Environment Variables

Copy `.env.example` to `.env` and adjust as needed:

- `DATABASE_URL` (default: `sqlite:///./ledgerflow.db`)
- `SECRET_KEY` (required to change in production)
- `ACCESS_TOKEN_EXPIRE_MINUTES` (default: `10080`, i.e., 7 days)
- `CORS_ORIGINS` (default: `*`, or comma-separated origins)

## Running Tests

```bash
pytest -v
```

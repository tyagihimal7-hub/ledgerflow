# LedgerFlow

Personal expense tracker mobile app built with **Flutter (Dart)** and **Python FastAPI**.

## Project Structure

- [`backend/`](./backend) — FastAPI REST API with SQLAlchemy (SQLite by default), Pydantic schemas, JWT authentication, and pytest suite.
- [`frontend/`](./frontend) — Flutter mobile app with secure JWT storage, Provider state management, Dashboard, Transactions, Add/Edit Transaction form, and Budget/Settings.

## Quick Start

### 1. Start the Backend API

```bash
cd backend
python -m venv .venv
# Windows PowerShell: .\.venv\Scripts\Activate.ps1
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Run backend tests:
```bash
cd backend
pytest -v
```

### 2. Run the Flutter Frontend

```bash
cd frontend
flutter create . --platforms=android,ios
flutter pub get
flutter run
```

See [`backend/README.md`](./backend/README.md) and [`frontend/README.md`](./frontend/README.md) for full details.

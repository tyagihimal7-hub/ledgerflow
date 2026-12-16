# LedgerFlow Frontend (Flutter)

Mobile client for **LedgerFlow**, built with Flutter, Material 3, Provider, HTTP, and `flutter_secure_storage`.

## Folder Structure

- `lib/config/` — API base URL configuration & category metadata
- `lib/models/` — Dart models (`UserModel`, `TransactionModel`, `SummaryModel`, `BudgetModel`)
- `lib/services/` — HTTP client, secure token storage, auth & ledger API services
- `lib/providers/` — `AuthProvider` and `LedgerProvider` state management
- `lib/screens/` — Auth, Home shell, Dashboard, Transactions, Transaction Form, Budget & Settings
- `lib/widgets/` — Month selector, budget progress card, transaction tile, loading/empty/error state views

## Run Commands

```bash
cd frontend
flutter create . --platforms=android,ios   # Generate native platform folders if needed
flutter pub get
flutter run
```

To point to a custom backend URL (for example, a physical device on your LAN or a deployed server):

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:8000
```

> By default, Android emulators use `http://10.0.2.2:8000` and other targets use `http://127.0.0.1:8000`.

## Run Tests

```bash
flutter analyze
flutter test
```

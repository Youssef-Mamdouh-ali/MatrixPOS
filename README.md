# Cleaning POS (MatrixPOS)

A Windows desktop Point of Sale application built with **Flutter** for a cleaning-products store: sales, purchases, sales returns, inventory, expenses and profit statistics, with an Arabic right-to-left interface.

The app works fully offline. All data is stored locally in SQLite.

## Screenshots

### Login
![Login screen](screenshots/pos-login.webp)

### Sales
![Sales screen](screenshots/pos-sales.webp)

### Statistics
![Statistics screen](screenshots/pos-stats.webp)

### Invoices
![Invoices screen](screenshots/pos-invoices.webp)

### Settings
![Settings screen](screenshots/pos-settings.webp)

## Features

### Invoices
* One shared layout for **sales**, **purchase** and **sales return** invoices.
* A single field for barcode scanning and searching by product name.
* Editable quantities (and cost price on purchases), applied while typing.
* `F9` saves the current invoice.
* Stock is updated automatically. Sales are checked against the available quantity.
* Discount, paid amount and remaining balance on purchase invoices.
* Return reason and optional original invoice number on sales returns.
* PDF receipts and printing, including reprinting the last sales invoice.

### Products and categories
* Add, edit, search and delete products, and restore deleted ones.
* Low stock filter with a counter.
* Category management.

### Management
* **Expenses** tracked by month.
* **Invoice history** with date filters, search and invoice details.
* **Statistics** for today, yesterday, the last 7 days, the current month or a custom range:
  net profit, net sales, collected amount, purchases, a profit breakdown, best-selling products and a daily sales chart.

### Access control
* A PIN is required to open the application.
* The **admin PIN** also opens the statistics and invoice history, and is required to delete an expense.
* An optional **cashier PIN** opens the application only.
* The app can be locked at any time without closing it.

This is a basic local lock for shop staff, not a replacement for securing the Windows account.

### Data safety
* Automatic daily backup, keeping the last 14 copies.
* Database changes are applied through migrations, so updates keep existing data.

### Interface
* Responsive layout with a sidebar that collapses on narrow windows.
* Correct typing of Arabic names that contain numbers or English letters.

## Tech Stack

* **Flutter** and **Dart** (Windows desktop)
* **flutter_bloc** (Cubit) for state management
* **SQLite** through `sqflite_common_ffi`
* **pdf** and **printing** for receipts
* **Repository pattern** with a DAO layer

## Architecture

The code is organised by feature, with a shared data layer.

```text
Screen
  ↓
Cubit
  ↓
Repository      returns Result<T>
  ↓
DAO
  ↓
SQLite
```

Simple screens such as settings and security talk to a service or repository directly.

```text
lib/
├── main.dart            Startup and global error handling
├── layout_screen.dart   Sidebar and navigation
├── app/                 Root widget, dependencies and providers
├── core/
│   ├── constants/
│   ├── errors/          Result, Failure, logging
│   ├── theme/
│   ├── utils/
│   └── widgets/         Shared widgets
├── data/
│   ├── database/        Connection, migrations, backups
│   ├── daos/
│   ├── models/
│   └── repositories/
├── features/
│   ├── transactions/    Shared invoice layout and widgets
│   ├── pos/
│   ├── purchases/
│   ├── sales_returns/
│   ├── products/
│   ├── categories/
│   ├── expenses/
│   ├── invoices/
│   ├── statistics/
│   ├── admin/
│   ├── security/
│   ├── settings/
│   └── layout/
└── services/
    └── printing/
```

### Dependency injection

Repositories are created once in `AppDependencies` and provided with `RepositoryProvider`. App-wide cubits are registered in `AppProviders`. Cubits that belong to a single screen (statistics, expenses, product search) are created by that screen.

### Error handling

Repositories return `Result<T>` (`Ok` or `Err`), where `Err` holds a `Failure` with a user-facing message.

## Data Location

```text
C:\MatrixPOS\Data\MatrixPOS.db       Database
C:\MatrixPOS\Data\Backups\Daily\     Daily backups
```

Do not delete this folder when installing an update.

## Getting Started

### Prerequisites

* Flutter SDK with Windows desktop support enabled
* Visual Studio with the "Desktop development with C++" workload

### Run

```bash
git clone https://github.com/Youssef-Mamdouh-ali/cleaning_pos.git
cd cleaning_pos
flutter pub get
flutter run -d windows
```

On first launch you are asked to create the admin PIN.

### Build

```bash
flutter build windows --release
```

## Testing

```bash
flutter test
```

Tests cover validators, DAOs, database migrations, the statistics model and mixed-direction text input.

## Future Improvements

* Customers and suppliers, including credit balances.
* Sales returns linked to the original invoice items and prices.
* Restoring a backup from inside the app.
* Cloud synchronization.

## Author

**Youssef Mamdouh Ali** — Flutter Developer

GitHub: https://github.com/Youssef-Mamdouh-ali
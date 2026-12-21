# ExpenseEase — Personal Expense Tracker


ExpenseEase is a modern, secure, and user-friendly Personal Expense Tracker mobile application built with **Flutter**, **Dart**, **SQLite with SQLCipher encryption**, **Flutter Secure Storage**, **Provider** state management, and **Secure User Authentication / Login**.

---

## 🌟 Key Features

### 1. User Authentication & Security Login
- **User Registration & Login**: Protects expense data with encrypted credentials stored in device hardware key store (`FlutterSecureStorage`).
- **Personalized Experience**: Displays user greetings (`Hello <Name>, 👋`) and includes a Sign Out option from the profile avatar menu.

### 2. Complete CRUD Operations
- **Add Expense / Income**: Add transactions with title, amount (NPR / Rs.), category, date, type (Income or Expense), and optional description.
- **View Expenses**: View all saved expenses with a summary card showing **Total Balance**, **Total Income**, and **Total Expenses**.
- **Search & Filter**: Search transactions by keyword and filter by category (Food, Shopping, Transport, Salary, etc.) or type (Expense vs. Income).
- **Update Expense**: Tap any transaction to edit its details. Changes are updated immediately in the database and UI.
- **Delete Expense**: Delete transactions easily with a **confirmation dialog** to prevent accidental deletion, or swipe-to-delete.

### 3. Encrypted Local Database
- Built with **`sqflite_sqlcipher`** for full 256-bit AES database encryption.
- Encryption key is generated securely and stored using **`flutter_secure_storage`** (Android Keystore / iOS Keychain).
- Keys are never hardcoded in source code.

### 4. Reactive State Management
- Utilizes the **`provider`** (`ChangeNotifier`) package for clean separation of concerns and automatic UI updates upon any database change.

### 5. Modern Material 3 UI/UX
- Designed with Material 3 guidelines.
- Primary Color: `#4776E6`
- Background Color: `#F7F8FA`
- Spending Analytics & Category breakdown reports with visual progress bars.

---

## 📁 Project Structure

```text
lib/
├── database/
│   └── database_helper.dart      # Encrypted SQLite database operations & SQLCipher key management
├── models/
│   └── transaction.dart          # Transaction data model (fromMap, toMap, copyWith)
├── providers/
│   ├── auth_provider.dart        # Authentication & secure session state management
│   └── expense_provider.dart     # Provider state management for transactions & calculations
├── screens/
│   ├── login_screen.dart         # User Sign In & Sign Up screen with validation
│   ├── main_screen.dart          # Root scaffold with Bottom Navigation Bar
│   ├── home_screen.dart          # Dashboard with summary card & recent transactions
│   ├── expense_list_screen.dart  # Full list view with search, filter, edit & delete
│   └── reports_screen.dart       # Spending analytics & category breakdown
├── widgets/
│   ├── summary_card.dart         # Gradient balance card (Balance, Income, Expenses)
│   ├── transaction_tile.dart     # Reusable transaction card item
│   ├── add_edit_transaction_sheet.dart # Modal bottom sheet for creating & updating expenses
│   └── delete_confirm_dialog.dart  # Reusable confirmation dialog for deletion
└── main.dart                     # App entry point initializing Provider, Auth & Material 3 theme
```

---

## 🔒 Database Encryption & Security Mechanism

1. **User Auth Security**:
   - User credentials (Email, Password hash, Name) are stored securely using `FlutterSecureStorage`.
2. **Key Generation & Storage**:
   - Upon initial app launch, `DatabaseHelper` uses `Random.secure()` to generate a 256-bit cryptographic key.
   - The key is saved securely in the device's hardware-backed key store using `FlutterSecureStorage`.
3. **Database Encryption**:
   - `sqflite_sqlcipher` opens the SQLite database using the securely stored key as the password.
   - All SQLite database files on disk are completely encrypted and unreadable without the secure key.

---

## 🛠️ Technology Stack

| Component | Technology / Package |
| :--- | :--- |
| **Framework** | Flutter (Dart SDK ^3.11.3) |
| **State Management** | `provider` (^6.1.6) |
| **Encrypted Database** | `sqflite_sqlcipher` (^3.4.1) |
| **Key Storage & Auth** | `flutter_secure_storage` (^11.2.0) |
| **Path Utilities** | `path` (^1.9.1) |
| **Design System** | Material 3 |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed (v3.0 or higher)
- Android Studio / Xcode configured with an active emulator or physical device.

### Setup Instructions

1. **Clone the Repository**:
   ```bash
   git clone <repository-url>
   cd expense_ease
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify Code Analysis**:
   ```bash
   flutter analyze
   ```

4. **Run the Application**:
   - On Web (Chrome):
     ```bash
     flutter run -d chrome
     ```
   - On Android Emulator:
     ```bash
     flutter run -d emulator-5554
     ```
   - On macOS Desktop:
     ```bash
     flutter run -d macos
     ```

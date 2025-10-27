# Personal Finance Manager

A comprehensive Flutter application for managing personal finances, tracking income and expenses, setting savings goals, and monitoring budgets with intelligent alerts.

## Team UG26

- **Waleed Moid Ahmed** - Data Layer & Backend Services
- **Ashir Imran** - UI/UX & Frontend Development

---

## Project Summary

The Personal Finance Manager is a mobile application built with Flutter that helps users track their financial transactions, categorize expenses, set savings goals, and receive budget alerts. The app features local SQLite storage for privacy, comprehensive reporting with charts, and CSV export functionality.

### Why This Topic?

We chose the Personal Finance Manager because:
- **High practical value**: Everyone needs to manage their finances effectively
- **Technical complexity**: Requires database management, state management, charting, and file operations
- **User privacy**: Local storage ensures sensitive financial data stays on the device
- **Extensibility**: Can be enhanced with additional features like bank integration or cloud sync
- **Learning opportunity**: Covers multiple Flutter concepts including SQLite, charts, file I/O, and complex UI

---

## Screens & Features

### 1. Home Dashboard Screen
- **Current balance display** with gradient card design
- **Month selector** for viewing different time periods
- **Budget alert banner** when spending exceeds thresholds
- **Quick action buttons** for adding income/expense
- **Mini chart preview** of monthly income vs expenses
- **Recent transactions list** with category icons

### 2. Transactions List Screen
- **Comprehensive transaction listing** with filters
- **Search functionality** by amount, category, or note
- **Date range filtering** for specific periods
- **Category and type filtering** (income/expense)
- **Floating action button** for quick transaction entry
- **Swipe actions** for edit/delete operations

### 3. Add/Edit Transaction Screen
- **Amount input** with currency formatting
- **Transaction type toggle** (Income/Expense)
- **Category selection** with visual icons
- **Date picker** for backdating transactions
- **Optional notes field** for additional details
- **Form validation** with helpful error messages

### 4. Categories Screen
- **Visual category management** with color coding
- **Separate income/expense category views**
- **Add/edit/delete categories** with icon selection
- **Usage statistics** showing transaction counts per category
- **Default categories** pre-loaded for immediate use

### 5. Reports Screen
- **Monthly income vs expense bar charts**
- **Category breakdown pie charts**
- **Balance trend line charts** over time
- **Top spending categories** analysis
- **Date range selectors** for custom periods
- **Export chart data** to images

### 6. Savings Goals Screen
- **Goal creation** with target amounts and due dates
- **Progress tracking** with visual progress bars
- **Contribution logging** toward goals
- **Status indicators** (Active, Urgent, Overdue, Completed)
- **Daily savings calculator** to meet goals
- **Goal achievement celebrations**

### 7. Settings Screen
- **Currency selection** with international options
- **Start-of-month day** customization
- **Budget alert thresholds** configuration
- **Theme selection** (Light, Dark, System)
- **CSV export options** with file management
- **App information** and version details

---

## UX Use Cases

### Primary Use Cases

1. **Daily Expense Tracking**
   - User opens app → Dashboard shows current balance
   - Tap "Add Expense" → Select category → Enter amount → Save
   - Transaction appears in recent list with category icon

2. **Monthly Budget Review**
   - Navigate to Reports → View monthly chart
   - Check budget alert banner on dashboard
   - Adjust spending if approaching limits

3. **Savings Goal Management**
   - Create new goal with target and deadline
   - Regular contributions through goal screen
   - Monitor progress with visual indicators

4. **Financial Data Export**
   - Settings → Export Data → Select date range
   - Generate CSV file for external analysis
   - Share file through device sharing options

5. **Category Management**
   - Categories screen → Add custom category
   - Choose color and icon for easy identification
   - Organize income vs expense categories

### Edge Cases
- **Offline functionality**: All data stored locally
- **Data validation**: Prevent negative amounts and invalid dates
- **Error handling**: Graceful recovery from database errors
- **Large datasets**: Pagination for performance with many transactions

---

## Iterative Design & Testing

### Test Case 1: Navigation Flow
**Test**: Navigate through all bottom navigation tabs
**Expected**: Smooth transitions, persistent state between tabs
**Refinement**: Added IndexedStack to maintain screen state, improved tab indicators

### Test Case 2: Transaction Entry Validation
**Test**: Enter invalid transaction data (empty amount, future date, etc.)
**Expected**: Clear validation messages, prevent saving invalid data
**Refinement**: Enhanced form validation with real-time feedback and better error messages

### Test Case 3: Budget Alert Accuracy
**Test**: Set budget threshold and exceed it with transactions
**Expected**: Alert banner appears with correct severity level
**Refinement**: Improved calculation logic and added multiple alert levels (Info, Warning, Critical, Exceeded)

### Test Case 4: Chart Data Visualization
**Test**: Add transactions and verify chart accuracy
**Expected**: Charts reflect actual transaction data with proper scaling
**Refinement**: Enhanced chart styling, added tooltips, improved color schemes

### Test Case 5: CSV Export Functionality
**Test**: Export transactions for various date ranges
**Expected**: Valid CSV files with proper formatting and complete data
**Refinement**: Added file naming conventions, error handling, and export progress indicators

### Test Case 6: Database Performance
**Test**: Add 1000+ transactions and measure app responsiveness
**Expected**: Smooth performance with pagination and efficient queries
**Refinement**: Implemented database indexing, query optimization, and lazy loading

### Test Case 7: State Management
**Test**: Add transaction and verify updates across all screens
**Expected**: Immediate reflection of changes throughout the app
**Refinement**: Enhanced Provider pattern implementation with proper notifyListeners calls

---

## Technical Architecture

### Database Design (SQLite)
```sql
-- Transactions Table
CREATE TABLE transactions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    amount REAL NOT NULL,
    type INTEGER NOT NULL,
    categoryId INTEGER NOT NULL,
    date INTEGER NOT NULL,
    note TEXT,
    createdAt INTEGER NOT NULL,
    updatedAt INTEGER NOT NULL,
    FOREIGN KEY (categoryId) REFERENCES categories (id)
);

-- Categories Table
CREATE TABLE categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    color INTEGER NOT NULL,
    isIncome INTEGER NOT NULL,
    icon INTEGER NOT NULL,
    createdAt INTEGER NOT NULL,
    updatedAt INTEGER NOT NULL
);

-- Savings Goals Table
CREATE TABLE savings_goals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    targetAmount REAL NOT NULL,
    currentAmount REAL DEFAULT 0.0,
    dueDate INTEGER NOT NULL,
    completedDate INTEGER,
    description TEXT,
    createdAt INTEGER NOT NULL,
    updatedAt INTEGER NOT NULL
);
```

### State Management
- **Provider pattern** for app-wide state management
- **AppState class** managing transactions, categories, and settings
- **Reactive UI updates** with ChangeNotifier and Consumer widgets

### File Structure
```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── transaction.dart
│   ├── category.dart
│   ├── savings_goal.dart
│   └── models.dart
├── services/                 # Business logic
│   ├── local_db_service.dart
│   ├── prefs_service.dart
│   ├── export_service.dart
│   └── services.dart
├── screens/                  # UI screens
│   ├── main_navigation_screen.dart
│   ├── home_dashboard_screen.dart
│   ├── transactions_list_screen.dart
│   ├── add_edit_transaction_screen.dart
│   ├── categories_screen.dart
│   ├── reports_screen.dart
│   ├── savings_goals_screen.dart
│   └── settings_screen.dart
├── widgets/                  # Reusable widgets
│   ├── budget_alert_banner.dart
│   ├── balance_card.dart
│   ├── quick_action_buttons.dart
│   └── mini_chart_widget.dart
└── state/                    # State management
    └── app_state.dart
```

---

## Build Instructions

### Prerequisites
- Flutter SDK (>=3.10.0)
- Dart SDK (>=3.0.0)
- Android Studio or VS Code with Flutter extensions
- Android device or emulator for testing

### Development Setup
1. **Clone the repository**
   ```bash
   git clone [GITHUB_REPO_URL]
   cd personal-finance-manager
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Run tests**
   ```bash
   flutter test
   ```

### Building APK for Release

1. **Build APK**
   ```bash
   flutter build apk --release
   ```

2. **Build App Bundle** (recommended for Play Store)
   ```bash
   flutter build appbundle --release
   ```

3. **Locate the APK**
   - APK: `build/app/outputs/flutter-apk/app-release.apk`
   - AAB: `build/app/outputs/bundle/release/app-release.aab`

### Code Quality
```bash
# Run linter
flutter analyze

# Format code
flutter format .

# Run all tests with coverage
flutter test --coverage
```

---

## Milestones Implementation

### Milestone 1: Core UI and Static Data ✅
- [x] Create Flutter project structure
- [x] Implement all screen UIs with navigation
- [x] Add static data for testing
- [x] Basic chart implementation
- [x] Balance display with sample data

### Milestone 2: Database Integration and Full Functionality
- [ ] Complete SQLite database integration
- [ ] Implement all CRUD operations
- [ ] Connect charts to real data
- [ ] Finalize CSV export functionality
- [ ] Comprehensive testing and debugging
- [ ] APK generation and deployment

---

## Dependencies

```yaml
dependencies:
  flutter: sdk
  provider: ^6.1.1          # State management
  sqflite: ^2.3.0           # Local database
  path_provider: ^2.1.1     # File system access
  shared_preferences: ^2.2.2 # User preferences
  intl: ^0.18.1             # Internationalization
  fl_chart: ^0.64.0         # Charts and graphs
  csv: ^5.0.2               # CSV file generation
  cupertino_icons: ^1.0.6   # iOS-style icons

dev_dependencies:
  flutter_test: sdk
  flutter_lints: ^3.0.0     # Code linting
```

---

## Extended Functionality

### Budget Alerts System
- **Threshold Configuration**: Set monthly budget limits per category and overall
- **Alert Levels**: Info (50%), Warning (75%), Critical (90%), Exceeded (100%+)
- **Visual Indicators**: Color-coded banners with actionable insights
- **Projection Logic**: Calculates spending pace and warns before month-end

### CSV Export Features
- **Flexible Date Ranges**: Export transactions for any time period
- **Multiple Formats**: Transactions, Categories, Savings Goals, Monthly Reports
- **File Management**: Automatic naming, storage management, sharing options
- **Data Integrity**: Complete transaction data with category names and metadata

---

## Future Enhancements

- [ ] **Cloud Synchronization**: Backup data to cloud storage
- [ ] **Bank Integration**: Import transactions from bank accounts
- [ ] **Expense Recognition**: OCR for receipt scanning
- [ ] **Investment Tracking**: Portfolio management features
- [ ] **Bill Reminders**: Recurring transaction alerts
- [ ] **Multi-Currency**: Support for multiple currencies
- [ ] **Data Visualization**: Advanced reporting and insights
- [ ] **Widget Support**: Home screen widgets for quick access

---

## Team Presentation

**Presentation Link**: [TO BE ADDED - YouTube Video]

The presentation will demonstrate:
1. App overview and navigation flow
2. Transaction entry and management
3. Budget alerts and savings goals
4. Reports and data visualization
5. CSV export functionality
6. Technical architecture discussion
7. Development challenges and solutions

---

## GitHub Repository

**Repository Link**: [TO BE ADDED]

The repository includes:
- Complete source code with documentation
- Comprehensive test suite
- Build and deployment instructions
- Issue tracking and project management
- Contributing guidelines and code standards

---

## Compliance & References

This project adheres to the following course requirements:

- **18-Day Development Schedule**: [TO BE LINKED]
- **Additional Requirements Document**: [TO BE LINKED]
- **Special Instructions Guidelines**: [TO BE LINKED]
- **Flutter GitHub Development Guide**: [TO BE LINKED]
- **Kanban Project Management**: [TO BE LINKED]

### Kanban Board Organization

Our GitHub Projects board uses the following columns:

- **Backlog**: Features and tasks planned for development
- **In Progress**: Currently active development work
- **Review**: Code ready for peer review and testing
- **Done**: Completed and tested features

**Board Usage**: 
1. All tasks start in Backlog with priority labels
2. Team members assign themselves to tasks and move to In Progress
3. Completed work moves to Review for peer validation
4. Reviewed and tested work moves to Done
5. Regular standup meetings to discuss progress and blockers

---

## Grading Acknowledgment

**Individual Grading Statement**: 
"I understand that you will be graded individually on group assignments and may not receive the same grade as all members."

**Team Member Signatures**:
- Waleed Moid Ahmed: ___________________
- Ashir Imran: ___________________

**Date**: ___________________

---

## Troubleshooting

### Common Issues

#### Amount Field Not Accepting Input
If the amount field is not responding to typing:

1. **Check for blocking widgets**: Ensure no `AbsorbPointer` or `IgnorePointer` widgets are wrapping the text field
2. **Avoid nested Scaffolds**: Make sure you're not nesting two `Scaffold` widgets on the same screen
3. **GestureDetector conflicts**: If using `GestureDetector` for keyboard dismissal, limit it to scroll areas and don't wrap the TextField directly
4. **Controller mutations**: Never set `controller.text` inside `onChanged` callbacks as this overrides user keystrokes
5. **Ensure field properties**: Verify that `enabled: true` and `readOnly: false` are set

#### Text Input Formatting Issues
- The MoneyTextField automatically converts commas to dots for decimal input
- Maximum 2 decimal places are enforced
- Invalid characters are automatically filtered out
- Caret position is maintained during formatting

#### Performance Issues
- Large transaction datasets use pagination automatically
- Database queries are optimized with proper indexing
- Consider clearing old data if performance degrades significantly

---

## License

This project is developed for academic purposes as part of UG26 Group Project 1. All rights reserved to the development team.

---

*Personal Finance Manager - Taking control of your financial future, one transaction at a time.*#   P r o j e c t - 0 1  
 
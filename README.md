#  Expense Logger

##  Project Overview
**Title:** Expense Logger  
**Objective:** A personal finance tracker app for managing, saving, and visualizing daily expenses.  
**Technology Used:** Flutter + Dart  
**IDE:** Visual Studio Code  

---

##  Project Goal
A mobile and web-ready Flutter app that demonstrates essential Dart and Flutter concepts including:
- Persistent data storage  
- UI state management  
- Data visualization  
- Responsive UI for Chrome and mobile  

The **Expense Logger** helps users manage their spending habits by tracking expenses, auto-saving data, and visualizing spending distribution through pie charts.

---

##  Core Concepts Demonstrated
-  Flutter Widgets and Material Design principles  
-  Persistent Local Storage (SharedPreferences)  
-  Stateful Widgets and State Management  
-  Dynamic Chart Visualization using `fl_chart`  
-  Asynchronous operations with Futures and async/await  
-  Data-driven UI rendering  

---

## ✨ Application Features
 Add expense entries with title, amount, and category  
 Automatically saves user data locally (no account needed)  
 Generates expense breakdown using interactive pie charts  
 Uses SharedPreferences for instant data recall after app restarts  
 Clean, intuitive interface built for accessibility  
 Logout/Quit option that safely stores data before exiting  

---

##  About Flutter
**Flutter** is an open-source framework by Google for building beautiful, natively compiled applications for mobile, web, and desktop from a single codebase.  

**Dart** is the programming language used with Flutter, designed for fast development and expressive UI.

---

## 🛠️ Installation Guide

### Step 1: Prerequisites
Make sure the following tools are installed and configured:
-  **Flutter SDK** (version `>=3.0.0 <4.0.0`)
-  **Dart SDK**
-  **Visual Studio Code** with Flutter/Dart extensions
-  **Chrome or Android Emulator**
-  **Windows Developer Mode** enabled  
  *(To enable, run this command in PowerShell:)*  
  ```bash
  start ms-settings:developers
  ```

---

### Step 2: Clone the Repository
```bash
git clone https://github.com/ACESKYPER/expense_logger.git
cd expense_logger
```

---

### Step 3: Install Dependencies
```bash
flutter pub get
```

You should see:
```
Got dependencies!
6 packages have newer versions incompatible with dependency constraints.
```
*(This is normal as Flutter locks compatible versions.)*

---

### Step 4: Run the Application
Run on Chrome:
```bash
flutter run -d chrome
```
Run on Windows:
```bash
flutter run -d windows
```

---

##  Environment Configuration
**pubspec.yaml:**
```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.2
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.2.2
  fl_chart: ^0.69.0
```

**Environment:**
- Flutter SDK: >=3.0.0 <4.0.0  
- IDE: Visual Studio Code  
- Platform: Chrome + Windows  

---

##  Expected App Behavior
- Adds new expenses dynamically  
- Automatically **saves and restores** user data on app restart  
- Displays a **visual pie chart** for expense summaries  
- Allows **safe logout or quit** with final data saved  

---

##  Project Structure
```text
expense_logger/
├── lib/
│   ├── main.dart
│   ├── pages/
│   │   └── home_page.dart
│   ├── services/
│   │   └── api_service.dart
│   └── widgets/
│       └── expense_tile.dart
├── pubspec.yaml
└── README.md
```

---

##  Example UI Flow
1. Launch the app — Home screen displays expense overview  
2. Tap ➕ to add a new expense  
3. Expense instantly updates and auto-saves  
4. Pie chart updates visually  
5. Tap logout/quit to safely save and close the app  

---

##  Future Improvements
-  Cloud sync using Firebase  
-  Categorize expenses by type  
-  Dark/light theme toggle  
-  Export data to CSV/PDF  
-  Implement user authentication  

---

## 🔧 Common Issues and Fixes

**Issue 1:**  
 *Building with plugins requires symlink support*  
**Fix:** Enable Developer Mode using:  
```bash
start ms-settings:developers
```

**Issue 2:**  
 *Packages not found (shared_preferences / fl_chart)*  
**Fix:**  
```bash
flutter clean
flutter pub get
```

**Issue 3:**  
 *Data lost after restart*  
**Fix:** Ensure SharedPreferences save/load logic runs in `initState()` and `setState()`.

---

##  AI Prompt Journal

**Prompt 1:**  
> “How can I make my Flutter app remember user data after restart?”  
**AI Response:** Used SharedPreferences to save and restore expense data automatically.

**Prompt 2:**  
> “My app says symlink not supported.”  
**AI Response:** Enabled Windows Developer Mode.

**Prompt 3:**  
> “Create a logout button that saves user data.”  
**AI Response:** Added logout option that commits SharedPreferences data before exit.

---

##  Learning Resources
- [Flutter Documentation](https://flutter.dev/docs)  
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)  
- [Shared Preferences Package](https://pub.dev/packages/shared_preferences)  
- [fl_chart Package](https://pub.dev/packages/fl_chart)  

---

 *Built with , Flutter, and Dart by [KERRY FRANCIS]*

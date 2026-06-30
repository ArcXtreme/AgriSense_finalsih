# AgriSense Frontend - Flutter Mobile Application

This directory contains the mobile application for AgriSense (SIH-25044), an AI-driven smart agriculture management platform. The application is built using Flutter, providing cross-platform compatibility for Android, iOS, and Web.

## 📱 Features

- **Multi-language UI**: Localization in English, Hindi (हिंदी), and Odia (ଓଡ଼ିଆ).
- **Interactive Dashboards**: Key metrics on yield predictions (using `fl_chart`), local weather, and soil health.
- **AI Yield Configuration**: Form wizard to select crop, season, district, land area, and enter Nitrogen (N), Phosphorus (P), and Potassium (K) levels with real-time gauge feedback.
- **Speech-to-Text Support**: Audio-to-text conversion for easy voice input, supporting regional accents and languages.
- **Offline Mode**: Full local data persistence using `sqflite` (SQLite) and queueing operations for remote synchronization when offline.
- **Geospatial Maps**: Visual representation of farm boundaries using OpenStreetMap via `flutter_map`.

## 🛠️ Getting Started

### Prerequisites

- Flutter SDK (v3.10.1 or higher is recommended)
- Android Studio / VS Code with Flutter extensions
- Cocoadocs / Xcode (for iOS builds)

### Installation

1. Fetch the project dependencies:
   ```bash
   flutter pub get
   ```

2. If you are developing on a physical device, update the IP address of your backend server in `lib/services/api_service.dart`. For localhost or simulator/web, it defaults automatically:
   ```dart
   static String get _baseUrl {
     if (kIsWeb) {
       return 'http://127.0.0.1:8000/api/v1';
     }
     // Replace with your local machine's IP or active ngrok link
     return 'https://unnodding-arlena-covenantal.ngrok-free.dev/api/v1';
   }
   ```

3. Run code analysis:
   ```bash
   flutter analyze
   ```

4. Build and run the app on a connected emulator or device:
   ```bash
   flutter run
   ```

## 📁 Key File Structure

- `lib/main.dart` - Application entry point.
- `lib/providers/app_state.dart` - Global state management for authentication, local configuration, and prediction history.
- `lib/screens/` - Folder containing screens for Login, Signup, Admin dashboard, and Farmer Home.
- `lib/services/` - Integration helpers for API network calls (`api_service.dart`) and offline queueing database (`offline_sync_service.dart`).
- `lib/widgets/` - Highly reusable interface components (gauges, graphs, voice handlers).
- `lib/utils/translations.dart` - Full localization dictionary translations.

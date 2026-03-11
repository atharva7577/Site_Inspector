# Site Inspector

A production-ready Flutter app for construction site inspection management.

## Features

- **Authentication**: Login and signup with form validation
- **Projects Management**: View and manage construction projects
- **Site Visits**: Log and track site inspections
- **Reports**: Generate and view inspection reports
- **Plan Viewer**: View construction plans with zoom capability
- **Profile Management**: User profile and settings

## Architecture

This app follows clean architecture principles with:
- **Feature-first folder structure**
- **Riverpod** for state management
- **GoRouter** for navigation with route guards
- **Dio** for API calls
- **Freezed** for immutable models (ready for code generation)

## Setup

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Run code generation (when you add Freezed models):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. Configure backend URL:
```bash
flutter run --dart-define=BASE_URL=http://your-backend-url/api
```

### Running the App

```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App-wide constants
│   ├── theme/          # App theme configuration
│   └── utils/          # Utilities (API client, helpers)
├── features/
│   ├── auth/           # Authentication feature
│   ├── projects/       # Projects management
│   ├── site_visit/     # Site visit logging
│   └── reports/        # Reports generation
├── shared/             # Shared widgets and components
├── main.dart           # App entry point
└── router.dart         # Navigation configuration
```

## State Management

This app uses Riverpod for state management. Providers are organized within each feature's `providers/` directory.

## Navigation

GoRouter is configured with:
- Route guards for authentication
- Automatic redirects for protected routes
- Bottom navigation for main app sections

## API Integration

The API client is set up with Dio and includes:
- Automatic token management
- Error handling
- Request/response interceptors

Configure the base URL through environment variables:
```dart
const String baseUrl = String.fromEnvironment(
  'BASE_URL',
  defaultValue: 'http://localhost:3000/api',
);
```

## TODO

- [ ] Connect auth screens to backend API
- [ ] Implement projects CRUD operations
- [ ] Add site visit logging with image capture
- [ ] Implement PDF report generation
- [ ] Add pin overlay system to plan viewer
- [ ] Set up local storage for offline support
- [ ] Add unit and widget tests

## License

Copyright © 2026 Site Inspector

# 🏗️ Site Inspector — Project Structure

> A full-stack construction site inspection app.
> **Backend**: Node.js + Express + Prisma + PostgreSQL
> **Frontend**: Flutter + Riverpod + GoRouter

---

## Table of Contents

- [Project Overview](#project-overview)
- [Backend](#backend)
  - [Root Files](#backend-root-files)
  - [prisma/](#prisma)
  - [src/config/](#srcconfig)
  - [src/middleware/](#srcmiddleware)
  - [src/controllers/](#srccontrollers)
  - [src/routes/](#srcroutes)
- [Frontend](#frontend)
  - [Root Files](#frontend-root-files)
  - [lib/core/](#libcore)
  - [lib/shared/](#libshared)
  - [lib/features/auth/](#libfeaturesauth)
  - [lib/features/projects/](#libfeaturesprojects)
  - [lib/features/site_visit/](#libfeaturessite_visit)
  - [lib/features/reports/](#libfeaturesreports)
- [Database Models](#database-models)
- [API Routes Summary](#api-routes-summary)

---

## Project Overview

```
Site-Inspector/
├── backend/          # Node.js/Express REST API
└── frontend/         # Flutter mobile app
```

---

## Backend

```
backend/
├── .env                  # Environment variables (DB URL, JWT secret, PORT)
├── .env.example          # Template for environment variables
├── package.json          # NPM dependencies and scripts
├── create-database.js    # One-time script to create the PostgreSQL database
├── create-test-user.js   # One-time script to seed a test user account
├── uploads/              # Uploaded files (plan images, pin photos)
├── prisma/
│   └── schema.prisma
└── src/
    ├── server.js
    ├── app.js
    ├── config/
    ├── middleware/
    ├── controllers/
    └── routes/
```

### Backend Root Files

| File | Description |
|------|-------------|
| `server.js` | Entry point. Starts the HTTP server on the configured port, handles graceful shutdown on `SIGTERM`/`SIGINT`. |
| `app.js` | Express app setup. Registers security headers (Helmet), CORS, request logging (Morgan), JSON body parsing, static file serving for `/uploads`, all API route groups, and the global error handler. |
| `package.json` | Defines dependencies (`express`, `prisma`, `bcrypt`, `jsonwebtoken`, `multer`, `cors`, `helmet`, `morgan`) and the `start` script. |
| `create-database.js` | Utility script to create the PostgreSQL database if it doesn't exist. Run once during initial setup. |
| `create-test-user.js` | Utility script to seed an initial user for testing. Run once during development setup. |

---

### `prisma/`

| File | Description |
|------|-------------|
| `schema.prisma` | Defines the full database schema using Prisma ORM. Contains 5 models: `User`, `Project`, `Plan`, `SiteVisit`, `Pin`, and `PinPhoto`. Configures PostgreSQL as the datasource. |

---

### `src/config/`

| File | Description |
|------|-------------|
| `database.js` | Instantiates and exports a singleton `PrismaClient` used across all controllers for database access. |
| `jwt.js` | Exports JWT configuration: reads `JWT_SECRET` from environment and sets token expiry to **7 days**. |

---

### `src/middleware/`

| File | Description |
|------|-------------|
| `auth.js` | JWT authentication middleware. Extracts the Bearer token from the `Authorization` header, verifies it, and attaches the decoded user payload to `req.user`. Returns 401 if missing or invalid. |
| `upload.js` | Multer file upload middleware. Configures disk storage to `uploads/`, generates unique filenames, restricts uploads to JPEG/PNG/GIF/PDF, and enforces a **10 MB** file size limit. |
| `errorHandler.js` | Global error handler (last middleware in chain). Handles Prisma-specific errors (P2002 duplicate → 409, P2025 not found → 404), validation errors, and falls back to 500 for unknown errors. |

---

### `src/controllers/`

| File | Description |
|------|-------------|
| `authController.js` | **register**: Hashes password with bcrypt, creates new user in DB, returns JWT token. **login**: Validates credentials, compares hashed password, returns JWT token. |
| `projectController.js` | Full CRUD for Projects. All operations are scoped to the authenticated user (`req.user.id`). `getProjectById` returns full nested data including plans, site visits, pins, and photos. |
| `planController.js` | **uploadPlan**: Saves an uploaded floor plan image (via Multer) to `uploads/` and records it in DB under a project. **getPlansByProject**: Lists all plans for a project. **deletePlan**: Removes a plan after ownership validation. |
| `siteVisitController.js` | CRUD for Site Visits. Creates visits linked to a project and optionally a specific plan. Fetches visits with nested pins and photos. Enforces user ownership before delete. |
| `pinController.js` | CRUD for Pins placed on floor plans. Each pin has coordinates (`x`, `y`), `angle`, `trade`, `observationType`, `status`, and optional `assignedTo`/`notes`. **addPinPhoto**: Attaches a photo upload to a specific pin. |
| `reportController.js` | **generateReport**: Fetches a full site visit snapshot (project, plan, pins, photos) for report generation. *PDF generation is a placeholder — not yet implemented.* |

---

### `src/routes/`

| File | Description |
|------|-------------|
| `authRoutes.js` | `POST /api/auth/register`, `POST /api/auth/login` — public routes, no auth required. |
| `projectRoutes.js` | `GET/POST /api/projects`, `GET/PUT/DELETE /api/projects/:id` — all protected by auth middleware. |
| `planRoutes.js` | `POST /api/plans` (with file upload), `GET /api/plans/project/:projectId`, `DELETE /api/plans/:id` — protected. |
| `siteVisitRoutes.js` | `POST /api/sitevisits`, `GET /api/sitevisits/project/:projectId`, `GET/DELETE /api/sitevisits/:id` — protected. |
| `pinRoutes.js` | `POST /api/pins`, `GET /api/pins/sitevisit/:siteVisitId`, `PUT/DELETE /api/pins/:id`, `POST /api/pins/photos` (with upload) — protected. |
| `reportRoutes.js` | `GET /api/reports/:siteVisitId` — protected. Returns full site visit data as JSON (PDF pending). |

---

## Frontend

```
frontend/
├── pubspec.yaml              # Flutter dependencies (riverpod, go_router, dio, freezed, etc.)
├── lib/
│   ├── main.dart
│   ├── router.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── theme/
│   │   └── utils/
│   ├── shared/
│   │   └── widgets/
│   └── features/
│       ├── auth/
│       ├── projects/
│       ├── site_visit/
│       └── reports/
└── android/                  # Android platform configuration
```

### Frontend Root Files

| File | Description |
|------|-------------|
| `main.dart` | App entry point. Wraps the app in `ProviderScope` (Riverpod) and boots `SiteInspectorApp` using `MaterialApp.router`. Applies `AppTheme.lightTheme`. |
| `router.dart` | GoRouter configuration via `routerProvider`. Defines all named routes. Implements redirect guards: unauthenticated users → `/login`; already-authenticated users hitting auth routes → `/projects`. Routes: `/login`, `/signup`, `/projects`, `/project/:id`, `/sitevisit/:id`, `/visit-log`, `/profile`. |
| `pubspec.yaml` | Declares all Flutter dependencies: `flutter_riverpod`, `go_router`, `dio`, `freezed`, `json_serializable`, `shared_preferences`, `image_picker`, etc. |

---

### `lib/core/`

#### `constants/`

| File | Description |
|------|-------------|
| `app_constants.dart` | App-wide constants: `baseUrl` for the API (configurable via `--dart-define`; defaults to `http://10.0.2.2:5000/api`), `SharedPreferences` storage keys, and all named route path strings. |

#### `theme/`

| File | Description |
|------|-------------|
| `app_theme.dart` | Defines the app's Material 3 light theme. Sets the primary color palette (orange `#FF6B35`, navy `#004E89`), `AppBar`, `Card`, `ElevatedButton`, `OutlinedButton`, `InputDecoration`, and `TextTheme` styles. |

#### `utils/`

| File | Description |
|------|-------------|
| `api_client.dart` | Dio-based HTTP client class (`ApiClient`). Configures base URL, 30-second timeouts, JSON headers, and an interceptor for error handling. Exposes `get`, `post`, `put`, `delete`, `patch` methods, and `setAuthToken` / `removeAuthToken` for JWT injection. Provided via `apiClientProvider`. |

---

### `lib/shared/`

#### `widgets/`

| File | Description |
|------|-------------|
| `bottom_nav_bar.dart` | Shared bottom navigation bar widget used across main screens (Projects, Visit Log, Profile). |
| `plan_viewer_placeholder.dart` | Placeholder widget shown when no floor plan is loaded in the plan viewer screen. |

---

### `lib/features/auth/`

Handles user registration, login, logout, and profile display.

```
auth/
├── data/
│   ├── auth_repository.dart
│   └── auth_service.dart
├── presentation/
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   └── profile_screen.dart
└── providers/
    └── auth_provider.dart
```

| File | Description |
|------|-------------|
| `auth_service.dart` | Low-level HTTP calls for auth. Calls `POST /api/auth/login` and `POST /api/auth/register` via `ApiClient`. |
| `auth_repository.dart` | Auth business logic layer. Orchestrates `AuthService` calls, persists/removes the JWT token and user ID in `SharedPreferences`, and exposes `login`, `register`, `logout`, and `getStoredToken` methods. |
| `auth_provider.dart` | Riverpod `StateNotifier` managing the `AuthState` (user data + `isAuthenticated` flag). Initializes from stored token on app start. Calls the repository and updates state on login/logout/register. |
| `login_screen.dart` | Login UI. Email + password form, validation, calls `authProvider`, navigates to `/projects` on success. |
| `signup_screen.dart` | Registration UI. Name, email, password, company name fields, validation, calls `authProvider`. |
| `profile_screen.dart` | Displays the authenticated user's name, email, role, and company info. Contains logout button that calls `authProvider.logout()` and navigates to `/login`. |

---

### `lib/features/projects/`

Handles listing and managing construction projects.

```
projects/
├── data/
│   └── project_repository.dart
├── presentation/
│   ├── projects_screen.dart
│   ├── project_detail_screen.dart
│   └── add_project_dialog.dart
└── providers/
    └── project_provider.dart
```

| File | Description |
|------|-------------|
| `project_repository.dart` | Calls the projects API (`GET`, `POST`, `PUT`, `DELETE /api/projects`). Attaches the JWT token from `SharedPreferences` to each request. |
| `project_provider.dart` | Riverpod `StateNotifier` for project list state. Loads projects on init, exposes `fetchProjects`, `addProject`, and `deleteProject`. |
| `projects_screen.dart` | Main screen listing all projects as cards with name, address, and visit count. FAB opens the add project dialog. Tapping a card navigates to `/project/:id`. |
| `project_detail_screen.dart` | Detail view for a single project. Shows project metadata, lists its floor plans (with upload CTA), and lists site visits with status badges. Allows starting a new site visit. |
| `add_project_dialog.dart` | Bottom sheet dialog form for creating a new project (name + address fields). Calls `projectProvider.addProject`. |

---

### `lib/features/site_visit/`

Core inspection feature. Handles site visits, interactive floor plan pins, and observation logging.

```
site_visit/
├── data/
│   ├── site_visit_repository.dart
│   └── pin_repository.dart
├── models/
│   ├── site_visit_model.dart        # Freezed model
│   ├── site_visit_model.freezed.dart
│   ├── site_visit_model.g.dart
│   ├── pin_model.dart               # Freezed model
│   ├── pin_model.freezed.dart
│   └── pin_model.g.dart
├── presentation/
│   ├── plan_viewer_screen.dart
│   ├── site_visit_screen.dart
│   ├── visit_log_screen.dart
│   └── widgets/
│       └── pin_form_bottom_sheet.dart
└── providers/
    ├── site_visit_provider.dart
    └── pin_provider.dart
```

| File | Description |
|------|-------------|
| `site_visit_repository.dart` | API calls for site visits: create, fetch by project, fetch by ID, and delete (`/api/sitevisits`). |
| `pin_repository.dart` | API calls for pins: create, fetch by site visit, update, delete, and photo upload (`/api/pins`). |
| `site_visit_model.dart` | Immutable `SiteVisit` data model (using `freezed`). Fields: `id`, `title`, `createdAt`, `projectId`, `planId`, `pins`. |
| `pin_model.dart` | Immutable `Pin` data model (using `freezed`). Fields: `id`, `x`, `y`, `angle`, `title`, `trade`, `observationType`, `status`, `assignedTo`, `notes`, `photos`. |
| `*.freezed.dart` / `*.g.dart` | Auto-generated code for `freezed` immutability and `json_serializable` JSON parsing. Do not edit manually. |
| `plan_viewer_screen.dart` | The heart of the app. Renders the floor plan image and overlays interactive pins on it. Supports tap-to-place pins, drag to reposition, view pin details, and filter by status/trade. Large file (~21KB). |
| `site_visit_screen.dart` | Entry view for a site visit session. Shows visit title and navigates into the plan viewer. |
| `visit_log_screen.dart` | Lists all site visits across all projects (visit log/history view). |
| `pin_form_bottom_sheet.dart` | Bottom sheet form for creating or editing a pin observation. Fields: title, trade, observation type, status, assigned to, notes, and photo attachment. |
| `site_visit_provider.dart` | Riverpod `StateNotifier` for site visit state. Manages fetching, creating, and deleting visits via the repository. |
| `pin_provider.dart` | Riverpod `StateNotifier` for pin state within a visit. Manages adding, updating, deleting pins, and uploading pin photos. |

---

### `lib/features/reports/`

Placeholder feature for inspection report generation (PDF export).

```
reports/
├── data/          # (empty — repository not yet implemented)
├── presentation/
│   └── reports_screen.dart
└── providers/     # (empty — provider not yet implemented)
```

| File | Description |
|------|-------------|
| `reports_screen.dart` | Basic placeholder screen for the reports section. Full implementation pending. |

---

## Database Models

```
User ──< Project ──< Plan
              │
              └──< SiteVisit ──< Pin ──< PinPhoto
```

| Model | Key Fields |
|-------|-----------|
| `User` | `id`, `name`, `email`, `password` (hashed), `role`, `companyName`, `companyLogo` |
| `Project` | `id`, `name`, `address`, `imageUrl`, `userId` (FK → User) |
| `Plan` | `id`, `name`, `imageUrl` (floor plan image path), `projectId` (FK → Project) |
| `SiteVisit` | `id`, `title`, `createdAt`, `projectId` (FK), `planId?` (FK → Plan) |
| `Pin` | `id`, `x`, `y`, `angle`, `title`, `trade`, `observationType`, `status`, `assignedTo?`, `notes?`, `siteVisitId` (FK) |
| `PinPhoto` | `id`, `imageUrl`, `pinId` (FK → Pin) |

---

## API Routes Summary

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| `POST` | `/api/auth/register` | ❌ | Register new user |
| `POST` | `/api/auth/login` | ❌ | Login and get JWT |
| `GET` | `/api/projects` | ✅ | List user's projects |
| `POST` | `/api/projects` | ✅ | Create a project |
| `GET` | `/api/projects/:id` | ✅ | Get project with full nested data |
| `PUT` | `/api/projects/:id` | ✅ | Update project |
| `DELETE` | `/api/projects/:id` | ✅ | Delete project |
| `POST` | `/api/plans` | ✅ | Upload a floor plan (multipart) |
| `GET` | `/api/plans/project/:projectId` | ✅ | Get plans for a project |
| `DELETE` | `/api/plans/:id` | ✅ | Delete a plan |
| `POST` | `/api/sitevisits` | ✅ | Create a site visit |
| `GET` | `/api/sitevisits/project/:projectId` | ✅ | Get visits for a project |
| `GET` | `/api/sitevisits/:id` | ✅ | Get a single visit with pins |
| `DELETE` | `/api/sitevisits/:id` | ✅ | Delete a site visit |
| `POST` | `/api/pins` | ✅ | Create a pin observation |
| `GET` | `/api/pins/sitevisit/:siteVisitId` | ✅ | Get all pins for a visit |
| `PUT` | `/api/pins/:id` | ✅ | Update pin data |
| `DELETE` | `/api/pins/:id` | ✅ | Delete a pin |
| `POST` | `/api/pins/photos` | ✅ | Upload photo for a pin (multipart) |
| `GET` | `/api/reports/:siteVisitId` | ✅ | Generate report data (PDF pending) |
| `GET` | `/health` | ❌ | Server health check |

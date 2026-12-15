# Reyncana | Architecture

## Version 2.0 data flow

The GetX controller loads a per-account and per-server snapshot plus pending changes from SharedPreferences. It replays queued writes in order with stable client IDs, then refreshes the collections over REST. Workout sets may carry a catalog exercise ID, calendar plans carry a list of exercise IDs, and body weights use the `body-weights` collection. The bundled catalog is available before the first frame. The original architecture follows.


**Versi 1.0 · Sumber keputusan: [PRD.md](./PRD.md) · [desain.md](./desain.md)**

---

## 1. Folder Structure

```
Reyncana/
├── android/                          # Android host (unchanged by Flutter code)
│   └── app/
│       └── src/main/
│           └── AndroidManifest.xml
│
├── server/                           # Node.js REST API
│   ├── server.mjs                    # Express-style HTTP server entry
│   ├── package.json
│   ├── middleware/
│   │   └── auth.mjs                  # Firebase ID-token verification
│   ├── routes/
│   │   ├── me.mjs                    # GET/PUT /api/v1/me
│   │   ├── exercises.mjs             # GET /api/v1/exercises, /exercises/:id
│   │   ├── guides.mjs                # GET /api/v1/guides
│   │   ├── workout_sessions.mjs      # CRUD /api/v1/workout-sessions
│   │   ├── activities.mjs            # CRUD /api/v1/activities (run/walk)
│   │   ├── journal_entries.mjs       # CRUD /api/v1/journal-entries
│   │   ├── calendar_plans.mjs        # CRUD /api/v1/calendar-plans
│   │   ├── daily_step_totals.mjs     # GET/PUT/DELETE /api/v1/daily-step-totals/:date
│   │   ├── log.mjs                   # GET /api/v1/log (combined feed)
│   │   ├── day_summary.mjs           # GET /api/v1/day-summary
│   │   ├── calendar.mjs              # GET /api/v1/calendar
│   │   └── progress.mjs              # GET /api/v1/progress
│   ├── db/
│   │   ├── schema.sql                # SQLite DDL (see §3)
│   │   └── seed.sql                  # QA reference data (PRD §6)
│   └── data/                         # SQLite file at runtime (gitignored)
│       └── reyncana.db
│
├── lib/                              # Flutter/Dart application
│   ├── main.dart                     # App entry, binding, router
│   │
│   ├── app/
│   │   ├── routes.dart               # Named route constants & GetPages
│   │   ├── bindings.dart             # Global GetX bindings
│   │   └── middleware/
│   │       └── auth_guard.dart       # Route guard: redirect to login if no session
│   │
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_theme.dart        # reyncanaTheme(Brightness, AccentKey) → ThemeData
│   │   │   ├── app_colors.dart       # openGym neutral ramp + 8 AccentPalettes + status
│   │   │   ├── app_typography.dart   # TextStyle factory (34/26/20/16/14/12 + tabular)
│   │   │   ├── app_spacing.dart      # Spacing scale (4..32) + radius + motion tokens
│   │   │   └── muscle_map_theme.dart # ThemeExtension for map/heatmap/chart tokens
│   │   ├── constants/
│   │   │   ├── muscle_ids.dart       # 10 muscle-group IDs + MuscleMap SVG slug mapping
│   │   │   ├── equipment.dart        # Equipment enum (tanpaAlat, dumbbell …)
│   │   │   └── api_config.dart       # Base URL, timeouts, pagination size
│   │   ├── utils/
│   │   │   ├── date_utils.dart       # dateOnly, dateKey, weekRange, monthRange
│   │   │   ├── number_format.dart    # Indonesian locale: "2,4 km", "2.300 langkah"
│   │   │   ├── svg_path_parser.dart  # Pure-Dart SVG path `d` parser for BodyMap
│   │   │   └── validators.dart       # Shared field validation (mirrors API rules)
│   │   └── errors/
│   │       └── api_exception.dart    # Typed API error with field map for 422
│   │
│   ├── data/
│   │   ├── models/
│   │   │   ├── user_profile.dart     # UserProfile: uid, displayName, email, tz
│   │   │   ├── exercise.dart         # Exercise: catalog item (read-only)
│   │   │   ├── guide.dart            # Guide: push/pull/legs exercise list
│   │   │   ├── workout_session.dart  # WorkoutSession → WorkoutExercise → WorkoutSet
│   │   │   ├── activity_log.dart     # ActivityLog: kind=run|walk
│   │   │   ├── journal_entry.dart    # JournalEntry: title?, body
│   │   │   ├── calendar_plan.dart    # CalendarPlan: startTime?, endTime?
│   │   │   ├── daily_step_total.dart # DailyStepTotal: steps, version
│   │   │   ├── step_summary.dart     # StepSummary: value?, source
│   │   │   ├── day_summary.dart      # DaySummary: activityCount, streak …
│   │   │   ├── progress_data.dart    # ProgressData: series, muscleSetMap
│   │   │   └── calendar_markers.dart # CalendarMarkers: journalCount, planCount
│   │   ├── providers/
│   │   │   ├── api_client.dart       # HTTP client: bearer token, timeout, error parse
│   │   │   └── auth_provider.dart    # Firebase Auth: signIn, signUp, verify, signOut
│   │   ├── repositories/
│   │   │   ├── auth_repository.dart
│   │   │   ├── profile_repository.dart
│   │   │   ├── exercise_repository.dart
│   │   │   ├── workout_repository.dart
│   │   │   ├── activity_repository.dart
│   │   │   ├── journal_repository.dart
│   │   │   ├── plan_repository.dart
│   │   │   ├── step_repository.dart
│   │   │   ├── log_repository.dart
│   │   │   ├── day_summary_repository.dart
│   │   │   ├── calendar_repository.dart
│   │   │   └── progress_repository.dart
│   │   └── static/
│   │       └── body_paths.dart       # MIT MuscleMap front/back male & female SVG paths
│   │
│   ├── controllers/
│   │   ├── auth_controller.dart      # permanent: session state, token refresh
│   │   ├── theme_controller.dart     # permanent: themeMode, accentKey, bodyDiagram, restSec
│   │   ├── today_controller.dart     # DaySummary, plans, streak
│   │   ├── log_controller.dart       # Paginated list, filters (date, kind)
│   │   ├── catalog_controller.dart   # Exercise search, muscle/equipment filter
│   │   ├── workout_editor_controller.dart  # Draft session, rest timer, last-time hints
│   │   ├── activity_editor_controller.dart # Draft run / walk
│   │   ├── progress_controller.dart  # Period, muscleSetMap, heatmap, chartSeries
│   │   ├── journal_controller.dart   # Calendar markers, agenda, CRUD
│   │   ├── plan_controller.dart      # Plan CRUD & weekly schedule
│   │   └── step_controller.dart      # Daily step total, source display
│   │
│   ├── ui/
│   │   ├── shell/
│   │   │   ├── app_shell.dart        # Scaffold + frosted openGym-style bottom bar
│   │   │   ├── app_header.dart       # Wordmark/title, streak pill, theme, avatar
│   │   │   └── add_panel.dart        # Inset-grouped bottom sheet: 5 action rows
│   │   ├── auth/
│   │   │   ├── login_page.dart
│   │   │   ├── register_page.dart
│   │   │   ├── verify_page.dart
│   │   │   ├── forgot_password_page.dart
│   │   │   └── profile_page.dart
│   │   ├── today/
│   │   │   ├── today_page.dart
│   │   │   └── week_strip_card.dart  # 7-day strip + embedded Hari ini row
│   │   ├── log/
│   │   │   ├── log_page.dart
│   │   │   └── log_tile.dart
│   │   ├── catalog/
│   │   │   ├── catalog_page.dart
│   │   │   ├── muscle_picker.dart    # Map view + List view
│   │   │   ├── exercise_detail_page.dart
│   │   │   └── guide_page.dart
│   │   ├── workout/
│   │   │   ├── workout_editor_page.dart
│   │   │   ├── set_row.dart          # Stepper weight/reps + circular check
│   │   │   ├── rest_timer_bar.dart   # Floating -15s/+15s/Lewati bar
│   │   │   └── workout_detail_page.dart
│   │   ├── activity/
│   │   │   ├── run_editor_page.dart
│   │   │   ├── walk_editor_page.dart
│   │   │   └── activity_detail_page.dart
│   │   ├── progress/
│   │   │   ├── progress_page.dart
│   │   │   ├── activity_heatmap.dart # 52-week GitHub-style intensity grid
│   │   │   ├── body_map.dart         # Male/female front+back CustomPainter
│   │   │   ├── muscle_detail_panel.dart
│   │   │   └── metric_chart.dart     # Interactive area/bar chart with tooltip
│   │   ├── journal/
│   │   │   ├── journal_page.dart     # Calendar + agenda
│   │   │   ├── calendar_grid.dart
│   │   │   ├── journal_editor_page.dart
│   │   │   └── journal_detail_page.dart
│   │   ├── plan/
│   │   │   ├── plan_editor_page.dart
│   │   │   └── plan_detail_page.dart
│   │   └── widgets/
│   │       ├── inset_section.dart    # openGym Section & Row with hairline divider
│   │       ├── segmented_pill.dart   # Sliding thumb segmented control
│   │       ├── stepper_field.dart    # [-] numeric input [+]
│   │       ├── loading_indicator.dart
│   │       ├── error_banner.dart
│   │       ├── empty_state.dart
│   │       ├── confirm_dialog.dart
│   │       ├── date_picker_field.dart
│   │       ├── time_picker_field.dart
│   │       └── unsaved_changes_dialog.dart
│
├── assets/                           # Flutter asset root (declared in pubspec.yaml)
│   └── body/                         # Reference SVG assets (male/female front/back)
│
├── pubspec.yaml
├── analysis_options.yaml
├── Architecture.md                   # ← this file
├── PRD.md
├── desain.md
├── .antigravityrules
└── .gitignore
```

---

## 2. Named Routes

| Path constant | Flutter route | Purpose |
|---|---|---|
| `Routes.today` | `/today` | Tab 1 — Hari ini |
| `Routes.log` | `/log` | Tab 2 — Log |
| `Routes.progress` | `/progress` | Tab 3 — Progres |
| `Routes.journal` | `/journal` | Tab 4 — Jurnal |
| `Routes.login` | `/login` | Masuk |
| `Routes.register` | `/register` | Buat akun |
| `Routes.verify` | `/verify` | Verifikasi email |
| `Routes.forgotPassword` | `/forgot-password` | Lupa kata sandi |
| `Routes.profile` | `/profile` | Profil & pengaturan |
| `Routes.catalog` | `/catalog` | Katalog gerakan |
| `Routes.exerciseDetail` | `/exercise/:id` | Detail gerakan |
| `Routes.guide` | `/guide/:key` | Panduan Push / Pull / Legs |
| `Routes.workoutEditor` | `/workout/edit` | Editor sesi latihan |
| `Routes.workoutDetail` | `/workout/:id` | Detail sesi tersimpan |
| `Routes.runEditor` | `/run/edit` | Catat lari |
| `Routes.walkEditor` | `/walk/edit` | Catat jalan kaki |
| `Routes.activityDetail` | `/activity/:id` | Detail lari / jalan |
| `Routes.journalEditor` | `/journal/edit` | Tulis / edit jurnal |
| `Routes.journalDetail` | `/journal/:id` | Detail jurnal |
| `Routes.planEditor` | `/plan/edit` | Tambah / edit rencana |
| `Routes.planDetail` | `/plan/:id` | Detail rencana |

> Route parameters: `id` (server UUID), `key` (push | pull | legs).
> Editor routes receive arguments: `{date, id?, returnRoute?}` via `Get.arguments`.

---

## 3. Database Schema (SQLite — `server/db/schema.sql`)

```sql
-- =========================================================
-- Users
-- =========================================================
CREATE TABLE users (
  uid            TEXT PRIMARY KEY,                -- Firebase UID
  display_name   TEXT NOT NULL CHECK(length(trim(display_name)) BETWEEN 1 AND 60),
  email          TEXT NOT NULL,
  calendar_tz    TEXT NOT NULL DEFAULT 'Asia/Jakarta',
  created_at     TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at     TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);

-- =========================================================
-- Exercise catalog (shared, read-only for users)
-- =========================================================
CREATE TABLE exercises (
  id                  TEXT PRIMARY KEY,            -- e.g. "push_up_lutut"
  name                TEXT NOT NULL,
  aliases             TEXT NOT NULL DEFAULT '[]',  -- JSON array of strings
  primary_muscle_id   TEXT NOT NULL,               -- FK-like → muscle_ids constant
  secondary_muscle_ids TEXT NOT NULL DEFAULT '[]', -- JSON array
  equipment_ids       TEXT NOT NULL DEFAULT '[]',  -- JSON array
  contexts            TEXT NOT NULL DEFAULT '[]',  -- ["home","gym"]
  level               TEXT NOT NULL DEFAULT 'pemula',
  cues                TEXT NOT NULL DEFAULT '[]',  -- JSON array of instruction strings
  active              INTEGER NOT NULL DEFAULT 1
);

-- =========================================================
-- Guides (push / pull / legs)
-- =========================================================
CREATE TABLE guides (
  key           TEXT PRIMARY KEY,                  -- "push" | "pull" | "legs"
  title         TEXT NOT NULL,
  exercise_ids  TEXT NOT NULL DEFAULT '[]'          -- JSON ordered array
);

-- =========================================================
-- Workout sessions
-- =========================================================
CREATE TABLE workout_sessions (
  id            TEXT PRIMARY KEY,                  -- UUID
  uid           TEXT NOT NULL REFERENCES users(uid),
  local_date    TEXT NOT NULL,                     -- YYYY-MM-DD
  title         TEXT NOT NULL CHECK(length(trim(title)) BETWEEN 1 AND 80),
  duration_min  INTEGER CHECK(duration_min BETWEEN 1 AND 1440),
  note          TEXT CHECK(note IS NULL OR length(note) <= 1000),
  version       INTEGER NOT NULL DEFAULT 1,
  created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE INDEX idx_ws_uid_date ON workout_sessions(uid, local_date);

CREATE TABLE workout_exercises (
  id                      TEXT PRIMARY KEY,
  session_id              TEXT NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
  exercise_id             TEXT NOT NULL,
  name_at_log             TEXT NOT NULL,
  primary_muscle_id_at_log TEXT NOT NULL,
  sort_order              INTEGER NOT NULL,
  UNIQUE(session_id, sort_order)
);

CREATE TABLE workout_sets (
  id              TEXT PRIMARY KEY,
  workout_exercise_id TEXT NOT NULL REFERENCES workout_exercises(id) ON DELETE CASCADE,
  sort_order      INTEGER NOT NULL,
  done            INTEGER NOT NULL DEFAULT 0,      -- boolean 0/1
  reps            INTEGER CHECK(reps IS NULL OR reps BETWEEN 1 AND 999),
  load_grams      INTEGER CHECK(load_grams IS NULL OR load_grams BETWEEN 0 AND 9999990),
  UNIQUE(workout_exercise_id, sort_order)
);

-- =========================================================
-- Activities (run / walk)
-- =========================================================
CREATE TABLE activities (
  id            TEXT PRIMARY KEY,
  uid           TEXT NOT NULL REFERENCES users(uid),
  kind          TEXT NOT NULL CHECK(kind IN ('run','walk')),
  local_date    TEXT NOT NULL,
  duration_min  INTEGER CHECK(duration_min IS NULL OR duration_min BETWEEN 1 AND 1440),
  distance_m    INTEGER CHECK(distance_m IS NULL OR distance_m > 0),
  steps         INTEGER CHECK(steps IS NULL OR steps BETWEEN 1 AND 999999),
  note          TEXT CHECK(note IS NULL OR length(note) <= 1000),
  version       INTEGER NOT NULL DEFAULT 1,
  created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE INDEX idx_act_uid_date ON activities(uid, local_date);

-- =========================================================
-- Journal entries
-- =========================================================
CREATE TABLE journal_entries (
  id            TEXT PRIMARY KEY,
  uid           TEXT NOT NULL REFERENCES users(uid),
  local_date    TEXT NOT NULL,
  title         TEXT CHECK(title IS NULL OR length(title) <= 80),
  body          TEXT NOT NULL CHECK(length(trim(body)) BETWEEN 1 AND 5000),
  version       INTEGER NOT NULL DEFAULT 1,
  created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE INDEX idx_je_uid_date ON journal_entries(uid, local_date);

-- =========================================================
-- Calendar plans
-- =========================================================
CREATE TABLE calendar_plans (
  id            TEXT PRIMARY KEY,
  uid           TEXT NOT NULL REFERENCES users(uid),
  local_date    TEXT NOT NULL,
  title         TEXT NOT NULL CHECK(length(trim(title)) BETWEEN 1 AND 80),
  start_time    TEXT CHECK(start_time IS NULL OR start_time GLOB '[0-2][0-9]:[0-5][0-9]'),
  end_time      TEXT CHECK(end_time IS NULL OR end_time GLOB '[0-2][0-9]:[0-5][0-9]'),
  note          TEXT CHECK(note IS NULL OR length(note) <= 1000),
  guide_key     TEXT CHECK(guide_key IS NULL OR guide_key IN ('push','pull','legs')),
  version       INTEGER NOT NULL DEFAULT 1,
  created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  CHECK(end_time IS NULL OR start_time IS NOT NULL),
  CHECK(end_time IS NULL OR end_time > start_time)
);
CREATE INDEX idx_cp_uid_date ON calendar_plans(uid, local_date);

-- =========================================================
-- Daily step totals (manual override)
-- =========================================================
CREATE TABLE daily_step_totals (
  uid           TEXT NOT NULL REFERENCES users(uid),
  local_date    TEXT NOT NULL,
  steps         INTEGER NOT NULL CHECK(steps BETWEEN 0 AND 999999),
  version       INTEGER NOT NULL DEFAULT 1,
  created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  updated_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  PRIMARY KEY (uid, local_date)
);

-- =========================================================
-- Idempotency keys (POST deduplication)
-- =========================================================
CREATE TABLE idempotency_keys (
  key           TEXT PRIMARY KEY,
  uid           TEXT NOT NULL,
  resource      TEXT NOT NULL,
  resource_id   TEXT NOT NULL,
  created_at    TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
```

---

## 4. API Endpoints

Base: `/api/v1` — All private routes require verified Firebase ID token in `Authorization: Bearer <token>`.

| Route | Method | Request body / params | Response |
|---|---|---|---|
| `/me` | `GET` | — | `UserProfile` or 404 |
| `/me` | `PUT` | `{displayName, calendarTimeZone}` | `UserProfile` |
| `/exercises` | `GET` | `?q=&muscle=&context=&equipment=&cursor=` | `{items[], nextCursor}` |
| `/exercises/:id` | `GET` | — | `Exercise` |
| `/guides` | `GET` | — | `Guide[]` |
| `/workout-sessions` | `GET` | `?from=&to=&muscle=&cursor=` | `{items[], nextCursor}` |
| `/workout-sessions` | `POST` | `WorkoutSession` JSON (PRD §7.2) | 201 + saved object |
| `/workout-sessions/:id` | `GET` | — | `WorkoutSession` with exercises/sets |
| `/workout-sessions/:id` | `PATCH` | Partial fields; `exercises` replaces all | 200 + updated object |
| `/workout-sessions/:id` | `DELETE` | `If-Match` header | 204 |
| `/activities` | `GET` | `?from=&to=&kind=&cursor=` | `{items[], nextCursor}` |
| `/activities` | `POST` | `ActivityLog` JSON | 201 |
| `/activities/:id` | `GET` | — | `ActivityLog` |
| `/activities/:id` | `PATCH` | Partial fields | 200 |
| `/activities/:id` | `DELETE` | `If-Match` | 204 |
| `/journal-entries` | `GET` | `?from=&to=&cursor=` | `{items[], nextCursor}` |
| `/journal-entries` | `POST` | `JournalEntry` JSON | 201 |
| `/journal-entries/:id` | `GET` | — | `JournalEntry` |
| `/journal-entries/:id` | `PATCH` | Partial fields | 200 |
| `/journal-entries/:id` | `DELETE` | `If-Match` | 204 |
| `/calendar-plans` | `GET` | `?from=&to=&cursor=` | `{items[], nextCursor}` |
| `/calendar-plans` | `POST` | `CalendarPlan` JSON | 201 |
| `/calendar-plans/:id` | `GET` | — | `CalendarPlan` |
| `/calendar-plans/:id` | `PATCH` | Partial fields | 200 |
| `/calendar-plans/:id` | `DELETE` | `If-Match` | 204 |
| `/daily-step-totals/:date` | `GET` | — | `DailyStepTotal` or 404 |
| `/daily-step-totals/:date` | `PUT` | `{steps}` + `If-None-Match: *` or `If-Match` | 200 |
| `/daily-step-totals/:date` | `DELETE` | `If-Match` | 204 |
| `/log` | `GET` | `?date=&kind=&cursor=` | `{items[], nextCursor}` |
| `/day-summary` | `GET` | `?date=YYYY-MM-DD` | `DaySummary` (PRD §7.2) |
| `/calendar` | `GET` | `?month=YYYY-MM` | `CalendarMarkers[]` |
| `/progress` | `GET` | `?period=week\|month&anchor=YYYY-MM-DD` | `ProgressData` |

### HTTP conventions

| Status | Usage |
|---|---|
| 200 | Successful read or update |
| 201 | Successful create (POST) |
| 204 | Successful delete |
| 401 | Missing/invalid token → client refreshes once then re-login |
| 403 | Email not verified |
| 404 | Resource not found or not owned |
| 409 | Idempotency key reused with different payload |
| 412 | Version conflict (`If-Match` mismatch) |
| 422 | Validation error — `{error: {code, fields}}` |
| 429 | Rate limited — include `Retry-After` |

### Headers

- `Idempotency-Key: <uuid>` on every POST (per-attempt, per-account).
- `If-Match: "<version>"` on PATCH/DELETE.
- `If-None-Match: *` on PUT for new daily step total.
- `ETag: "<version>"` on every detail response.

---

## 5. State Management (GetX)

### 5.1 Controller Hierarchy

```
permanent (app-lifetime)
├── AuthController          → session, token, uid, emailVerified
└── ThemeController         → ThemeMode.obs, persist SharedPreferences

route-bound (tab-lifetime)
├── TodayController         → DaySummary, plans for today, streak
├── LogController           → paginated list, filters (date, kind), cursor
├── ProgressController      → period, anchor, muscleSetMap, chartSeries
└── JournalController       → month, selectedDate, markers, agenda

route-bound (page-lifetime)
├── CatalogController       → query, muscleFilter, equipmentFilter, results
├── WorkoutEditorController → draft session: title, date, exercises[], sets[]
├── ActivityEditorController→ draft run/walk fields
├── PlanController          → plan CRUD
└── StepController          → daily total, source display
```

### 5.2 Rules

1. **Observable state** — Every piece of UI-visible state uses `.obs`. Widgets rebuild with `Obx(() => ...)`.
2. **No setState for data** — `setState()` is allowed *only* for local visual ephemera (focus, animation). All data flows through controllers.
3. **Controller lifecycle** — Permanent controllers are `Get.put(permanent: true)` in `main.dart`. Tab controllers use `Get.lazyPut` with `fenix: true`. Editor controllers bind/unbind with their route via `GetPage(binding:)`.
4. **Draft preservation** — `WorkoutEditorController` and `ActivityEditorController` survive theme changes within the same route. They are disposed only on route pop.
5. **Refresh cascade** — After a successful mutation, the responsible controller calls `_notifyDependents(type, id, oldDate, newDate)` which triggers targeted reloads on `TodayController`, `LogController`, `ProgressController`, `JournalController` as needed. No global reload.
6. **Error state** — Every controller exposes `loading` (RxBool), `failure` (Rxn<String>), and handles `ApiException` with field-level errors for forms.
7. **Pagination** — `LogController` holds a `nextCursor` and appends pages. Reaching the end sets cursor to null.

### 5.3 Data Flow

```mermaid
flowchart LR
  UI["Obx Widget"] -->|reads| C["Controller .obs"]
  C -->|calls| R["Repository"]
  R -->|HTTP| A["ApiClient"]
  A -->|Bearer token| S["Node.js API"]
  S -->|query| DB["SQLite"]
  A -->|response| R
  R -->|model| C
  C -->|notifies| UI
```

### 5.4 Auth Flow

```mermaid
flowchart TD
  Start["App launch"] --> CheckToken{"Saved session?"}
  CheckToken -->|No| Login["LoginPage"]
  CheckToken -->|Yes| Refresh["Refresh ID token"]
  Refresh -->|OK + verified| Home["AppShell (Hari ini)"]
  Refresh -->|OK + unverified| Verify["VerifyPage"]
  Refresh -->|Fail| Login
  Login -->|success| VerifyCheck{"emailVerified?"}
  VerifyCheck -->|Yes| Home
  VerifyCheck -->|No| Verify
  Verify -->|"Saya sudah verifikasi"| ReloadUser["Reload Firebase user"]
  ReloadUser -->|verified| Home
  ReloadUser -->|not yet| Verify
```

---

## 6. Model Cheat Sheet

| Dart model | Key fields | `fromJson` / `toJson` |
|---|---|---|
| `UserProfile` | uid, displayName, email, emailVerified, calendarTimeZone | Server omits password. `toJson` sends only displayName + tz. |
| `Exercise` | id, name, aliases, primaryMuscleId, secondaryMuscleIds, equipmentIds, contexts, level, cues | Read-only. No `toJson`. |
| `WorkoutSession` | id?, localDate, title, durationMin?, note?, exercises: `List<WorkoutExercise>`, version? | Nested `WorkoutExercise` → `WorkoutSet`. |
| `WorkoutExercise` | exerciseId, nameAtLog, primaryMuscleIdAtLog, sets: `List<WorkoutSet>` | Historical snapshot of catalog data. |
| `WorkoutSet` | done, reps?, loadGrams? | `loadGrams` null for bodyweight exercises. |
| `ActivityLog` | id?, kind, localDate, durationMin?, distanceM?, steps?, note?, version? | `distanceM` stored as meters; display as km. |
| `JournalEntry` | id?, localDate, title?, body, version? | body 1–5000 chars. |
| `CalendarPlan` | id?, localDate, title, startTime?, endTime?, note?, guideKey?, version? | Times are `HH:mm` strings or null. |
| `DailyStepTotal` | localDate, steps, version? | steps 0–999999. |
| `StepSummary` | localDate, value?, source | source: `manual_day` / `sessions` / `none`. |
| `DaySummary` | localDate, activityCount, latestActivity?, stepSummary, streak | streak: count, firstDate?, lastDate?. |

---

## 7. Key Architectural Decisions

| Decision | Rationale (PRD/desain reference) |
|---|---|
| SQLite (file-based) for API demo | PRD §7 — "SQLite persisten untuk API demo" |
| Firebase Auth email+password only | PRD §2 — Google Sign-In deferred to v2 |
| Dates as `YYYY-MM-DD` strings, not DateTime | PRD §5.3 — calendar dates are zone-independent |
| `distanceM` integer (meters), `loadGrams` integer | PRD §5.2 — "disimpan sebagai meter bulat / gram bulat" |
| One primary muscle per exercise | PRD §5.1 — "tepat satu otot utama" for aggregation |
| `nameAtLog` + `primaryMuscleIdAtLog` snapshot | PRD §7.1 — historical data immune to catalog edits |
| Idempotency-Key on POST | PRD §7.3 — prevent duplicate creation |
| ETag / If-Match for optimistic concurrency | PRD §7.3 — handle simultaneous edits |
| Week = Mon–Sun | PRD §5.3 — "Minggu berjalan Senin sampai Minggu" |
| 10 muscle groups, fixed IDs | PRD §5.1 — `chest` through `calves` |

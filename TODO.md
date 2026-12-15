# Reyncana | Build TODO

**Sumber:** [PRD.md](./PRD.md) · [Architecture.md](./Architecture.md) · [desain.md](./desain.md)

Setiap milestone menghasilkan sesuatu yang bisa dijalankan dan didemonstrasikan.
Centang `[x]` setelah task selesai. Jangan lompat milestone — setiap milestone
bergantung pada yang sebelumnya.

---

## Milestone 1 — Project Foundation & Theme System (`openGym` UI/UX)

> **Hasil:** App berjalan, menampilkan shell navigasi bergaya `openGym` (bilah bawah kaca buram + tombol `+` terangkat di tengah), tema gelap/terang + 8 aksen warna berfungsi, komponen UI dasar siap, belum ada data.

**PRD:** R15 · **Desain:** §2.1, §2.2, §3 · **Arch:** §1 (core/), §5.1

- [x] **1.1** Buat folder structure sesuai Architecture.md §1 (`lib/app/`, `lib/core/`, `lib/data/`, `lib/controllers/`, `lib/ui/`, `assets/body/`)
- [x] **1.2** Siapkan aset & parser geometri anatomi `openGym` (MIT MuscleMap `body_paths.dart` + SVG referensi di `assets/body/`) dan tambahkan konfigurasi `assets/` ke `pubspec.yaml`
- [x] **1.3** Implementasi design tokens `openGym` di `core/theme/`:
  - `app_colors.dart` — neutral surface ramp (Dark `#000000`/`#1C1C1E`/`#2C2C2E`, Light `#F2F2F7`/`#FFFFFF`/`#ECECEF`), status colors, dan 8 `AccentPalette` (`lime` default, `sky`, `orange`, `violet`, `pink`, `red`, `teal`, `gold`)
  - `app_typography.dart` — skala tipografi terkendali (w700/w600/w500/w400) + `tabularFigures()`
  - `app_spacing.dart` — spacing scale (xs=4..xl=32), radius (8/12/14/16/22), hairline `0.5 dp`, durasi gerak 140–220 ms
  - `muscle_map_theme.dart` — `ThemeExtension` untuk token peta otot, skala intensitas `l0..l4`, heatmap, dan grafik
  - `app_theme.dart` — `reyncanaTheme(Brightness, AccentPalette)` → `ThemeData`
- [x] **1.4** Implementasi `ThemeController` (permanent) — `themeMode.obs`, `accentKey.obs`, `bodyDiagram.obs`, `restSec.obs`, persist ke SharedPreferences, baca sebelum frame pertama
- [x] **1.5** Implementasi `lib/app/routes.dart` — semua named route constants dari Architecture.md §2
- [x] **1.6** Implementasi `lib/core/constants/` — `muscle_ids.dart` (10 IDs + mapping 18 slug MuscleMap), `equipment.dart`, `api_config.dart`
- [x] **1.7** Implementasi `lib/core/utils/` — `date_utils.dart`, `number_format.dart` (locale Indonesia), `svg_path_parser.dart`, `validators.dart`
- [x] **1.8** Implementasi `lib/core/errors/api_exception.dart` — typed error with field map
- [x] **1.9** Implementasi komponen UI primitif `openGym`: `inset_section.dart` (Section + Row ber-hairline), `segmented_pill.dart` (sliding thumb), `stepper_field.dart` (`-` input `+`), dan `body_map.dart` (CustomPainter Pria/Wanita)
- [x] **1.10** Implementasi `app_shell.dart` — Scaffold + frosted bottom bar bergaya `openGym` (Hari ini · Log · [+] · Progres · Jurnal), tombol tambah melingkar terangkat `54 dp` + `add_panel.dart` bottom sheet 5 aksi
- [x] **1.11** Implementasi `app_header.dart` — wordmark/judul besar, pil streak, tombol tema cepat, avatar inisial
- [x] **1.12** Buat 4 halaman placeholder responsif (`TodayPage`, `LogPage`, `ProgressPage`, `JournalPage`) + stub `AuthController` untuk Milestone 1
- [x] **1.13** Update `main.dart` — `GetMaterialApp`, theme binding, route config, locale `id_ID`, dan `test/milestone1_test.dart`
- [x] **1.14** Verifikasi: `flutter analyze` bersih, `flutter test` lulus; tema toggle, 4 tab, dan bottom sheet Tambah berfungsi

---

## Milestone 2 — Auth & Profile (Firebase)

> **Hasil:** User bisa daftar, verifikasi email, masuk, edit nama, keluar.
> User yang belum login di-redirect ke halaman masuk.

**PRD:** R01, R02 · **Desain:** §L01 · **Arch:** §5.4 (auth flow)

- [ ] **2.0** Tambah `firebase_core` dan `firebase_auth` ke `pubspec.yaml`; configure Firebase project (`google-services.json` / Auth Emulator) di `android/`
- [ ] **2.1** Implementasi `auth_provider.dart` — Firebase Auth wrapper: signIn, signUp, sendVerification, sendPasswordReset, signOut, getIdToken, reloadUser
- [ ] **2.2** Implementasi `UserProfile` model — fromJson/toJson, uid, displayName, email, emailVerified, calendarTimeZone
- [ ] **2.3** Implementasi `AuthController` (permanent) — session state, auto-refresh token, emailVerified check, uid observable
- [ ] **2.4** Implementasi `auth_guard.dart` — middleware: redirect `/login` jika belum auth, redirect `/verify` jika belum verified
- [ ] **2.5** Implementasi `login_page.dart` — email + password fields, keyboard email, show/hide password, "Sedang masuk…" loading, error display
- [ ] **2.6** Implementasi `register_page.dart` — nama + email + password, syarat 8 karakter terlihat, "Membuat akun…" loading
- [ ] **2.7** Implementasi `verify_page.dart` — tampilkan alamat, "Saya sudah verifikasi", "Kirim ulang", "Gunakan akun lain"
- [ ] **2.8** Implementasi `forgot_password_page.dart` — form email, pesan sukses generik tanpa ungkap daftar akun
- [ ] **2.9** Implementasi `profile_page.dart` — desain inset-grouped ala `openGym` Settings: inisial + nama, email + status, edit nama, zona kalender (read-only), pilihan Tampilan (`SegmentedPill` Ikuti sistem/Terang/Gelap + 8 swatch warna aksen + diagram tubuh Pria/Wanita + durasi timer jeda), Keluar
- [ ] **2.10** Verifikasi: T01 — daftar, buka tautan verifikasi, edit nama, keluar, masuk akun B, data A tidak terlihat

---

## Milestone 3 — Server Foundation & Exercise Catalog

> **Hasil:** Server Node.js berjalan, SQLite schema terpasang, Firebase token verification
> aktif, catalog exercises bisa di-GET, panduan tersedia.

**PRD:** R04, R05, R06 · **Arch:** §3 (schema), §4 (endpoints)

- [ ] **3.1** Install `better-sqlite3` dan `firebase-admin` di `server/`
- [ ] **3.2** Refactor `server.mjs` — router system dengan route files, `/api/v1` prefix
- [ ] **3.3** Buat `server/db/schema.sql` — semua tabel dari Architecture.md §3
- [ ] **3.4** Buat `server/db/seed.sql` — 10+ exercise catalog entries (PRD §5.1 table), 3 guides (push/pull/legs)
- [ ] **3.5** Implementasi DB initialization — auto-run schema.sql & seed.sql on first start
- [ ] **3.6** Implementasi `middleware/auth.mjs` — verify Firebase ID token, extract uid, check email_verified
- [ ] **3.7** Implementasi `routes/me.mjs` — GET (profile / 404), PUT (create/update profile with displayName + tz)
- [ ] **3.8** Implementasi `routes/exercises.mjs` — GET collection (q, muscle, context, equipment, cursor), GET detail
- [ ] **3.9** Implementasi `routes/guides.mjs` — GET all guides with exercise_ids
- [ ] **3.10** Verifikasi: curl test — GET /exercises?muscle=chest&context=home returns Push-up lutut; auth required

---

## Milestone 4 — Catalog & Exercise Detail (Flutter)

> **Hasil:** User bisa buka Katalog dari Log, cari gerakan, filter otot/alat,
> baca detail dengan peta otot utama/pendukung.

**PRD:** R04, R05 · **Desain:** §L04 · **Arch:** §5.1 (CatalogController)

- [ ] **4.1** Implementasi `api_client.dart` — HTTP client: bearer token from AuthController, timeouts, error parsing (422 → field map), 401 → refresh once
- [ ] **4.2** Implementasi `Exercise` dan `Guide` models — fromJson
- [ ] **4.3** Implementasi `exercise_repository.dart` — search, getById, list by filter
- [ ] **4.4** Implementasi `CatalogController` — query.obs, muscleFilter.obs, equipmentFilter.obs, results.obs, loading/failure, debounce 250ms
- [ ] **4.5** Implementasi `catalog_page.dart` — search bar, "Pilih otot" button, environment filter, equipment sub-filter, result count, result list
- [ ] **4.6** Implementasi `muscle_picker.dart` — panel with Map mode (front/back silhouette) & List mode, single group selection, "Pilih [nama]" button
- [ ] **4.7** Buat SVG assets `body_front.svg` dan `body_back.svg` — silhouette with tappable region IDs per 10 muscle groups
- [ ] **4.8** Implementasi `exercise_detail_page.dart` — nama, alat, level, peta otot (utama/pendukung dengan legenda), 2–4 cues, "Tambah ke latihan" button
- [ ] **4.9** Implementasi `guide_page.dart` — tab Push/Pull/Legs, daftar gerakan, "Jadwalkan" dan "Gunakan gerakan"
- [ ] **4.10** Hubungkan akses katalog dari `log_page.dart` — link "Katalog gerakan" dan "Panduan mingguan"
- [ ] **4.11** Verifikasi: T02 — Dada + Tanpa alat → Push-up lutut; hapus filter memulihkan; kembali dari detail mempertahankan filter

---

## Milestone 5 — Workout Session CRUD (Full Vertical Slice)

> **Hasil:** User bisa buat sesi latihan dari katalog, isi set, centang,
> simpan, baca detail di Log, edit, hapus. Satu alur lengkap end-to-end.

**PRD:** R07, R09 · **Desain:** §L05, §L03 · **Arch:** §3, §4

### Server
- [ ] **5.1** Implementasi `routes/workout_sessions.mjs` — POST (with Idempotency-Key, transactional insert session+exercises+sets), GET collection (from, to, muscle, cursor, pagination 20), GET detail, PATCH (If-Match, version bump, replace exercises array), DELETE (If-Match)
- [ ] **5.2** Implementasi idempotency_keys table logic — check key before insert, return existing on match, 409 on mismatch

### Flutter models & data
- [ ] **5.3** Implementasi `WorkoutSession`, `WorkoutExercise`, `WorkoutSet` models — fromJson/toJson with nested structure
- [ ] **5.4** Implementasi `workout_repository.dart` — create, getById, list (paginated), update, delete with proper headers

### Flutter controllers
- [ ] **5.5** Implementasi `WorkoutEditorController` — draft management: addExercise (dari katalog), addSet, removeSet, toggleDone, updateReps, updateLoad, save (with Idempotency-Key), edit mode (load existing)
- [ ] **5.6** Implementasi `LogController` — load paginated list, filter by date/kind, refresh after mutation

### Flutter UI
- [ ] **5.7** Implementasi `workout_editor_page.dart` — header ala `openGym` (`×` tutup, judul + waktu berjalan & `done/total set`, `✓` simpan), progress bar tipis, kartu gerakan dengan tag otot/alat/Terbaik + `"Terakhir kali"`, `Tambah gerakan` → catalog
- [ ] **5.8** Implementasi `set_row.dart` & `rest_timer_bar.dart` — nomor set lingkaran, stepper beban (kg, tersembunyi untuk tanpa alat) & repetisi, centang lingkaran `30 dp`, dan timer jeda mengambang (`-15d`, `+15d`, `Lewati`) otomatis saat set dicentang
- [ ] **5.9** Implementasi `workout_detail_page.dart` — read-only view: date, name, duration, all exercises/sets with done/undone distinction, Edit button, Delete with confirm
- [ ] **5.10** Implementasi `log_page.dart` — grouped by date, filter chips (Semua/Latihan/Lari/Jalan), date picker, tap → detail
- [ ] **5.11** Implementasi `add_panel.dart` — bottom sheet with 5 rows (Catat latihan, Catat lari, Catat jalan, Tulis jurnal, Tambah rencana), date context, close behavior
- [ ] **5.12** Wire `unsaved_changes_dialog.dart` — "Lanjut mengisi" / "Buang perubahan" on back with dirty editor
- [ ] **5.13** Verifikasi: T03 — POST Push A, GET dari Log, PATCH centang, DELETE, buka ulang. Semua operation via API.

---

## Milestone 6 — Run & Walk Activities + Step Totals

> **Hasil:** User bisa catat lari & jalan, lihat di Log, isi total langkah
> harian, lihat sumber angka.

**PRD:** R08, R10 · **Desain:** §L06 · **Arch:** §3, §4

### Server
- [ ] **6.1** Implementasi `routes/activities.mjs` — CRUD run/walk, validation parity (run: distance required; walk: steps required), from/to/kind filters
- [ ] **6.2** Implementasi `routes/daily_step_totals.mjs` — GET (404 if none), PUT (If-None-Match/If-Match), DELETE (If-Match)

### Flutter
- [ ] **6.3** Implementasi `ActivityLog` model — fromJson/toJson, distanceM ↔ km conversion, kind enum
- [ ] **6.4** Implementasi `DailyStepTotal` dan `StepSummary` models
- [ ] **6.5** Implementasi `activity_repository.dart` dan `step_repository.dart`
- [ ] **6.6** Implementasi `ActivityEditorController` — draft for run vs walk, field validation, save
- [ ] **6.7** Implementasi `StepController` — load daily total, determine source (manual_day / sessions / none), save/delete total
- [ ] **6.8** Implementasi `run_editor_page.dart` — date, distance (km), duration (min), steps (optional), note; contoh "2,4"
- [ ] **6.9** Implementasi `walk_editor_page.dart` — date, steps (required), duration (optional), distance (optional), note
- [ ] **6.10** Implementasi `activity_detail_page.dart` — kind-specific display, Edit, Delete with confirm
- [ ] **6.11** Update `LogController` — include activities in list, filter by kind
- [ ] **6.12** Verifikasi: T04 — lari jarak 0 ditolak, 2,4 km OK; jalan 2.300 OK tanpa durasi. T05 — total manual 6.400, ubah ke 0, hapus → sumber kembali ke sesi

---

## Milestone 7 — Hari ini (Today Page)

> **Hasil:** Tab Hari ini menampilkan agenda, aktivitas hari ini, langkah
> beserta sumber, dan akses panduan.

**PRD:** R03, R12 · **Desain:** §L02 · **Arch:** §4 (/day-summary, /calendar-plans)

### Server
- [ ] **7.1** Implementasi `routes/day_summary.mjs` — activityCount, latestActivity, stepSummary (priority: manual > sessions > none), streak calculation
- [ ] **7.2** Implementasi streak logic — set tanggal unik dari workout_sessions + activities, hitung mundur dari hari ini/kemarin

### Flutter
- [ ] **7.3** Implementasi `DaySummary` model — fromJson
- [ ] **7.4** Implementasi `day_summary_repository.dart`
- [ ] **7.5** Implementasi `TodayController` — load day summary, plans for today, streak
- [ ] **7.6** Implementasi `today_page.dart`:
  - Header: hari dan tanggal lengkap
  - Agenda: rencana berikutnya, "Lihat semua" → Jurnal tab
  - Aktivitas: jumlah + aktivitas terakhir, tap → Log bertanggal
  - Langkah: angka + sumber, tap → detail sumber
  - Panduan: link Push/Pull/Legs
- [ ] **7.7** Wire streak di `app_header.dart` — angka tap-able, buka tanggal aktif
- [ ] **7.8** Verifikasi: R03 — data acuan Kamis 26 Nov: 2 aktivitas, 1 rencana 18.30, 900 langkah dari sesi

---

## Milestone 8 — Journal & Calendar Plans

> **Hasil:** User bisa tulis jurnal, buat rencana (dengan/tanpa jam), kalender
> menampilkan penanda, agenda per tanggal. Pindah tanggal berfungsi.

**PRD:** R13, R14 · **Desain:** §L08, §L09 · **Arch:** §3, §4

### Server
- [ ] **8.1** Implementasi `routes/journal_entries.mjs` — CRUD, from/to filter, body 1–5000, title optional
- [ ] **8.2** Implementasi `routes/calendar_plans.mjs` — CRUD, time validation (endTime > startTime), guideKey optional
- [ ] **8.3** Implementasi `routes/calendar.mjs` — GET ?month=YYYY-MM → [{localDate, journalCount, planCount}]

### Flutter
- [ ] **8.4** Implementasi `JournalEntry` dan `CalendarPlan` models — fromJson/toJson
- [ ] **8.5** Implementasi `CalendarMarkers` model
- [ ] **8.6** Implementasi `journal_repository.dart`, `plan_repository.dart`, `calendar_repository.dart`
- [ ] **8.7** Implementasi `JournalController` — month navigation, selectedDate, markers, agenda loading (plans by time, then no-time, then journals)
- [ ] **8.8** Implementasi `PlanController` — CRUD, guide key linking
- [ ] **8.9** Implementasi `journal_page.dart`:
  - Calendar grid (Mon–Sun), hari ini garis keliling, terpilih bidang terisi
  - Penanda: titik untuk jurnal, garis untuk rencana
  - Legenda bernama
  - Agenda di bawah kalender
  - Fallback "Daftar tanggal" jika lebar < 336 dp
- [ ] **8.10** Implementasi `calendar_grid.dart` — month header, prev/next, "Kembali ke hari ini", day number selection, accessibility labels
- [ ] **8.11** Implementasi `journal_editor_page.dart` — date, title optional, body multiline, char counter at 250 remaining, validation
- [ ] **8.12** Implementasi `journal_detail_page.dart` — full text with paragraphs, Edit, Delete with confirm
- [ ] **8.13** Implementasi `plan_editor_page.dart` — nama, tanggal, toggle "Tambahkan jam" (HH:mm start, optional end), guide link, validation (end > start)
- [ ] **8.14** Implementasi `plan_detail_page.dart` — scheduled/no-time display, Edit, Delete with confirm
- [ ] **8.15** Wire `add_panel.dart` — "Tulis jurnal" dan "Tambah rencana" actions with date context
- [ ] **8.16** Implementasi pergantian bulan — retain day number, handle shorter months (31 Jan → 28 Feb)
- [ ] **8.17** Verifikasi: T07 — jurnal tanpa judul, pindah lintas bulan, hapus. T08 — rencana jam, validasi, jadwalkan dari panduan

---

## Milestone 9 — Progress Page (Map, Charts, Drill-down)

> **Hasil:** Tab Progres menampilkan area terlatih (body map), grafik metrik,
> rincian per otot ke sesi sumber. Semua angka cocok data acuan PRD §6.

**PRD:** R11, R12 · **Desain:** §L07 · **Arch:** §4 (/progress)

### Server
- [ ] **9.1** Implementasi `routes/progress.mjs` — period=week|month, anchor date, compute: dateRange, totalSessions, totalDurationMin, totalSteps, daysWithData, dailySeries[], muscleSetMap (sum completed sets by primaryMuscleIdAtLog)
- [ ] **9.2** Implementasi `routes/log.mjs` — GET combined feed (workout summaries + activities), date/kind/cursor filters

### Flutter
- [ ] **9.3** Implementasi `ProgressData` model — fromJson
- [ ] **9.4** Implementasi `progress_repository.dart` dan `log_repository.dart`
- [ ] **9.5** Implementasi `ProgressController` — period (week/month), anchor date, navigation (prev/next, "Kembali ke periode ini"), muscleSetMap, chartSeries, metric selector (Sesi/Durasi/Langkah)
- [ ] **9.6** Implementasi `body_map.dart` & `activity_heatmap.dart`:
  - Front + back silhouettes Pria/Wanita dari MIT MuscleMap (`body_paths.dart`, toggle on < 300 dp)
  - 3-level coloring + skala intensitas: setNone (0), setLow (1–2), setHigh (3+)
  - Tap region → show muscle name + set count + contributing sessions; tampilkan cip otot belum terlatih
  - Legend "0 set", "1–2 set", "3+ set" + 52-week GitHub-style `ActivityHeatmap` (tap hari → Log)
- [ ] **9.7** Implementasi `muscle_detail_panel.dart` — "[Otot] · N set selesai", list of sessions (name, date, set count), tap → workout detail, back restores panel
- [ ] **9.8** Implementasi `metric_chart.dart`:
  - Week mode: 7 date bars; Month mode: 5 groups (1–7, 8–14, 15–21, 22–28, 29–end)
  - Tap bar → detail per date
  - Duration: "4 dari 5 aktivitas memiliki durasi"
  - Steps: "2 hari memiliki data"
  - Y axis from 0, unit visible, no future dots
- [ ] **9.9** Implementasi `progress_page.dart` — compose: period selector, body map panel, muscle list (sorted by sets desc), metric chart
- [ ] **9.10** Handle empty states: "Belum ada set latihan pada periode ini", "Belum ada aktivitas pada periode ini"
- [ ] **9.11** Verifikasi: T06 — data acuan minggu 23–29 Nov → 2 sesi, 92 min, 7.300 langkah, dada 2 set, paha depan 3 set, streak 4. Hapus lari Selasa → 74 min, streak 2.

---

## Milestone 10 — Loading, Error & Edge Case Polish

> **Hasil:** Semua state (loading, error, empty, conflict, session expired)
> tertangani dengan benar. Idempotency dan version conflict bekerja.

**PRD:** R16 · **Desain:** §5

- [ ] **10.1** Implementasi `loading_indicator.dart` — placeholder matching content shape, labeled "Memuat…"
- [ ] **10.2** Implementasi `error_banner.dart` — "Riwayat belum bisa dimuat" + Coba lagi; "Menampilkan data terakhir, diperbarui [waktu]" + Coba lagi
- [ ] **10.3** Implementasi `empty_state.dart` — message mentioning object + range + one action
- [ ] **10.4** Wire loading/error/empty on EVERY data-fetching page (Today, Log, Catalog, Progress, Journal)
- [ ] **10.5** Implementasi button locking — "Menyimpan…" state on all save buttons, block re-tap
- [ ] **10.6** Implementasi 422 field-level error display — message below field, focus first error, preserve other inputs
- [ ] **10.7** Implementasi 412 conflict handling — "Catatan ini sudah diubah", show latest vs draft, option to reload
- [ ] **10.8** Implementasi 401 auto-refresh — try refresh token once, then redirect to login; preserve draft in memory
- [ ] **10.9** Implementasi POST retry with same Idempotency-Key — "Penyimpanan belum terkonfirmasi" → "Periksa dan coba lagi"
- [ ] **10.10** Verifikasi: T10 — putus jaringan baca/simpan, resend POST idempotent. T11 — dual-client conflict resolved.

---

## Milestone 11 — Refresh Cascade & Cross-Feature Integration

> **Hasil:** Satu perubahan data tercermin di semua layar terkait.
> Semua alur lintas-fitur berfungsi (katalog → editor → Log → Progres).

**PRD:** §3 (jalur utama), §7 (penyegaran) · **Arch:** §5.2 rule 5

- [ ] **11.1** Implementasi `_notifyDependents(type, id, oldDate, newDate)` — targeted refresh on mutation
- [ ] **11.2** Wire: edit sesi → update Log + Hari ini + Progres (jika rentang terkait)
- [ ] **11.3** Wire: edit jurnal/rencana → update calendar markers + agenda pada tanggal lama & baru
- [ ] **11.4** Wire: hapus aktivitas → recalculate streak di header
- [ ] **11.5** Wire: set total langkah manual → update stepSummary di Hari ini dan Progres
- [ ] **11.6** Wire: katalog → tambah ke editor yang sudah terbuka (fokus ke gerakan baru atau existing)
- [ ] **11.7** Wire: panduan → "Gunakan gerakan" menyalin ke editor draf (hanya gerakan yang belum ada)
- [ ] **11.8** Wire: panduan → "Jadwalkan" membuka plan editor dengan nama dan tanggal
- [ ] **11.9** Verifikasi: data acuan PRD §6 — semua angka cocok di Today, Log, Progress, Journal secara bersamaan

---

## Milestone 12 — Accessibility, Responsiveness & Demo Prep

> **Hasil:** App lulus checklist desain.md §6.1. Siap demo UAS 7–9 menit.

**PRD:** R15, §8 · **Desain:** §6, §6.1

- [ ] **12.1** Tambah `Semantics` label pada: semua ikon, body map regions, chart bars/points, calendar markers
- [ ] **12.2** Focus management: panel open → focus title; panel close → restore trigger focus
- [ ] **12.3** Test pada 320 dp, 360 dp, 412 dp, 600 dp — layout tidak terpotong, daftar tanggal menggantikan grid pada < 336 dp
- [ ] **12.4** Test font scale 200% — semua tindakan terjangkau, label tidak terpotong
- [ ] **12.5** Test TalkBack — alur pilih otot, isi set, baca grafik, baca kalender
- [ ] **12.6** Test landscape mode — editor dan kalender bisa di-scroll, keyboard inset benar
- [ ] **12.7** Respect `MediaQuery.disableAnimations` — gunakan pergantian langsung
- [ ] **12.8** Periksa kontras: semua teks ≥ 4.5:1, kontrol aktif ≥ 3:1 (kedua tema)
- [ ] **12.9** Siapkan akun demo terpisah + data acuan PRD §6 (jangan pakai akun yang akan dihapus saat demo)
- [ ] **12.10** Jalankan naskah demo PRD §8.2 end-to-end, pastikan < 9 menit
- [ ] **12.11** Jalankan semua checklist desain.md §6.1: peta ditelusuri, nol vs kosong, keterbacaan tema, pengisian satu tangan, layar kecil, ketahanan konteks, kepadatan isi
- [ ] **12.12** Screenshot semua layar utama (kedua tema) untuk BAB II–IV laporan
- [ ] **12.13** Verifikasi: T09 (tema saat edit) + T12 (TalkBack full flow) lulus

---

## Milestone Summary → PRD Test Coverage

| Milestone | PRD Tests Covered | Requirements |
|---|---|---|
| M1  | — | R15 (theme) |
| M2  | T01 | R01, R02 |
| M3  | — (server infra) | R04, R05, R06 |
| M4  | T02 | R04, R05 |
| M5  | T03 | R07, R09 |
| M6  | T04, T05 | R08, R10 |
| M7  | — | R03, R12 |
| M8  | T07, T08 | R06, R13, R14 |
| M9  | T06 | R11, R12 |
| M10 | T10, T11 | R16 |
| M11 | — (integration) | R03, R09, R11 |
| M12 | T09, T12 | R15, accessibility |

> **Catatan:** T01–T12 adalah test scenarios dari PRD §8. R01–R16 adalah
> functional requirements dari PRD §4.

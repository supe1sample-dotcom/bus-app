# SafeRide School Bus Tracking System — Bus App (Phase 1)

A production-structured Flutter frontend for bus conductors and drivers to manage **Pickup** and **Drop** school bus trips, record stop-grouped student attendance with instant multi-step **Undo**, persist local data across app restarts, and inspect unsynchronised offline actions with individual retry support.

> **Phase 1 Scope:** Frontend only with local dummy data and on-device persistence (`SharedPreferences`). No backend server, SQL database, or live GPS/API calls are included yet.

---

## Demo Login Credentials (Local Phase 1 Only)

- **Staff ID:** `STF-104` *(or mobile `9876543210`)*
- **Password:** `bus1234` *(masked by default; tap the eye icon to reveal or use **Fill Demo Credentials**)*

---

## Implemented Features

1. **Separated Demo Authentication & Secure Logout**:
   - `AuthRepository` interface isolates `DemoAuthRepository` from future Phase 4 server authentication.
   - Password hidden by default, inline validation, loading state, and Logout confirmation that clears sensitive session data.
2. **Dashboard & Trip Lifecycle (`Pickup` & `Drop`)**:
   - Starts in an active **Running** morning `Pickup` trip on `BUS-04` with mixed student statuses (`Boarded`, `Deboarded`, `Absent`, `Pending`).
   - Persistent active-trip banner visible across all 4 bottom navigation tabs showing the Parent App blue trip-direction badge, elapsed time, pending count, and unsynchronised action badge.
   - **End Trip Safety**: Blocks ending a trip while any attendance action is processing; shows a confirmation dialog summarizing counts and explicitly warning about pending students (without auto-marking them absent); locks completed trips.
   - **Start Trip**: Lets staff pick `Pickup` or `Drop` direction with confirmation and blocks duplicate active trips.
3. **Stop-Wise Student Attendance & Accidental-Action Protection**:
   - **22 students** grouped across **6 ordered stops** with stop-wise student counts.
   - Pinned search (`name` / `ID`) and filters (`All`, `Pending`, `Boarded`, `Deboarded`, `Absent`).
   - Direct one-tap **Boarded** and **Deboarded** buttons, plus confirmation dialog before marking **Absent**.
   - Automatic timestamp capture, per-student last action + timestamp display, rapid double-tap debounce lock, and immediate multi-step **Undo**.
4. **Durable Local Persistence & Offline Sync Queue**:
   - Active trip state, attendance records, Undo history, trip history, settings, and pending sync actions persist across app restarts via `SharedPreferences`.
   - **Offline Sync Screen** displays connection status, unsynchronised action count, preserved original timestamps, failed items with error reasons, individual **Retry** buttons, duplicate-sync guard, and **Sync Now** (clearly labeled as simulated Phase 1 synchronization).
5. **Trip History & Settings**:
   - Filterable completed `Pickup` and `Drop` trips with detail summary sheets.
   - Staff/Driver/Conductor/Bus details, Dark Mode toggle, Notification/Sound/Vibration switches, App Version, and Logout confirmation.

---

## Project Structure

```text
lib/
  main.dart
  app/
    app.dart
    app_config.dart
    app_routes.dart
    app_scope.dart
  core/
    theme/
      app_colors.dart
      app_text_styles.dart
      app_theme.dart
    utils/
      attendance_ui_helper.dart
      date_time_helper.dart
      trip_ui_helper.dart
    widgets/
      animated_pill_switch.dart
      app_buttons.dart
      app_dropdown.dart
      app_search_field.dart
      app_state_widgets.dart
      confirmation_dialog.dart
      press_scale_card.dart
      undo_snackbar.dart
  models/
    attendance_record.dart
    bus.dart
    bus_staff.dart
    bus_stop.dart
    conductor.dart
    driver.dart
    pending_sync_action.dart
    route.dart
    student.dart
    trip.dart
  data/
    dummy_data/bus_dummy_data.dart
    local_storage/local_storage_service.dart
    repositories/auth_repository.dart
  controllers/
    attendance_controller.dart
    auth_controller.dart
    settings_controller.dart
    sync_controller.dart
    trip_controller.dart
  screens/
    login/login_screen.dart
    shell/main_shell_screen.dart
    dashboard/home_dashboard_screen.dart
    students/student_attendance_screen.dart
    sync/offline_sync_screen.dart
    trip_history/trip_history_screen.dart
    settings/settings_screen.dart
  widgets/
    attendance_action_buttons.dart
    bus_info_card.dart
    offline_indicator.dart
    persistent_active_trip_banner.dart
    status_badge.dart
    student_card.dart
    trip_summary_card.dart
test/
  bus_app_test.dart
```

---

## Setup & Run Instructions

Ensure Flutter SDK (`>= 3.4.0` Dart SDK) is installed locally, then run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

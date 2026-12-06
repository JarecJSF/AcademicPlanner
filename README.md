# AcademicPlanner

English · [Español](README.es.md)

AcademicPlanner is a native Android project for students who plan their work around a class timetable. Its first goal is to suggest a due date from the next class that will actually meet, taking holidays, cancellations and rescheduled sessions into account.

> **Early development · `0.1.0-dev` · Not ready for everyday use.** The app currently opens a sample screen. It cannot yet save a timetable or track assignments.

## What works today

The single `:app` module (`app.jarecjsf.planner`) uses Kotlin, Jetpack Compose and Material 3 to display a greeting with a system-aware light or dark theme. It runs on **Android 10 or later (API 29+)**. The project includes an [SQLite reference schema (19 academic tables and one local operations table)](schema/schema_v1.sql) and an [in-memory Python test](schema/test_schema.py). The app does not use that schema yet.

## Planned features and architecture

- Manage semesters, subjects, teachers and recurring classes. Link a task to a class or keep a manual due date. If the student selects a class already in progress, the assignment stays due until that class ends.
- Organize tasks, exams and reminders with text notes, subtasks, attachments and notifications. **Grades, scores and academic averages are out of scope; text annotations are not.**
- Add attendance records, recordings, calendar views, widgets, timetable exports and manual backups. Spanish and English are planned for the app interface.

The design keeps one Gradle module with separate UI, domain and data responsibilities: MVVM, pragmatic Clean Architecture and unidirectional data flow. **Room** for academic records, **DataStore** for preferences, **Hilt** for dependency injection and **`AcademicCalendarEngine`** for timetable rules are planned, not implemented. The MVP target is `0.4.0`.

## Privacy

The design is offline-first: no account, ads or telemetry. The verified debug manifest requests no `INTERNET` permission and disables automatic Android backup. Extraction rules exclude app data from cloud backup and device transfer; actual transfer behavior across manufacturers has not been verified. User-initiated ZIP + JSON backup through the system file picker is planned.

## Build the debug app

Open the project root in Android Studio with Android SDK 37 and JDK 25 available. On Windows, point `JAVA_HOME` to JDK 25 and use the included wrapper from the root:

```powershell
.\gradlew.bat assembleDebug
```

On macOS or Linux, use `./gradlew assembleDebug`. The APK is written to `app/build/outputs/apk/debug/app-debug.apk`. If the required dependencies are already cached, add `--offline`. See [development setup](docs/DEVELOPMENT_SETUP.md) and [testing](docs/TESTING.md).

## Documentation and contributions

The `0.1.0-dev` technical baseline is available on `main` in the public GitHub repository. Publishing the source does not make the app a stable release.

Start with the [project overview](docs/PROJECT_OVERVIEW.md), [current requirements](docs/REQUIREMENTS.md) and [roadmap](docs/ROADMAP.md). The [sanitized historical specification](docs/REQUIREMENTS_ORIGINAL.md) preserves 192 original statements. The [traceability matrix](docs/REQUIREMENTS_TRACEABILITY.md) links each to its current treatment and acceptance criterion; the [requirements change log](docs/REQUIREMENTS_CHANGELOG.md) explains later decisions. Extensions are tracked separately. For technical details, see the [architecture](docs/ARCHITECTURE.md), [database design](docs/DATABASE.md) and [decision records](docs/adr/).

Before proposing changes, read the [contribution guide](CONTRIBUTING.md) and the [project instructions](AGENTS.md).

## License

AcademicPlanner is licensed under [GPL-3.0-only](LICENSE): version 3 of the GNU General Public License only.

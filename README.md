# study_tracking_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# Best Idea Education

A smooth, friendly study planner built with Flutter. Plan tasks, stay focused with a timer, and watch your streak and progress grow.

## What's inside

- **Welcome, sign up and sign in** with animated entrances, inline validation, a password strength meter, loading states and clear error messages.
- **Home**: greeting, a learning buddy that reacts to your progress, today's plan with a progress bar and streak, and your upcoming tasks.
- **Tasks**: live search, filters (Active / Today / Overdue / Done) with counts, tasks grouped by day, swipe to delete with Undo.
- **Task editor**: title, notes, subject, date and time pickers, study time, priority. Edit or delete any task.
- **Focus timer**: 15 / 25 / 45 / 60 minute sessions. Focus time is saved to the task and to your weekly total.
- **Progress**: daily goal ring, streak, weekly chart, completed tasks by subject and badges.
- **Profile and settings**: edit your name, light / dark / system theme, daily goal, clear data, sign out.
- Everything is **saved on the device** and restored when you reopen the app.

## Run it

```bash
flutter pub get
flutter run
```

Run the tests:

```bash
flutter test
```

## Project layout

```
lib/
  main.dart            starts the app
  app.dart             MaterialApp, themes, first screen
  theme/               colours, light and dark themes
  models/              Task, Subject, FocusSession
  state/               AppState (data + saving) and AppScope
  utils/               date and time helpers
  widgets/             shared UI: buttons, fields, task tile, task editor
  pages/               the four tabs: home, tasks, progress, profile
  screens/             welcome, sign in, sign up, app shell, settings, focus timer
```

## Important: accounts are local for now

Sign up and sign in work, but accounts live **only on this device** (passwords are hashed, nothing is sent anywhere). That is fine for trying the app, not for real users.
To go live, replace `signUp`, `signIn` and `signOut` in `lib/state/app_state.dart` with Firebase Auth or Supabase. The rest of the app does not need to change.

The Google, Apple and Facebook buttons currently show a "not set up yet" message.

## Ideas for next

- Real backend and social sign-in.
- Local notifications for reminders (`flutter_local_notifications`).
- Bundle the Fredoka font in `assets/` so text looks right on the first launch even when offline (Google Fonts downloads it the first time).
- Add your own `assets/images/buddy.png` for the learning buddy. A rocket icon is shown until then.

# Task Manager

A Flutter task manager for Android and iOS. It uses Firebase Authentication (email/password) and Cloud Firestore, and is built with Clean Architecture and BLoC.

## Features

- Sign up, log in, password reset and sign out, with clear error messages (wrong password, email already in use, weak password, no network and so on).
- Create, view, edit and delete tasks. Each task has a title, description, due date and priority (low, medium, high).
- Mark a task complete or incomplete by tapping its circle.
- Swipe a task left to delete it, with Undo.
- Filter by status (all, incomplete, completed) and by priority. Search by title or description.
- Tasks are sorted by due date (earliest first) and grouped into Earlier, Today, Tomorrow, This week and Later. Overdue tasks are marked in red.
- A calendar tab that shows the tasks due on the selected day.
- Live sync and offline support through Firestore.

## Run it

The app is already connected to a Firebase project, so it runs as is:

```bash
flutter pub get
flutter run
```

## Use your own Firebase project

1. Create a project in the [Firebase console](https://console.firebase.google.com).
2. Under **Authentication > Sign-in method**, enable **Email/Password**.
3. Under **Firestore Database**, create a database, then paste the rules from [firestore.rules](firestore.rules) into the **Rules** tab and publish them.
4. Connect the app to Firebase from this folder:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   This overwrites `lib/firebase_options.dart` and `android/app/google-services.json` with your project's keys.

## Architecture

```
lib/
├── core/                  shared errors, use case base, theme, widgets, date helpers
├── features/
│   ├── auth/
│   │   ├── domain/        AppUser, AuthRepository (abstract), use cases
│   │   ├── data/          Firebase data source, UserModel, AuthRepositoryImpl
│   │   └── presentation/  AuthBloc, onboarding, sign up / login screens
│   └── tasks/
│       ├── domain/        Task, TaskFilter, TaskSection, TaskRepository, use cases
│       ├── data/          Firestore data source, TaskModel, TaskRepositoryImpl
│       └── presentation/  TasksBloc, task list, task form, calendar, widgets
├── injection_container.dart   get_it wiring
├── app.dart                   theme and auth gate
└── main.dart
```

- **Domain** is plain Dart and does not depend on Flutter or Firebase.
- **Data** turns Firebase exceptions into `Failure`s, returned as `Either<Failure, T>` (dartz).
- **Presentation** talks only to use cases through BLoCs.

Tasks are stored at `users/{uid}/tasks/{taskId}`. Filtering and sorting happen in the domain (`TaskFilter`), so no composite Firestore indexes are needed.

## Tests

```bash
flutter test
```

The tests cover filtering, sorting and grouping, `TasksBloc`, `AuthBloc` and the mapping of Firebase error codes.

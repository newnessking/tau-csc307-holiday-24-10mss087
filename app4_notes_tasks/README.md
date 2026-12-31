
# Offline Notes & Task Manager

## Student Information

- Name: Obafusi Newness
- Matric Number: 24/10MSS087
- Department: Software Engineering
- Level: 300 Level
- Institution: Thomas Adewumi University
- Course: TAU-CSC 307

## Project Description

A Flutter application for creating, organizing and managing
personal notes and tasks using local storage.

## Features

- Create, read, update and delete notes and tasks
- Automatic creation timestamps
- Mark tasks as completed or pending
- Pin important notes and tasks
- Real-time search by title and description
- Filter notes, tasks, completed and pinned items
- Dashboard with task statistics
- Persistent local storage using SharedPreferences
- Responsive Material UI interface

## Technologies Used

- Flutter
- Dart
- Material UI
- SharedPreferences
- JSON serialization
- Git and GitHub

## How to Run

1. Install the Flutter SDK.
2. Open the project directory.
3. Run `flutter pub get`.
4. Run `flutter run -d edge --web-port=8080`.

## Testing

Run the following commands:

- `flutter analyze`
- `flutter test`

Automated tests cover JSON serialization and default
note properties.

Manual testing covers CRUD operations, search, filtering,
pinning, task completion and local storage persistence.

## Screenshots

### Dashboard

![Dashboard](screenshots/dashboard.png)

### Search

![Search](screenshots/search.png)

### Completed Tasks

![Completed Tasks](screenshots/completed.png)

## Offline Storage

Notes and tasks are stored locally using SharedPreferences.
No external database or API is required for data operations.
Browser storage is specific to the browser profile and origin.


# TAU-CSC 307 Holiday Assignment

## Student Information

- Name: Obafusi Newness
- Matric Number: 24/10MSS087
- Department: Software Engineering
- Level: 300 Level
- Institution: Thomas Adewumi University

## Project Overview

This repository contains two Flutter applications
developed for the TAU-CSC 307 holiday assignment.

## App 1: Student Digital ID & Profile Card

A personalized digital student identity application.

Features:

- Student identity and academic information
- Avatar and biography
- Contact information
- Light and dark mode
- Responsive user interface

[App 1 Documentation](app1_profile_card/README.md)

![App 1 Preview](app1_profile_card/screenshots/light_mode1.png)

## App 4: Offline Notes & Task Manager

A local productivity application for managing notes
and tasks without an external database.

Features:

- Create, read, update and delete notes and tasks
- Persistent local storage
- Real-time search
- Task completion tracking
- Pin important items
- Automatic timestamps
- Dashboard and filtering

[App 4 Documentation](app4_notes_tasks/README.md)

![App 4 Preview](app4_notes_tasks/screenshots/dashboard.png)

## Technologies

- Flutter
- Dart
- Material UI
- SharedPreferences
- Git and GitHub

## Running the Applications

Navigate into either application folder and run:

    flutter pub get
    flutter run -d edge

For App 4, use a consistent port to retain browser storage:

    flutter run -d edge --web-port=8080

## Testing

Both applications passed static code analysis and
two automated tests each.

To repeat the checks, run these commands inside
each application folder:

    flutter analyze
    flutter test

## Platform Support

Both applications were tested successfully using
Microsoft Edge on Windows 11.

Android APK builds have not been tested.
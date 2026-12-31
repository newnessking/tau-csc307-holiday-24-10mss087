
# TAU-CSC 307 Holiday Assignment

## Student Information

- Name: Obafusi Newness
- Matric Number: 24/10MSS087
- Department: Software Engineering
- Level: 300 Level
- Institution: Thomas Adewumi University
- Flutter Version: 3.50.4
- Dart Version: 3.14.4

## Project Overview

This repository contains two Flutter applications
developed for the TAU-CSC 307 holiday assignment,
as required for Software Engineering students.

## App 1: Student Digital ID & Profile Card

### Features

- Student identity and academic information
- Profile avatar and biography
- Email, phone and GitHub contact information
- Light and dark mode
- Responsive user interface

[App 1 Documentation](app1_profile_card/README.md)

### Screenshots

#### Light Mode

![Light Mode](app1_profile_card/screenshots/light_mode1.png)

#### Dark Mode

![Dark Mode](app1_profile_card/screenshots/Dark_mode2.png)

## App 4: Offline Notes & Task Manager

### Features

- Create, read, update and delete notes and tasks
- Persistent local storage using SharedPreferences
- Real-time search by title and content
- Task completion tracking
- Pin important items
- Automatic timestamps
- Dashboard and filtering
- JSON serialization and asynchronous data operations

[App 4 Documentation](app4_notes_app/README.md)

### Screenshots

#### Dashboard

![Dashboard](app4_notes_app/screenshots/dashboard.png)

#### Search

![Search](app4_notes_app/screenshots/search.png)

#### Completed Tasks

![Completed Tasks](app4_notes_app/screenshots/completed.png)

## Technologies Used

- Flutter
- Dart
- Material UI
- SharedPreferences
- Git and GitHub

## Running App 1

    cd app1_profile_card
    flutter pub get
    flutter run -d edge

## Running App 4

From the repository root:

    cd app4_notes_app
    flutter pub get
    flutter run -d edge --web-port=8080

A consistent port allows App 4 to retain its browser
storage between sessions.

## Testing

Both applications passed static code analysis and
two automated tests each.

Run the following inside either application folder:

    flutter analyze
    flutter test

## Platform Support

Both applications were tested using Microsoft Edge
on Windows 11.

Android APK builds have not been tested.

# CampusConnect

Student Task & Study Event Manager  
CS310 Mobile Application Development — Group 10  
Project Step 3 — Data Integration and Core Functionality

## Team

| Member | Student ID |
| --- | --- |
| Ömer Baran Sına | 35301 |
| Emir Kerem Subaşı | 34422 |
| Tolgahan Ercan | 34465 |
| Ahmet Efe Aydoğdu | 34119 |

## Overview

CampusConnect helps university students track academic tasks and deadlines,
host and join campus study sessions, and follow classmates.

From Step 3 on, all app data is stored in **Firebase** (Authentication and
Cloud Firestore) and shared across screens with **Provider**.

## Features

- **Authentication:** sign up, log in and log out with email and password
  (Firebase Authentication). The session is kept after the app is restarted.
- **Profile:** name, major, enrolled courses and notification level, stored in
  Firestore and editable from the Profile screen.
- **Tasks:** create, edit, complete and delete personal tasks.
- **Deadlines (Home):** add deadlines, update progress and delete them. The
  selected "Today" filter is saved with Shared Preferences.
- **Study events:** host a session, join or leave it and cancel it as the host.
  The list updates in real time for every user.
- **Friends:** follow classmates by email or from shared courses and see which
  friends are studying right now.

## Data and Architecture

```
lib/
  models/      typed model classes with fromFirestore / toMap
  services/    all Firebase access (widgets never call Firebase directly)
  providers/   ChangeNotifier classes registered in MultiProvider (main.dart)
  screens/     UI, reads state only through providers
```

Firestore structure:

| Path | Content | Access |
| --- | --- | --- |
| `users/{uid}` | profile: name, email, major, courses, nagLevel | readable by signed-in users, writable by the owner |
| `users/{uid}/tasks/{taskId}` | the user's tasks | owner only |
| `users/{uid}/deadlines/{deadlineId}` | the user's deadlines and progress | owner only |
| `users/{uid}/following/{friendUid}` | classmates the user follows | owner only |
| `events/{eventId}` | shared study sessions with `hostId` and `attendeeIds` | readable by signed-in users; only the host can delete, other users can only add or remove themselves |

Security rules are in `firestore.rules`.

## Setup

The Firebase configuration needed to run the app is included in the
repository (`lib/firebase_options.dart`,
`android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`),
so no extra Firebase setup is needed to run it.

If you use your own Firebase project instead:

1. Enable **Email/Password** in Firebase Authentication.
2. Create a Cloud Firestore database.
3. Publish the rules in `firestore.rules`.
4. Run `flutterfire configure` to generate your own configuration files.

A test account is provided in the Step 3 PDF submission.

## Run Instructions

Install Flutter and configure an Android emulator or iOS simulator.

Clone the repository and install dependencies:

```bash
git clone https://github.com/baransina/cs310_project.git
cd cs310_project
flutter pub get
```

On macOS, launch the iOS Simulator:

```bash
open -a Simulator
```

List available devices and start the application:

```bash
flutter devices
flutter run
```

If multiple devices are available, select the desired device or run:

```bash
flutter run -d DEVICE_ID
```

Replace DEVICE_ID with the identifier shown by `flutter devices`.
The default entry point is `lib/main.dart`.

An internet connection is required (Firebase and network images).

## Images and Fonts

- Local profile image: assets/images/profile_avatar.png
- Network avatar: loaded by the Home screen
- Custom font: Inter Regular and Bold

## Flutter Version

Flutter 3.50.0
Tools • Dart 3.14.0 • DevTools 2.61.0

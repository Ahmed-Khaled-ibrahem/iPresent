![iPresent: automatic class attendance over Bluetooth](docs/ipresent-portfolio/banners/ipresent-cover-1920x1080.webp)

# iPresent

**A university attendance app that marks students present when their phone is near the classroom's Bluetooth beacon.**

Taking attendance by hand uses up lecture time, and one student can easily sign in for another. With iPresent, each classroom has a Bluetooth Low Energy (BLE) beacon. The student's phone detects it during class and records attendance, and the instructor sees the list update live.

The app is built with Flutter and Firebase, and has separate experiences for students, instructors and admins.

## How attendance works

1. **Find the room.** The app looks up the student's sessions for today and scans for the beacon in that classroom.
2. **Check the distance.** Signal strength must show that the phone is close to the beacon, not just somewhere in the building.
3. **Check twice.** Each session is split into two parts, and the student has to be detected in both to be marked present. The instructor can move the split point.

| Detected in | Recorded as |
| --- | --- |
| Both parts | Present |
| First part only | Partial |
| Second part only | Late |
| Neither | Absent |

Each account is also linked to one phone. Signing in on a different phone requires relinking, which is limited to once every 3 days, so it is harder to check in for a friend.

## For students

![Student screens](docs/ipresent-portfolio/banners/ipresent-student-1920x1080.webp)

- Automatic attendance, with the beacon status on the home screen
- Daily class schedule and full timetable
- Absence hours and session history for every course
- Excuses submitted as a written note or a PDF, with their review status
- Notifications for recorded attendance, excuse decisions, and classes that are cancelled or moved online

### Absence warnings

Students can see how close they are to the absence limit before they reach it: a first warning at 4 hours, a second at 8, and deprivation from the course at 10.

![Absence levels from safe to deprivation](docs/ipresent-portfolio/banners/ipresent-absence-levels-1920x1080.webp)

## For instructors

![Instructor screens](docs/ipresent-portfolio/banners/ipresent-instructor-1920x1080.webp)

- Live attendance list during each session
- Manual attendance when it is needed
- Online classes: import a Microsoft Teams attendance CSV, and each student's status is set from how long they stayed
- Cancel a class or move it online, and its students are notified
- Review, approve or reject excuses
- Export course attendance to Excel

## For admins

Admins manage user profiles, academic levels, courses and sections, assign instructors to courses, and schedule sessions with their rooms.

## More screens

| Student home | Write an excuse | Instructor home | Online session | Session summary |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/ipresent-portfolio/mockups/student/ipresent-student-11-home.webp" width="170" alt="Student home"> | <img src="docs/ipresent-portfolio/mockups/student/ipresent-student-23-excuse-write-note.webp" width="170" alt="Write an excuse"> | <img src="docs/ipresent-portfolio/mockups/instructor/ipresent-instructor-01-home.webp" width="170" alt="Instructor home"> | <img src="docs/ipresent-portfolio/mockups/instructor/ipresent-instructor-06-online-session.webp" width="170" alt="Online session attendance"> | <img src="docs/ipresent-portfolio/mockups/instructor/ipresent-instructor-07-session-summary.webp" width="170" alt="Session summary"> |

The images are design mockups with sample data. See all [student](docs/ipresent-portfolio/mockups/student) and [instructor](docs/ipresent-portfolio/mockups/instructor) screens.

## Built with

| Area | Technology |
| --- | --- |
| App | Flutter, Dart, Material 3 |
| State management | Riverpod |
| Bluetooth | `flutter_blue_plus` |
| Sign-in | Firebase Authentication |
| Data | Cloud Firestore for live app data, Realtime Database for the beacon list |
| Files | Firebase Storage for excuse documents, `excel` for reports |
| Notifications | Firestore streams with `flutter_local_notifications` |

## Project structure

```text
lib/
├── core/        Theme, shared widgets and services
├── models/      Courses, sessions, attendance, profiles
├── providers/   Riverpod state, Firebase access and BLE scanning
└── view/        Student, instructor (teacher/) and admin screens
```

## Run it

You need Flutter 3.47 or later, a Firebase project, and a real phone, because Bluetooth scanning does not work on simulators.

```bash
flutter pub get
flutterfire configure
flutter run
```

Beacons are listed under `devices` in the Realtime Database. Each beacon's name must match the room name set on the session.

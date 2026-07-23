# 📊 Self Attendance — Student Attendance Tracker

<p align="center">
  <img src="./assets/icon/app_logo.png" alt="Self Attendance Logo" width="120" />
</p>

<p align="center">
  <b>A premium student attendance tracker Flutter application built with a dark neumorphic UI aesthetic, real-time analytics, bunk calculator, and PDF report exporting.</b>
</p>

<p align="center">
  <a href="#-screenshots"><img src="https://img.shields.io/badge/UI-Dark%20Neumorphic-05070B?style=for-the-badge&logo=flutter" alt="UI Theme" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.0+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" /></a>
  <img src="https://img.shields.io/badge/Version-1.0.0-73C6FF?style=for-the-badge" alt="Version" />
</p>

---

## 📌 Overview

**Self Attendance** empowers students to keep track of their class attendance effortlessly. Designed with a sleek, glowing **Dark Neumorphic interface**, the app provides intuitive attendance logging (Present, Absent, Cancelled), interactive timetable management, automated attendance forecasting (Bunk Calculator), visual charts, and one-click PDF report generation.

---

## 📸 Screenshots

<div align="center">

| Dashboard & Overview | Subject Details & Marking | Calendar & Attendance History | Timetable Schedule |
| :---: | :---: | :---: | :---: |
| <img src="./assets/screenshots/dashboard.png" width="200" alt="Dashboard Screen" /> | <img src="./assets/screenshots/subject_detail.png" width="200" alt="Subject Details Screen" /> | <img src="./assets/screenshots/calendar.png" width="200" alt="Calendar Screen" /> | <img src="./assets/screenshots/timetable.png" width="200" alt="Timetable Screen" /> |

<br/>

| Bunk & Attendance Calculator | PDF Reports Export | App Settings |
| :---: | :---: | :---: |
| <img src="./assets/screenshots/bunk_calculator.png" width="220" alt="Bunk Calculator Screen" /> | <img src="./assets/screenshots/reports.png" width="220" alt="PDF Reports Screen" /> | <img src="./assets/screenshots/settings.png" width="220" alt="Settings Screen" /> |

</div>

> 💡 *Tip: Place your screenshot files (`dashboard.png`, `subject_detail.png`, `calendar.png`, `timetable.png`, `bunk_calculator.png`, `reports.png`, and `settings.png`) inside the [`assets/screenshots/`](file:///d:/AttendanceNew/assets/screenshots) folder to showcase them.*

---

## ✨ Features

- 📱 **Dark Neumorphic Design System**: Custom-styled cards with dual soft drop shadows, cyan blue (`#73C6FF`) glow borders, and fluid animations.
- 📊 **Real-time Attendance Analytics**: Instant attendance percentage updates, subject status cards, and visual progress rings.
- ⚡ **Quick Attendance Marking**: One-tap marking for **Present**, **Absent**, or **Cancelled** classes.
- 🧮 **Bunk Calculator**: Calculate exactly how many classes you can afford to miss (bunk) or need to attend to achieve your target percentage (e.g., 75%).
- 📅 **Interactive Calendar & History**: View daily attendance records color-coded by status on an integrated calendar.
- 🗓️ **Weekly Timetable Management**: Organize daily schedules from Monday to Saturday with time slots and classroom details.
- 📄 **Exportable PDF Reports**: Generate styled attendance report cards and summary documents to share or print.
- 🔔 **Smart Reminders**: Local notifications to prompt students to log attendance at scheduled times.
- 🔐 **Authentication & Storage**: Firebase & Local persistent storage support.

---

## 🔢 Attendance Calculation Rules

$$\text{Attendance \%} = \left( \frac{\text{Present}}{\text{Present} + \text{Absent}} \right) \times 100$$

> ℹ️ **Cancelled classes** are automatically excluded from the total class count calculation so they do not penalize student percentages.

### Calculation Example
- **Present**: 18 classes
- **Absent**: 2 classes
- **Cancelled**: 4 classes
- **Total Valid Classes**: $18 + 2 = 20$
- **Final Attendance**: $(18 / 20) \times 100 = 90.0\%$

---

## 🎨 Design & Palette

The application adheres to a dark neumorphic aesthetic:

| Element | Hex Code | Description |
|---|---|---|
| **Background** | `#05070B` | Deep Dark Obsidian |
| **Card Surface** | `#0E131F` | Elevated Neumorphic Surface |
| **Accent Glow** | `#73C6FF` | Electric Cyan Blue |
| **Present Status** | `#00E676` | Emerald Green |
| **Absent Status** | `#FF5252` | Crimson Red |
| **Cancelled Status** | `#FFB74D` | Amber Orange |

---

## 🛠️ Project Structure

```
self_attendance/
├── assets/
│   ├── icon/                    # App logo & launcher icons
│   ├── fonts/                   # Custom fonts (Poppins)
│   └── screenshots/             # Screenshots directory for README showcase
├── lib/
│   ├── main.dart                # App entry point
│   ├── app.dart                 # MultiProvider setup & theme routes
│   ├── firebase_options.dart    # Firebase configuration file
│   ├── core/
│   │   ├── theme/               # Dark Neumorphic theme tokens & colors
│   │   ├── constants/           # App constants & key strings
│   │   └── utils/               # Date helpers & attendance math formula
│   ├── data/
│   │   ├── models/              # Subject, AttendanceRecord, TimetableSlot
│   │   ├── providers/           # Auth, Subject & Settings state management
│   │   └── services/            # Firebase, PDF generator & Local Notifications
│   └── presentation/
│       ├── screens/             # Splash, Auth, Dashboard, Subject Details,
│       │                        # Calendar, Timetable, Bunk Calculator, Settings
│       └── widgets/             # Reusable Neumorphic cards, buttons & progress rings
└── pubspec.yaml                 # Dependencies & asset configuration
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.0.0 or higher)
- [Dart SDK](https://dart.dev) (v3.0.0 or higher)
- Android Studio / VS Code with Flutter extension
- Firebase CLI & FlutterFire CLI (optional for live Firebase integration)

---

### Installation & Execution

1. **Clone the Repository**
   ```bash
   git clone https://github.com/your-username/self_attendance.git
   cd self_attendance
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase (Optional)**
   If using live Firebase authentication & cloud database:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
   ```
   Add your `google-services.json` inside `android/app/`.

4. **Run the App**
   ```bash
   flutter run
   ```

---

## 📦 Key Packages Used

| Package | Purpose |
|---|---|
| [`provider`](https://pub.dev/packages/provider) | App State Management |
| [`fl_chart`](https://pub.dev/packages/fl_chart) | Analytics charts & graphs |
| [`table_calendar`](https://pub.dev/packages/table_calendar) | Calendar view & historical tracking |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | Custom typography |
| [`flutter_animate`](https://pub.dev/packages/flutter_animate) | Micro-interactions & glow animations |
| [`pdf`](https://pub.dev/packages/pdf) & [`printing`](https://pub.dev/packages/printing) | PDF report generation & printing |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | Scheduled local reminder notifications |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Persistent local storage |

---

## 👨‍💻 Developer

Designed and developed by **Yahya Kidwai**

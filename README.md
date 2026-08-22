# 🏋️ FitJone — Gamified Fitness RPG & AI Health Suite

> **"Track Lifts. Rank Up. Compete Globally."**  
> A full-stack Flutter + Firebase fitness platform that turns your gym sessions into an RPG experience with AI Meal Detection, Gemini AI Coaching, and Real-Time Camera Pose Analysis.

---

## 📖 What is FitJone?

**FitJone** is a gamified workout tracker and AI nutrition platform built with Flutter. Users log gym sessions, earn an **ELO-based RPG rank** (Rank F → Rank SS), scan meals in real time using the **AI Meal Detector**, receive personalized coaching from Google Gemini AI, and analyze exercise form with live camera pose detection.

---

## 🚀 Key Features & Modules

| Feature | Description |
|---|---|
| 📸 **AI Meal Detector & Scanner** | Camera-based food recognition that identifies meal items, estimates portion sizes, and calculates macros (Calories, Protein, Carbs, Fats) |
| 🥗 **AI Diet Plan Generator** | Interactive questionnaire building custom daily meal plans tailored to user fitness goals |
| 🏆 **ELO-Based RPG Ranking System** | Dynamic rank progression (Rank F → SS) calculated from workout volume and compound lift multipliers |
| 🧠 **Gemini AI Coach** | Full-screen & inline chat powered by Google Gemini 2.5 Flash for routines, form tips, and motivation |
| 📷 **Real-Time Camera Pose Tracker** | Live 3D skeleton pose tracking using Google ML Kit with real-time rep counting and TTS voice feedback |
| 📊 **Performance Radar & Muscle Analytics** | Muscle group radar charts, volume progress visualization, and muscle recovery % calculation |
| 🥇 **Global Leaderboard** | Worldwide ELO leaderboard with a Top 3 Podium (Gold, Silver, Bronze) and friend rank comparisons |
| 🏋️ **Active Workout Logger** | Real-time workout tracking for sets, reps, weight, and rest timers with an exercise database (~1 MB) |
| 🔐 **Firebase Authentication** | Secure user authentication with Google Sign-In and persistence |
| 💾 **Offline Hive Cache** | Offline-first local storage using Hive boxes with Firestore background sync |

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart `>=3.2.0`) |
| **State Management** | Riverpod (`flutter_riverpod ^2.6.1`) |
| **Backend / Database** | Firebase Firestore + Firebase Auth |
| **Local Storage / Cache** | Hive (`hive_flutter ^1.1.0`) |
| **AI Engine** | Google Generative AI (`google_generative_ai`) — Gemini 2.5 Flash |
| **Pose Detection** | Google ML Kit (`google_mlkit_pose_detection`) |
| **Camera & Media** | `camera`, `image_picker`, `audioplayers` |
| **Voice Coaching** | Text-to-Speech (`flutter_tts`) |
| **UI & Animations** | `flutter_animate`, `shimmer`, Google Fonts |

---

## 🏆 Rank System (ELO-Based RPG)

| Rank | Tier Name | ELO Range | Asset Badge |
|:---:|:---:|:---:|:---:|
| **F** | Newbie | 0 – 49 | `assets/rank_badge/badge_f.png` |
| **E** | Recruit | 50 – 149 | `assets/rank_badge/badge_e.png` |
| **D** | Strongman | 150 – 299 | `assets/rank_badge/badge_d.png` |
| **C** | Warrior | 300 – 499 | `assets/rank_badge/badge_c.png` |
| **B** | Adept | 500 – 799 | `assets/rank_badge/badge_b.png` |
| **A** | Elite | 800 – 1199 | `assets/rank_badge/badge_a.png` |
| **S** | Titan | 1200 – 1999 | `assets/rank_badge/badge_s.png` |
| **SS** | Ascended | 2000+ | `assets/rank_badge/badge_ss.png` |

---

## 📁 Project Architecture & Folder Structure

```text
fitjone/
├── lib/                                ← All Dart source code
│   ├── main.dart                       ← App entry point (Firebase, Hive, Gemini init)
│   ├── app.dart                        ← Root MaterialApp widget (FitJoneApp)
│   ├── firebase_options.dart           ← Production Firebase configuration
│   │
│   ├── config/                         ← Global app configuration & constants
│   │   ├── app_config.dart             ← App name, version, Gemini API key
│   │   ├── app_constants.dart          ← ELO thresholds & UI layout bounds
│   │   └── feature_flags.dart          ← Development feature toggles
│   │
│   ├── core/                           ← Shared, reusable logic and providers
│   │   ├── models/                     ← Data models
│   │   │   ├── user_profile.dart       ← User profile, rank tier, ELO score
│   │   │   ├── workout_session.dart    ← Completed workout session data
│   │   │   ├── logged_exercise.dart    ← Exercise data (sets, reps, weight)
│   │   │   ├── exercise_set.dart       ← Individual set entry
│   │   │   ├── challenge.dart          ← Global challenge model
│   │   │   └── leaderboard_entry.dart  ← Global leaderboard ranking model
│   │   │
│   │   ├── providers/                  ← Riverpod global state providers
│   │   │   ├── auth_provider.dart      ← Active Firebase auth state & stream
│   │   │   ├── theme_provider.dart     ← Dark/Light mode theme state
│   │   │   └── providers.dart          ← Core dependency injection
│   │   │
│   │   ├── repositories/               ← Data access layer
│   │   │   ├── auth_repository.dart    ← Abstract auth interface
│   │   │   ├── workout_repository.dart ← Workout session storage
│   │   │   ├── leaderboard_repository.dart ← Leaderboard data fetch
│   │   │   └── user_profile_repository.dart ← User profile storage
│   │   │
│   │   ├── services/                   ← Core business services
│   │   │   ├── firebase_auth_service.dart ← Firebase Auth & Google Sign-In
│   │   │   ├── mock_auth_service.dart  ← Dev testing fallback service
│   │   │   ├── gemini_service.dart     ← Gemini AI integration
│   │   │   ├── storage_service.dart    ← Hive local caching
│   │   │   └── sync_queue_service.dart ← Offline sync manager
│   │   │
│   │   ├── theme/                      ← Design system & styling tokens
│   │   │   ├── app_colors.dart         ← Curated color palette
│   │   │   ├── app_typography.dart     ← Google Fonts text styles
│   │   │   └── app_theme.dart          ← Material 3 dark/light themes
│   │   │
│   │   └── widgets/                    ← Reusable UI components
│   │       ├── app_scaffold.dart
│   │       ├── error_widget.dart
│   │       └── loading_widget.dart
│   │
│   ├── features/                       ← Feature modules
│   │   ├── auth/                       ← Authentication screens & state
│   │   │   ├── screens/welcome_screen.dart
│   │   │   ├── screens/sign_in_screen.dart
│   │   │   └── providers/auth_notifier.dart
│   │   │
│   │   ├── home/                       ← Home dashboard & daily RPG quests
│   │   │   └── screens/home_screen.dart
│   │   │
│   │   ├── workout/                    ← Workout logging & AI tools
│   │   │   ├── screens/workout_screen.dart
│   │   │   ├── providers/diet_plan_provider.dart
│   │   │   ├── providers/meal_scanner_provider.dart
│   │   │   ├── widgets/meal_scanner_sheet.dart       ← 📸 AI Meal Detector UI
│   │   │   └── widgets/diet_questionnaire_sheet.dart  ← 🥗 AI Diet Generator UI
│   │   │
│   │   ├── rank/                       ← RPG Rank progress & performance radar
│   │   │   └── screens/rank_screen.dart
│   │   │
│   │   ├── leaderboard/                ← Global leaderboard & Top 3 Podium
│   │   │   └── screens/leaderboard_screen.dart
│   │   │
│   │   └── profile/                    ← User profile & account management
│   │       └── screens/profile_screen.dart
│   │
│   └── navigation/                     ← App routing & navigation shell
│       ├── app_router.dart             ← Protected GoRouter route guards
│       ├── route_names.dart            * Navigation route constants
│       └── shell_scaffold.dart         * Bottom navigation bar wrapper
│
├── assets/                             ← Image assets & database files
│   ├── rank_badge/                     ← Rank badge images (badge_f.png to badge_ss.png)
│   ├── radar_images/                   ← Radar chart visualization images
│   └── data/exercises.json             ← Exercise database (~1 MB)
│
├── android/                            ← Android platform project
├── firebase.json                       * Firebase configuration file
└── pubspec.yaml                        * Project dependencies & asset declarations
```

---

## 💻 Getting Started & Running locally

### Prerequisites
- Flutter SDK `>=3.2.0` installed (`flutter --version`)
- Android Studio / VS Code with Flutter extension
- USB Debugging enabled on a physical Android device or Emulator

### Installation & Execution

```bash
# 1. Clone the repository
git clone https://github.com/your-username/FitJone.git
cd FitJone

# 2. Install dependencies
flutter pub get

# 3. Analyze code quality
flutter analyze

# 4. Run unit and widget tests
flutter test

# 5. Run application on connected Android device
flutter run

# 6. Build production debug APK
flutter build apk --debug
```

---

## 📜 License
FitJone is proprietary software developed for high-performance fitness tracking and gamified workout experiences. All rights reserved.

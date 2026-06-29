# AutoAssist AI — Flutter App
AI-Powered Automotive Diagnosis System

## 📁 Project Structure
```
lib/
├── core/
│   ├── constants/       → AppConstants (API URL, keys)
│   ├── theme/           → AppTheme, AppColors (Design System)
│   ├── routes/          → AppRouter (go_router)
│   ├── network/         → ApiClient (Dio)
│   └── utils/           → Providers (Riverpod state)
│
├── data/
│   ├── models/          → DiagnosisResultModel
│   ├── services/        → DiagnosisService (API calls)
│   └── repositories/    → HistoryRepository (local storage)
│
├── features/
│   ├── splash/          → SplashScreen
│   ├── home/            → HomeScreen
│   ├── diagnosis/       → DiagnosisScreen + LoadingView
│   ├── result/          → ResultScreen
│   ├── history/         → HistoryScreen
│   └── settings/        → SettingsScreen (Dark Mode)
│
├── shared/
│   └── widgets/         → SeverityBadge, InfoRow, HistoryCard, EmptyState
│
└── main.dart
```

## 🚀 How to Run

### 1. Install dependencies
```
flutter pub get
```

### 2. Run
```
flutter run
```

## 📱 Screens

| Screen | Description |
|--------|-------------|
| Splash | Animated intro then goes to Home |
| Home | Dashboard with stats + Start Diagnosis CTA |
| Diagnosis | Text input + example prompts |
| Loading | Animated AI analysis view |
| Result | Full diagnosis: Symptom, System, Component, Severity, Confidence |
| History | All past diagnoses (stored locally) |
| Settings | Dark Mode toggle + app info |

## 📦 Packages Used

| Package | Purpose |
|---------|---------|
| flutter_riverpod | State management |
| go_router | Navigation |
| dio | HTTP client for API |
| google_fonts | Inter font |
| flutter_screenutil | Responsive sizing |
| shared_preferences | Local history storage |
| animate_do | Animations |
| intl | Date formatting |

## 🎨 Design System
- **Primary:** #1565C0 (Deep Blue)
- **Accent:** #00C853 (Green)
- **Background:** #F8FAFC
- **Font:** Inter (Google Fonts)
- **Border Radius:** 16–24px
- **Dark Mode:** ✅ Supported

## ⚡ Severity Colors

| Level | Color |
|-------|-------|
| Low | 🟢 #2E7D32 |
| Medium | 🟡 #F57F17 |
| High | 🔴 #E53935 |
| Critical | 🟣 #880E4F |

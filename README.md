# AutoAssist AI — Flutter App

## AI-Powered Automotive Diagnosis System

---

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

---

## 🚀 How to Run

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Run
```bash
flutter run
```

---

## 🔌 Backend Integration (لما زميلك يخلص الـ Backend)

### الخطوة 1 — غير الـ Base URL

افتح `lib/core/constants/app_constants.dart`:

```dart
// Android Emulator
static const String baseUrl = 'http://10.0.2.2:8000';

// iOS Simulator
// static const String baseUrl = 'http://localhost:8000';

// Real device on same WiFi
// static const String baseUrl = 'http://192.168.X.X:8000';

// Production
// static const String baseUrl = 'https://your-api.com';
```

### الخطوة 2 — الـ API Endpoint

التطبيق بيبعت **POST** request على `/diagnose`:

```json
Request Body:
{
  "text": "My engine vibrates when accelerating"
}

Expected Response:
{
  "symptom": "Engine Vibration",
  "system": "Engine",
  "component": "Engine Mount",
  "severity": "Medium",
  "confidence": 0.94,
  "recommendations": ["Inspect engine mounts", "Check for loose bolts"]
}
```

> الـ `recommendations` field اختيارية — لو مش موجودة في الـ response، التطبيق هيولدها تلقائياً بناءً على الـ severity.

### الخطوة 3 — لو اسم الـ Fields مختلف

افتح `lib/data/models/diagnosis_result_model.dart` وعدل السطور دي:

```dart
factory DiagnosisResultModel.fromJson(Map<String, dynamic> json, String inputText) {
  return DiagnosisResultModel(
    symptom: json['symptom'] ?? json['predicted_symptom'] ?? 'Unknown',
    system:  json['system']  ?? json['predicted_system']  ?? 'Unknown',
    // غير الـ keys حسب الـ API بتاع زميلك
  );
}
```

---

## 📱 Screens

| Screen | Description |
|--------|-------------|
| **Splash** | Animated intro — 2.8s then goes to Home |
| **Home** | Dashboard with stats + Start Diagnosis CTA |
| **Diagnosis** | Text input + example prompts |
| **Loading** | Animated AI analysis view |
| **Result** | Full diagnosis: Symptom, System, Component, Severity, Confidence, Recommendations |
| **History** | All past diagnoses (stored locally) |
| **Settings** | Dark Mode toggle + app info |

---

## 📦 Packages Used

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `go_router` | Navigation |
| `dio` | HTTP client for API |
| `google_fonts` | Inter font |
| `flutter_screenutil` | Responsive sizing |
| `shared_preferences` | Local history storage |
| `animate_do` | Animations |
| `flutter_svg` | SVG support |
| `intl` | Date formatting |

---

## 🎨 Design System

- **Primary**: `#1565C0` (Deep Blue)
- **Accent**: `#00C853` (Green)
- **Background**: `#F8FAFC`
- **Font**: Inter (Google Fonts)
- **Border Radius**: 16–24px
- **Material 3**
- **Dark Mode**: ✅ Supported

---

## ⚡ Severity Colors

| Level | Color |
|-------|-------|
| Low | 🟢 `#2E7D32` |
| Medium | 🟡 `#F57F17` |
| High | 🔴 `#E53935` |
| Critical | 🟣 `#880E4F` |

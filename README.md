# KareReach AI — Flutter App

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter 3.x](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart 3.x](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)

> **Empowering Community Health Workers with AI-Powered Clinical Triage.**

KareReach AI is a mobile application designed for Community Health Workers (CHWs) in low-resource settings. It provides offline-first clinical intake, AI-powered triage via MedGemma, and automated referral slip generation—all optimized for areas with limited connectivity.

---

## 🚀 Key Features

- **Offline-First Architecture**: Create consultations without internet, sync when connected.
- **AI Clinical Triage**: Real-time risk assessment powered by MedGemma via backend API.
- **Phone + PIN Authentication**: Simple, secure access optimized for field workers.
- **Multi-Image Capture**: Document patient conditions with up to 3 images per consultation.
- **PDF Referral Slips**: Generate professional referral documents with QR codes.
- **Multi-Language Support**: English and French with system language detection.
- **Voice Input**: Transcribe clinical notes using speech-to-text (optional).

---

## 🛠 Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart 3.x
- **State Management**: Riverpod 2.6+
- **Routing**: GoRouter 14.8+
- **HTTP Client**: Dio 5.7+
- **Local Database**: sqflite 2.4+
- **Secure Storage**: flutter_secure_storage 9.2+
- **PDF Generation**: pdf 3.11+
- **Image Handling**: image_picker 1.1+
- **Speech Recognition**: speech_to_text 7.0+

---

## 📁 Project Structure

```text
lib/
├── main.dart                          # App entry point
└── app/
    ├── core/
    │   ├── constants.dart             # App-wide constants
    │   ├── theme.dart                 # Material theme & colors
    │   └── router.dart                # GoRouter configuration
    ├── data/
    │   ├── models/
    │   │   └── consultation.dart      # Data models
    │   ├── datasources/
    │   │   └── local/
    │   │       └── database_helper.dart  # sqflite operations
    │   └── services/
    │       ├── api_service.dart       # Backend API client
    │       └── pdf_service.dart       # PDF generation
    ├── presentation/
    │   ├── screens/
    │   │   ├── auth/                  # Login & Registration
    │   │   ├── home/                  # Dashboard & Profile
    │   │   ├── consultation/          # Intake & History
    │   │   └── referral/              # PDF Referral Slips
    │   └── widgets/                   # Reusable components
    └── providers/
        ├── auth_provider.dart         # Authentication state
        ├── consultation_provider.dart # Consultation management
        ├── connectivity_provider.dart # Network monitoring
        └── locale_provider.dart       # Language switching
```

---

## ⚙️ Getting Started

### Prerequisites

- **Flutter SDK**: 3.0 or higher ([Install Flutter](https://docs.flutter.dev/get-started/install))
- **Android Studio** or **Xcode** (for iOS)
- **Backend API**: KareReach Laravel backend running ([Setup Guide](../karereach-backend/README.md))

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/opensulfware/karereach.git
   cd karereach
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure backend URL:**
   
   Edit `lib/app/core/constants.dart`:
   ```dart
   // For Android emulator
   const String kApiBaseUrl = 'http://10.0.2.2:8000/api/v1';
   
   // For iOS simulator
   const String kApiBaseUrl = 'http://localhost:8000/api/v1';
   
   // For physical device (use your computer's IP)
   const String kApiBaseUrl = 'http://192.168.1.100:8000/api/v1';
   ```

4. **Run the app:**
   ```bash
   # Android
   flutter run
   
   # iOS
   flutter run -d ios
   
   # Specific device
   flutter devices
   flutter run -d <device-id>
   ```

---

## 🔐 Demo Credentials

For testing with the backend:

| Field | Value |
|---|---|
| **Phone** | `+237600000001` |
| **PIN** | `123456` |

---

## 📱 App Screens

### Authentication
- **Login Screen**: Phone + 6-digit PIN authentication
- **Register Screen**: CHW registration with name, phone, region, program ID

### Home
- **Dashboard**: Greeting card, consultation stats, quick actions
- **Profile**: CHW details, language switcher, logout

### Consultations
- **New Consultation**: 
  - Chief complaint
  - Patient age & sex
  - Duration selector
  - Multi-select symptoms
  - Image capture (camera/gallery)
  - Voice notes (optional)
- **History**: Paginated list with risk badges and date formatting
- **Result Screen**: AI analysis with risk level, conditions, actions, red flags

### Referral
- **Referral Slip**: PDF preview with patient info, AI assessment, QR code
- **Share**: Export via WhatsApp or save to device

---

## 🎨 Design System

### Color Palette

```dart
Primary:    #0F6E56  // Teal green
Accent:     #5DCAA5  // Light teal
Background: #F5F7FA  // Light gray

Risk Levels:
Low:        #4CAF50  // Green
Urgent:     #FF9800  // Amber
Emergency:  #F44336  // Red
```

### Typography

- **Headings**: Roboto Bold
- **Body**: Roboto Regular
- **Captions**: Roboto Light

---

## 🔄 Offline-First Architecture

### How It Works

1. **Consultation Creation**:
   - Saves to local sqflite database immediately
   - Attempts to sync to backend if online
   - Marks as "pending sync" if offline

2. **Connectivity Monitoring**:
   - Uses `connectivity_plus` to detect network changes
   - Shows offline banner when disconnected
   - Disables AI analysis button when offline

3. **Auto-Sync**:
   - Triggers automatically when connectivity restores
   - Batch uploads pending consultations
   - Updates local database with server IDs

4. **Data Persistence**:
   - Stores last 50 consultations locally
   - Automatic cleanup of old records
   - Preserves timestamps from offline creation

---

## 🤖 AI Integration

### MedGemma Clinical Triage

The app integrates with the backend's MedGemma AI engine for clinical decision support:

1. **User submits consultation** → Saved locally
2. **Taps "Analyze with AI"** → Triggers backend analysis
3. **Backend calls Ollama** → MedGemma processes symptoms
4. **AI returns assessment** → Risk level, conditions, actions
5. **App displays results** → Color-coded risk badge, recommendations

**Risk Levels:**
- 🟢 **Low**: Home care with monitoring
- 🟠 **Urgent**: Refer within 24 hours
- 🔴 **Emergency**: Immediate referral required

---

## 🌍 Localization

### Supported Languages

- 🇬🇧 **English** (default)
- 🇫🇷 **French**

### Language Detection

- Automatically detects system language on first launch
- Manual override available in Profile screen
- Persists language preference across sessions

### Adding New Languages

1. Create ARB file: `lib/l10n/app_<locale>.arb`
2. Add translations for all keys
3. Update `supportedLocales` in `main.dart`
4. Run `flutter gen-l10n` to generate code

---

## 📊 State Management

### Riverpod Providers

| Provider | Purpose | Type |
|---|---|---|
| `authProvider` | User authentication state | StateNotifierProvider |
| `consultationsProvider` | Consultation list & operations | StateNotifierProvider |
| `connectivityProvider` | Network status monitoring | StreamProvider |
| `localeProvider` | Language preference | StateNotifierProvider |
| `routerProvider` | Navigation & auth guard | Provider |

### Data Flow

```
User Action
    ↓
Provider Notifier
    ↓
API Service (if online) + Local Database
    ↓
Update State
    ↓
UI Rebuilds
```

---

## 🧪 Testing

### Run Tests

```bash
# All tests
flutter test

# Specific test file
flutter test test/providers/auth_provider_test.dart

# With coverage
flutter test --coverage
```

### Test Structure

```text
test/
├── unit/
│   ├── models/              # Data model tests
│   └── services/            # Service layer tests
├── widget/
│   └── screens/             # Widget tests
└── integration/
    └── flows/               # End-to-end tests
```

---

## 🚀 Building for Production

### Android

```bash
# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release

# Output: build/app/outputs/
```

### iOS

```bash
# Build IPA
flutter build ipa --release

# Output: build/ios/ipa/
```

### Configuration

Update version in `pubspec.yaml`:
```yaml
version: 1.0.0+1  # version+build_number
```

---

## 🔧 Configuration

### Environment-Specific Settings

Create different configurations for dev/staging/prod:

```dart
// lib/app/core/config.dart
class Config {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );
}
```

Run with environment variables:
```bash
flutter run --dart-define=API_BASE_URL=https://api.karereach.org/v1
```

---

## 📦 Dependencies

### Core Dependencies

```yaml
flutter_riverpod: ^2.6.1      # State management
go_router: ^14.8.1            # Navigation
dio: ^5.7.0                   # HTTP client
sqflite: ^2.4.1               # Local database
flutter_secure_storage: ^9.2.4 # Secure token storage
```

### Feature Dependencies

```yaml
pdf: ^3.11.1                  # PDF generation
image_picker: ^1.1.2          # Camera & gallery
speech_to_text: ^7.0.0        # Voice input
connectivity_plus: ^6.1.5     # Network monitoring
share_plus: ^10.1.4           # Sharing functionality
shimmer: ^3.0.0               # Loading states
```

---

## 🐛 Troubleshooting

### Common Issues

#### **"Connection refused" error**

**Cause**: Backend not running or wrong URL

**Fix**:
1. Ensure backend is running: `php artisan serve --host=0.0.0.0 --port=8000`
2. Check `kApiBaseUrl` in `constants.dart`
3. For Android emulator, use `10.0.2.2` not `localhost`

---

#### **"401 Unauthorized" errors**

**Cause**: Token expired or invalid

**Fix**:
- Token refresh happens automatically
- If persists, logout and login again
- Check backend logs for token validation issues

---

#### **Images not uploading**

**Cause**: File size or permissions

**Fix**:
- Check file size < 5MB
- Verify camera/storage permissions granted
- Check `AndroidManifest.xml` / `Info.plist` permissions

---

#### **Voice input not working**

**Cause**: Emulator doesn't support speech recognition

**Fix**:
- Test on physical device
- Check microphone permissions
- Verify `speech_to_text` package is installed

---

#### **Consultations not syncing**

**Cause**: Connectivity listener not triggering

**Fix**:
1. Check `connectivity_plus` is working
2. Manually trigger: `ref.read(consultationsProvider.notifier).syncOfflineConsultations()`
3. Check backend logs for sync errors

---

## 📚 API Documentation

### Backend Endpoints

See the [Postman Collection](../karereach-backend/KareReach_AI_v1_Updated.postman_collection.json) for complete API documentation.

**Base URL**: `http://localhost:8000/api/v1`

**Key Endpoints**:
- `POST /auth/login` - Authenticate CHW
- `GET /auth/profile` - Get user profile
- `POST /consultations` - Create consultation
- `POST /consultations/{id}/analyse` - Trigger AI analysis
- `POST /consultations/sync` - Batch sync offline consultations

---

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

### Code Style

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Run `flutter analyze` before committing
- Format code: `flutter format lib/`
- Write tests for new features

---

## 📄 License

Distributed under the **MIT License**. See `LICENSE` for more information.

KareReach is an [OpenSulfware](https://github.com/opensulfware) initiative.

---

## 🗺️ Roadmap

### MVP 1 (Current) ✅
- ✅ Phone + PIN authentication
- ✅ Offline-first consultations
- ✅ AI-powered triage
- ✅ PDF referral slips
- ✅ Multi-language support

### MVP 2 (Planned)
- [ ] Push notifications for referral updates
- [ ] Consultation history search & filters
- [ ] Export consultation data (CSV)
- [ ] Biometric authentication
- [ ] Dark mode support

### MVP 3 (Future)
- [ ] Telemedicine integration
- [ ] Medication tracking
- [ ] Patient follow-up reminders
- [ ] Analytics dashboard
- [ ] Multi-facility support

---

## 📞 Support

- **Documentation**: See `docs/` folder
- **Issues**: [GitHub Issues](https://github.com/opensulfware/karereach/issues)
- **Email**: support@opensulfware.org

---

## 🙏 Acknowledgments

- **MedGemma**: Google's medical AI model
- **Ollama**: Local AI inference engine
- **Flutter Community**: For amazing packages and support
- **CHWs**: For their invaluable feedback and dedication

---

## 📊 Project Status

| Component | Status |
|---|---|
| Authentication | ✅ Complete |
| Consultations | ✅ Complete |
| AI Integration | ✅ Complete |
| Offline Sync | ✅ Complete |
| PDF Generation | ✅ Complete |
| Localization | ✅ Complete |
| Voice Input | ✅ Complete |
| Testing | 🔄 In Progress |
| Documentation | ✅ Complete |

---

**Built with ❤️ by OpenSulfware — open-source technology for the communities that need it most.**

---

## 🚀 Quick Start Commands

```bash
# Install dependencies
flutter pub get

# Run on Android emulator
flutter run

# Run on iOS simulator
flutter run -d ios

# Build release APK
flutter build apk --release

# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
flutter format lib/

# Generate localization
flutter gen-l10n

# Clean build
flutter clean && flutter pub get
```

---

*For backend setup, see [karereach-backend/README.md](../karereach-backend/README.md)*

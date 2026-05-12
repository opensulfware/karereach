# Changelog

All notable changes to the KareReach AI Flutter app will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-05-06

### 🎉 Initial Release - MVP 1

First production-ready release of KareReach AI mobile application for Community Health Workers.

### ✨ Added

#### Authentication
- Phone + 6-digit PIN authentication
- CHW registration with name, phone, region, and program ID
- Secure token storage using flutter_secure_storage
- Auto-logout after 8 hours of inactivity
- Profile screen with CHW details

#### Consultations
- Complete consultation intake form:
  - Chief complaint
  - Patient age and sex
  - Duration selector (4 options)
  - Multi-select symptom checklist (8 symptoms)
  - Optional clinical notes
  - Voice input for notes (speech-to-text)
- Image capture and upload (up to 3 images per consultation)
- Camera and gallery integration
- Image preview with remove option

#### AI-Powered Triage
- Real-time AI analysis via MedGemma (backend integration)
- Risk level assessment (Low, Urgent, Emergency)
- Probable conditions list
- Recommended next actions
- Clinical notes generation
- Red flags identification
- Color-coded risk badges

#### Offline Support
- Offline-first architecture with sqflite
- Local storage of last 50 consultations
- Automatic sync when connectivity restores
- Offline banner indicator
- AI analysis disabled when offline
- Pending consultations queue

#### Referral System
- PDF referral slip generation
- Professional document layout with:
  - Patient information
  - Symptoms and duration
  - AI assessment and risk level
  - CHW details and timestamp
  - QR code for verification
- Share via WhatsApp
- Save to device storage

#### History & Navigation
- Consultation history with pagination
- Beautiful consultation cards with:
  - Risk level badges
  - Date formatting (Today, Yesterday, etc.)
  - Patient details
  - Symptom chips
- Tap to view full consultation details
- Bottom navigation (Home, New, History, Profile)

#### Localization
- English language support
- French language support
- System language detection
- Manual language switcher in profile
- Persistent language preference

#### UI/UX
- Material Design 3 theme
- Custom color palette (#0F6E56 primary, #5DCAA5 accent)
- Shimmer loading states
- Empty states with helpful messages
- Error states with retry buttons
- Form validation with inline errors
- Smooth animations and transitions

### 🛠 Technical

#### Architecture
- Clean architecture with separation of concerns
- Riverpod for state management
- GoRouter for navigation with auth guard
- Dio for HTTP client with interceptors
- sqflite for local database
- Repository pattern for data access

#### API Integration
- RESTful API client with automatic token refresh
- Multipart file upload for images
- Batch sync for offline consultations
- Error handling and retry logic
- Request/response logging

#### Data Models
- Consultation model with API conversion
- AIResult model with risk assessment
- User model with authentication state
- Automatic field mapping (camelCase ↔ snake_case)

#### Performance
- Lazy loading of consultations
- Image compression before upload
- Efficient database queries
- Optimized widget rebuilds
- Memory-efficient image handling

#### Security
- Secure token storage
- PIN hashing (backend)
- HTTPS communication
- No sensitive data in logs
- Automatic session timeout

### 📱 Platform Support

- ✅ Android 5.0+ (API 21+)
- ✅ iOS 12.0+

### 📦 Dependencies

#### Core
- flutter_riverpod: ^2.6.1
- go_router: ^14.8.1
- dio: ^5.7.0
- sqflite: ^2.4.1
- flutter_secure_storage: ^9.2.4

#### Features
- pdf: ^3.11.1
- image_picker: ^1.1.2
- speech_to_text: ^7.0.0
- connectivity_plus: ^6.1.5
- share_plus: ^10.1.4
- shimmer: ^3.0.0
- intl: ^0.19.0

### 🐛 Known Issues

- Voice input may not work on emulators (requires physical device)
- Image upload limited to 5MB per image
- Offline sync requires manual trigger if app is closed

### 📚 Documentation

- Comprehensive README.md
- CONTRIBUTING.md guidelines
- API integration guide
- Backend setup instructions
- Troubleshooting guide

---

## [Unreleased]

### 🔮 Planned for v1.1.0

- Push notifications for referral updates
- Consultation search and filters
- Export consultation data (CSV)
- Biometric authentication
- Dark mode support
- Performance improvements
- Additional language support

---

## Version History

- **1.0.0** (2026-05-06) - Initial MVP release
- **0.9.0** (2026-05-05) - Beta testing phase
- **0.8.0** (2026-05-01) - Alpha release
- **0.1.0** (2026-04-15) - Project kickoff

---

## Migration Guides

### Upgrading to 1.0.0

This is the first stable release. No migration needed.

---

## Breaking Changes

None in this release.

---

## Deprecations

None in this release.

---

## Security Updates

- Implemented secure token storage
- Added automatic session timeout
- Enabled HTTPS-only communication

---

## Contributors

- **OpenSulfware Team** - Initial development
- **Community Health Workers** - User feedback and testing

---

**For backend changelog, see [karereach-backend/CHANGELOG.md](../karereach-backend/CHANGELOG.md)**

*Built with ❤️ by OpenSulfware*

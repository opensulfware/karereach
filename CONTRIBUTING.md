# Contributing to KareReach AI

Thank you for your interest in contributing to KareReach AI! This document provides guidelines and instructions for contributing to the Flutter mobile application.

---

## 🤝 Code of Conduct

By participating in this project, you agree to maintain a respectful and inclusive environment for all contributors.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.0+
- Dart 3.0+
- Git
- Android Studio or VS Code with Flutter extensions
- Backend API running locally (see [backend README](../karereach-backend/README.md))

### Setup Development Environment

1. **Fork and clone the repository:**
   ```bash
   git clone https://github.com/YOUR_USERNAME/karereach.git
   cd karereach
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

---

## 📝 Development Workflow

### 1. Create a Feature Branch

```bash
git checkout -b feature/your-feature-name
```

Branch naming conventions:
- `feature/` - New features
- `fix/` - Bug fixes
- `docs/` - Documentation updates
- `refactor/` - Code refactoring
- `test/` - Adding tests

### 2. Make Your Changes

- Write clean, readable code
- Follow Dart style guidelines
- Add comments for complex logic
- Update documentation if needed

### 3. Test Your Changes

```bash
# Run all tests
flutter test

# Run specific test
flutter test test/providers/auth_provider_test.dart

# Check for issues
flutter analyze
```

### 4. Format Your Code

```bash
flutter format lib/
```

### 5. Commit Your Changes

```bash
git add .
git commit -m "feat: add amazing feature"
```

**Commit message format:**
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `style:` - Code style changes (formatting, etc.)
- `refactor:` - Code refactoring
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks

### 6. Push and Create Pull Request

```bash
git push origin feature/your-feature-name
```

Then create a Pull Request on GitHub.

---

## 🎨 Code Style Guidelines

### Dart Style

Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines:

```dart
// ✅ Good
class ConsultationService {
  final ApiService _api;
  
  ConsultationService(this._api);
  
  Future<Consultation> create(Map<String, dynamic> data) async {
    final response = await _api.post('/consultations', data: data);
    return Consultation.fromJson(response.data);
  }
}

// ❌ Bad
class consultationService {
  var api;
  consultationService(api) {
    this.api = api;
  }
  create(data) async {
    var response = await api.post('/consultations', data: data);
    return Consultation.fromJson(response.data);
  }
}
```

### File Organization

```dart
// 1. Imports (grouped and sorted)
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:karereach/app/core/constants.dart';
import 'package:karereach/app/data/models/consultation.dart';

// 2. Constants
const int kMaxRetries = 3;

// 3. Class definition
class MyWidget extends ConsumerWidget {
  // 4. Constructor
  const MyWidget({super.key});
  
  // 5. Methods
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Implementation
  }
}
```

### Widget Structure

```dart
class MyScreen extends ConsumerWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildBody(context, ref),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('My Screen'),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref) {
    return ListView(
      children: [
        _buildHeader(),
        _buildContent(),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      // Implementation
    );
  }

  Widget _buildContent() {
    return Column(
      // Implementation
    );
  }
}
```

---

## 🧪 Testing Guidelines

### Unit Tests

```dart
// test/providers/auth_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('AuthProvider', () {
    test('should authenticate with valid credentials', () async {
      final container = ProviderContainer();
      final authNotifier = container.read(authProvider.notifier);

      final result = await authNotifier.login('0700000000', '123456');

      expect(result, true);
      expect(container.read(authProvider).isAuthenticated, true);
    });

    test('should reject invalid credentials', () async {
      final container = ProviderContainer();
      final authNotifier = container.read(authProvider.notifier);

      final result = await authNotifier.login('wrong', 'wrong');

      expect(result, false);
      expect(container.read(authProvider).isAuthenticated, false);
    });
  });
}
```

### Widget Tests

```dart
// test/widgets/login_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('LoginScreen displays phone and PIN fields', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );

    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('PIN'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
```

---

## 📚 Documentation

### Code Comments

```dart
/// Service for managing consultations.
///
/// Handles creation, retrieval, and synchronization of consultations
/// with the backend API and local database.
class ConsultationService {
  /// Creates a new consultation.
  ///
  /// Saves the consultation to the local database first, then attempts
  /// to sync with the backend if online.
  ///
  /// Returns the created [Consultation] with server-assigned ID.
  Future<Consultation> create(Consultation consultation) async {
    // Implementation
  }
}
```

### README Updates

When adding new features, update:
- Main README.md
- Relevant documentation in `docs/`
- Code comments and docstrings

---

## 🐛 Bug Reports

### Before Submitting

1. Check if the bug has already been reported
2. Try to reproduce on latest version
3. Gather relevant information

### Bug Report Template

```markdown
**Describe the bug**
A clear description of what the bug is.

**To Reproduce**
Steps to reproduce:
1. Go to '...'
2. Click on '...'
3. See error

**Expected behavior**
What you expected to happen.

**Screenshots**
If applicable, add screenshots.

**Environment:**
- Device: [e.g. Pixel 6]
- OS: [e.g. Android 13]
- App Version: [e.g. 1.0.0]

**Additional context**
Any other relevant information.
```

---

## ✨ Feature Requests

### Feature Request Template

```markdown
**Is your feature request related to a problem?**
A clear description of the problem.

**Describe the solution you'd like**
What you want to happen.

**Describe alternatives you've considered**
Other solutions you've thought about.

**Additional context**
Any other relevant information.
```

---

## 🔍 Code Review Process

### What We Look For

1. **Functionality**: Does it work as intended?
2. **Code Quality**: Is it clean and maintainable?
3. **Tests**: Are there adequate tests?
4. **Documentation**: Is it well-documented?
5. **Performance**: Is it efficient?
6. **Security**: Are there any security concerns?

### Review Checklist

- [ ] Code follows style guidelines
- [ ] Tests pass (`flutter test`)
- [ ] No analyzer warnings (`flutter analyze`)
- [ ] Code is formatted (`flutter format`)
- [ ] Documentation is updated
- [ ] Commit messages are clear
- [ ] No breaking changes (or documented)

---

## 🎯 Areas for Contribution

### High Priority

- [ ] Unit tests for providers
- [ ] Widget tests for screens
- [ ] Integration tests for flows
- [ ] Performance optimization
- [ ] Accessibility improvements

### Medium Priority

- [ ] Additional language translations
- [ ] Dark mode support
- [ ] Biometric authentication
- [ ] Export functionality
- [ ] Search and filters

### Low Priority

- [ ] UI animations
- [ ] Custom themes
- [ ] Advanced settings
- [ ] Analytics integration

---

## 📞 Getting Help

- **Questions**: Open a GitHub Discussion
- **Bugs**: Open a GitHub Issue
- **Chat**: Join our community (link TBD)
- **Email**: dev@opensulfware.org

---

## 🙏 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Project documentation

---

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

**Thank you for contributing to KareReach AI!** 🎉

*Together, we're building technology for the communities that need it most.*

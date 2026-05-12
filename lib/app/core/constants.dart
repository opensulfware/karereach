/// Core application constants
library;

/// API Configuration
/// For Chrome/web or iOS simulator: http://localhost:8000/api/v1
/// For Android emulator:            http://10.0.0.0:8000/api/v1
/// For physical device (same WiFi): http://192.000.0.000:8000/api/v1
const String kApiBaseUrl = 'http://192.000.0.000:8000/api/v1';

const Duration kApiTimeout = Duration(seconds: 10);

/// Session Configuration
const Duration kSessionTimeout = Duration(hours: 8);

/// Consultation Configuration
const int kMaxImagesPerConsultation = 3;
const int kMaxImageSizeBytes = 5 * 1024 * 1024; // 5MB
const List<String> kAllowedImageMimeTypes = [
  'image/jpeg',
  'image/png',
  'image/webp',
];

/// Offline Configuration
const int kMaxCachedConsultations = 50;

/// Symptom Checklist
const List<String> kSymptomOptions = [
  'Fever',
  'Cough',
  'Rash',
  'Pain',
  'Swelling',
  'Wounds',
  'Eye issues',
  'Breathing difficulty',
];

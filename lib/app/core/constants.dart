/// Core application constants
library;

/// API Configuration
/// For Android emulator, use 10.0.2.2 instead of localhost
const String kApiBaseUrl = 'http://10.0.2.2:8000/api/v1';
const Duration kApiTimeout = Duration(seconds: 60);

/// Session Configuration
const Duration kSessionTimeout = Duration(hours: 8);

/// Consultation Configuration
const int kMaxImagesPerConsultation = 3;
const int kMaxImageSizeBytes = 5 * 1024 * 1024; // 5MB
const List<String> kAllowedImageMimeTypes = ['image/jpeg', 'image/png', 'image/webp'];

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

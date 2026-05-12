/// Consultation model
class Consultation {
  final String id;
  final String chiefComplaint;
  final int patientAge;
  final String patientSex;
  final String duration;
  final List<String> symptoms;
  final String? notes;
  final List<String> imagePaths;
  final DateTime createdAt;
  final AIResult? aiResult;

  const Consultation({
    required this.id,
    required this.chiefComplaint,
    required this.patientAge,
    required this.patientSex,
    required this.duration,
    required this.symptoms,
    this.notes,
    required this.imagePaths,
    required this.createdAt,
    this.aiResult,
  });

  Consultation copyWith({
    String? id,
    String? chiefComplaint,
    int? patientAge,
    String? patientSex,
    String? duration,
    List<String>? symptoms,
    String? notes,
    List<String>? imagePaths,
    DateTime? createdAt,
    AIResult? aiResult,
  }) {
    return Consultation(
      id: id ?? this.id,
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      patientAge: patientAge ?? this.patientAge,
      patientSex: patientSex ?? this.patientSex,
      duration: duration ?? this.duration,
      symptoms: symptoms ?? this.symptoms,
      notes: notes ?? this.notes,
      imagePaths: imagePaths ?? this.imagePaths,
      createdAt: createdAt ?? this.createdAt,
      aiResult: aiResult ?? this.aiResult,
    );
  }

  /// Convert to API format
  Map<String, dynamic> toApiJson() {
    return {
      'patient_age': patientAge,
      'patient_sex': patientSex.toLowerCase(),
      'chief_complaint': chiefComplaint,
      'duration': duration,
      'symptoms': symptoms.map((s) => s.toLowerCase()).toList(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Convert from API format
  factory Consultation.fromApiJson(Map<String, dynamic> json) {
    return Consultation(
      id: json['id'].toString(),
      chiefComplaint: json['chief_complaint'],
      patientAge: json['patient_age'],
      patientSex: _capitalize(json['patient_sex']),
      duration: _parseDurationFromDays(json['duration_days'] ?? 1),
      symptoms: (json['symptoms'] as List)
          .map((s) => _capitalize(s.toString()))
          .toList(),
      notes: json['notes'],
      imagePaths: [], // Images come separately
      createdAt: DateTime.parse(json['created_at']),
      aiResult: json['ai_result'] != null
          ? AIResult.fromApiJson(json['ai_result'])
          : null,
    );
  }

  static String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static String _parseDurationFromDays(int days) {
    if (days <= 1) return 'Less than 24 hours';
    if (days <= 3) return '1-3 days';
    if (days <= 7) return '4-7 days';
    return 'More than 1 week';
  }
}

/// AI Result model
class AIResult {
  final String riskLevel; // 'low', 'urgent', 'emergency'
  final List<String> probableConditions;
  final String nextAction;
  final String clinicalNotes;
  final List<String> redFlags;

  const AIResult({
    required this.riskLevel,
    required this.probableConditions,
    required this.nextAction,
    required this.clinicalNotes,
    required this.redFlags,
  });

  /// Convert from API format
  factory AIResult.fromApiJson(Map<String, dynamic> json) {
    return AIResult(
      riskLevel: json['risk_level'],
      probableConditions: List<String>.from(json['probable_conditions'] ?? []),
      nextAction: json['next_action'] ?? '',
      clinicalNotes: json['clinical_notes'] ?? '',
      redFlags: List<String>.from(json['red_flags'] ?? []),
    );
  }
}

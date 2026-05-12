import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:karereach/app/data/models/consultation.dart';
import 'package:karereach/app/data/datasources/local/database_helper.dart';
import 'package:karereach/app/data/services/api_service.dart';

/// Consultation list provider
final consultationsProvider =
    StateNotifierProvider<
      ConsultationsNotifier,
      AsyncValue<List<Consultation>>
    >((ref) {
      return ConsultationsNotifier();
    });

class ConsultationsNotifier
    extends StateNotifier<AsyncValue<List<Consultation>>> {
  ConsultationsNotifier() : super(const AsyncValue.loading()) {
    _loadConsultations();
  }

  final _db = DatabaseHelper.instance;
  final _api = ApiService.instance;

  /// Load consultations from database
  Future<void> _loadConsultations() async {
    try {
      final consultations = await _db.getConsultations();
      state = AsyncValue.data(consultations);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Add a new consultation — returns the server ID if synced, local ID otherwise
  Future<String> addConsultation(Consultation consultation) async {
    try {
      // Save to local database first
      await _db.insertConsultation(consultation);

      // Try to sync to backend
      try {
        final response = await _api.createConsultation(
          consultation.toApiJson(),
        );
        final data = response['data'] as Map<String, dynamic>;
        final serverConsultation = Consultation.fromApiJson(data);

        // Update local with server record
        if (serverConsultation.id != consultation.id) {
          await _db.insertConsultation(serverConsultation);
        }

        await _loadConsultations();
        return serverConsultation.id; // Return server ID for AI analysis
      } catch (e) {
        // Offline — keep local ID
      }

      await _loadConsultations();
      return consultation.id;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  /// Update consultation with AI result
  Future<void> updateConsultationWithAI(String id, AIResult aiResult) async {
    try {
      // Trigger AI analysis on backend
      await _api.analyzeConsultation(id);

      // Fetch the result
      final response = await _api.getAIResult(id);
      final data = response['data'] as Map<String, dynamic>;
      final serverAiResult = AIResult.fromApiJson(data);

      // Update local database
      await _db.updateConsultationWithAI(id, serverAiResult);
      await _loadConsultations();
    } catch (e) {
      // If API fails, use the provided aiResult (dummy/offline mode)
      await _db.updateConsultationWithAI(id, aiResult);
      await _loadConsultations();
    }
  }

  /// Get consultation by ID
  Consultation? getById(String id) {
    return state.when(
      data: (consultations) {
        try {
          return consultations.firstWhere((c) => c.id == id);
        } catch (e) {
          return null;
        }
      },
      loading: () => null,
      error: (_, _) => null,
    );
  }

  /// Refresh consultations
  Future<void> refresh() async {
    await _loadConsultations();
  }

  /// Sync offline consultations to backend
  Future<void> syncOfflineConsultations() async {
    try {
      // Get all consultations from local DB
      final consultations = await _db.getConsultations();

      // Filter consultations that might not be synced
      // (In a real implementation, you'd track sync status)
      final toSync = consultations
          .where((c) => c.aiResult == null) // Example: sync incomplete ones
          .toList();

      if (toSync.isEmpty) return;

      // Convert to API format
      final data = toSync.map((c) => c.toApiJson()).toList();

      // Sync to backend
      final response = await _api.syncOfflineConsultations(data);

      // Update local database with synced consultations
      final responseData = response['data'] as Map<String, dynamic>;
      final synced = responseData['synced'] as List<dynamic>;
      for (final item in synced) {
        final serverConsultation = Consultation.fromApiJson(
          item as Map<String, dynamic>,
        );
        await _db.insertConsultation(serverConsultation);
      }

      await _loadConsultations();
    } catch (e) {
      // Sync failed, will retry later
      // Don't throw error to avoid disrupting user experience
    }
  }
}

/// Dummy AI analysis service
class AIAnalysisService {
  /// Simulate AI analysis with dummy data
  static Future<AIResult> analyzeConsultation(Consultation consultation) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Generate dummy AI result based on symptoms
    final hasEmergencySymptoms = consultation.symptoms.any(
      (s) =>
          s.toLowerCase().contains('breathing') ||
          s.toLowerCase().contains('pain'),
    );
    final hasUrgentSymptoms = consultation.symptoms.any(
      (s) =>
          s.toLowerCase().contains('fever') ||
          s.toLowerCase().contains('cough'),
    );

    String riskLevel;
    List<String> conditions;
    String nextAction;
    List<String> redFlags;

    if (hasEmergencySymptoms) {
      riskLevel = 'emergency';
      conditions = [
        'Acute respiratory distress',
        'Possible cardiac event',
        'Severe infection',
      ];
      nextAction = 'IMMEDIATE REFERRAL to emergency facility';
      redFlags = [
        'Difficulty breathing',
        'Severe chest pain',
        'Altered consciousness',
      ];
    } else if (hasUrgentSymptoms) {
      riskLevel = 'urgent';
      conditions = [
        'Upper respiratory infection',
        'Viral fever',
        'Bacterial infection (possible)',
      ];
      nextAction = 'Refer to health facility within 24 hours';
      redFlags = [
        'High fever (>39°C)',
        'Persistent cough',
        'Dehydration signs',
      ];
    } else {
      riskLevel = 'low';
      conditions = [
        'Minor ailment',
        'Self-limiting condition',
        'Observation recommended',
      ];
      nextAction = 'Home care with monitoring. Return if symptoms worsen.';
      redFlags = [];
    }

    return AIResult(
      riskLevel: riskLevel,
      probableConditions: conditions,
      nextAction: nextAction,
      clinicalNotes:
          'Based on the reported symptoms: ${consultation.symptoms.join(", ")}. '
          'Patient age: ${consultation.patientAge} years, Sex: ${consultation.patientSex}. '
          'Chief complaint: ${consultation.chiefComplaint}. '
          'Duration: ${consultation.duration}.',
      redFlags: redFlags,
    );
  }
}

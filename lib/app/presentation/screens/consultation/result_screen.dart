import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:karereach/app/core/theme.dart';
import 'package:karereach/app/data/models/consultation.dart';
import 'package:karereach/app/providers/consultation_provider.dart';
import 'package:karereach/app/presentation/screens/home/home_shell.dart';
import 'package:karereach/app/presentation/screens/referral/referral_slip_screen.dart';

class ResultScreen extends ConsumerWidget {
  final String consultationId;

  const ResultScreen({super.key, required this.consultationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consultationsAsync = ref.watch(consultationsProvider);

    return consultationsAsync.when(
      data: (consultations) {
        final consultation = consultations.firstWhere(
          (c) => c.id == consultationId,
          orElse: () => throw Exception('Consultation not found'),
        );

        if (consultation.aiResult == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Result')),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Processing AI analysis...'),
                ],
              ),
            ),
          );
        }

        return _buildResultScreen(context, ref, consultation);
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: AppTheme.riskEmergency,
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load consultation',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(consultationsProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultScreen(
    BuildContext context,
    WidgetRef ref,
    Consultation consultation,
  ) {
    final aiResult = consultation.aiResult!;
    final riskColor = AppTheme.getRiskColor(aiResult.riskLevel);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('AI Analysis Result'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            // Navigate back to home and reset to home tab
            ref.read(bottomNavIndexProvider.notifier).state = 0;
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Risk Badge
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: riskColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: riskColor.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getRiskIcon(aiResult.riskLevel),
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    aiResult.riskLevel.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Patient Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Patient Information',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _InfoRow(
                    label: 'Age',
                    value: '${consultation.patientAge} years',
                  ),
                  _InfoRow(label: 'Sex', value: consultation.patientSex),
                  _InfoRow(label: 'Duration', value: consultation.duration),
                  _InfoRow(
                    label: 'Chief Complaint',
                    value: consultation.chiefComplaint,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Probable Conditions
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.medical_information_rounded,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Probable Conditions',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  ...aiResult.probableConditions.map(
                    (condition) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 8,
                            color: AppTheme.accent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              condition,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Next Action
          Card(
            color: const Color(0xFFFFF8E1), // warm amber tint
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFFE65100),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Recommended Action',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFE65100),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    aiResult.nextAction,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Clinical Notes
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notes_rounded, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Clinical Notes',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    aiResult.clinicalNotes,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),

          // Red Flags
          if (aiResult.redFlags.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              color: const Color(0xFFFFEBEE), // clean light red
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_rounded,
                          color: Color(0xFFD32F2F),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Red Flags',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFD32F2F),
                              ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    ...aiResult.redFlags.map(
                      (flag) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_rounded,
                              size: 16,
                              color: Color(0xFFD32F2F),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                flag,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 32),

          // Action Buttons
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        ReferralSlipScreen(consultationId: consultationId),
                  ),
                );
              },
              icon: const Icon(Icons.description_rounded),
              label: const Text(
                'Generate Referral Slip',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                ref.read(bottomNavIndexProvider.notifier).state = 0;
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.home_rounded),
              label: const Text(
                'Back to Home',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  IconData _getRiskIcon(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return Icons.check_circle_rounded;
      case 'urgent':
        return Icons.warning_rounded;
      case 'emergency':
        return Icons.emergency_rounded;
      default:
        return Icons.info_rounded;
    }
  }
}

// Info Row Widget
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

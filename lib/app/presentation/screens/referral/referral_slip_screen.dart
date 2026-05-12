import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:karereach/app/core/theme.dart';
import 'package:karereach/app/data/services/pdf_service.dart';
import 'package:karereach/app/providers/consultation_provider.dart';
import 'package:karereach/app/providers/auth_provider.dart';

class ReferralSlipScreen extends ConsumerStatefulWidget {
  final String consultationId;

  const ReferralSlipScreen({super.key, required this.consultationId});

  @override
  ConsumerState<ReferralSlipScreen> createState() => _ReferralSlipScreenState();
}

class _ReferralSlipScreenState extends ConsumerState<ReferralSlipScreen> {
  bool _isGenerating = false;
  bool _isSharing = false;

  Future<void> _generateAndPreview() async {
    setState(() => _isGenerating = true);

    try {
      final consultation = ref
          .read(consultationsProvider.notifier)
          .getById(widget.consultationId);
      final authState = ref.read(authProvider);

      if (consultation == null) {
        throw Exception('Consultation not found');
      }

      final pdf = await PdfService.generateReferralSlip(
        consultation: consultation,
        chwName: authState.userName ?? 'Unknown CHW',
        chwPhone: authState.userPhone ?? 'N/A',
        region: authState.userRegion ?? 'Unknown',
      );

      if (mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => Scaffold(
              appBar: AppBar(title: const Text('Referral Slip Preview')),
              body: PdfPreview(
                build: (format) => pdf.save(),
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: AppTheme.riskEmergency,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _shareReferralSlip() async {
    setState(() => _isSharing = true);

    try {
      final consultation = ref
          .read(consultationsProvider.notifier)
          .getById(widget.consultationId);
      final authState = ref.read(authProvider);

      if (consultation == null) {
        throw Exception('Consultation not found');
      }

      final pdf = await PdfService.generateReferralSlip(
        consultation: consultation,
        chwName: authState.userName ?? 'Unknown CHW',
        chwPhone: authState.userPhone ?? 'N/A',
        region: authState.userRegion ?? 'Unknown',
      );

      // Save to temporary file
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/referral_${consultation.id}.pdf');
      await file.writeAsBytes(await pdf.save());

      // Share
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Medical Referral Slip - ${consultation.chiefComplaint}',
        text: 'Referral slip from KareReach AI',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share: $e'),
            backgroundColor: AppTheme.riskEmergency,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final consultation = ref
        .watch(consultationsProvider.notifier)
        .getById(widget.consultationId);

    if (consultation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Referral Slip')),
        body: const Center(child: Text('Consultation not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Generate Referral Slip')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.description_rounded,
                      size: 40,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Medical Referral Slip',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Generate a professional referral document with patient information, AI assessment, and your CHW details',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // What's Included
          Text(
            'What\'s Included',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildFeatureItem(
            Icons.person_rounded,
            'Patient Information',
            'Age, sex, chief complaint, symptoms',
          ),
          _buildFeatureItem(
            Icons.psychology_rounded,
            'AI Assessment',
            'Risk level, conditions, recommended action',
          ),
          _buildFeatureItem(
            Icons.badge_rounded,
            'CHW Details',
            'Your name, phone, region, and timestamp',
          ),
          _buildFeatureItem(
            Icons.qr_code_rounded,
            'QR Code',
            'Unique consultation identifier',
          ),
          const SizedBox(height: 32),

          // Preview Button
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateAndPreview,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.visibility_rounded),
              label: Text(
                _isGenerating ? 'Generating...' : 'Preview PDF',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Share Button
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _isSharing ? null : _shareReferralSlip,
              icon: _isSharing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.primary,
                        ),
                      ),
                    )
                  : const Icon(Icons.share_rounded),
              label: Text(
                _isSharing ? 'Sharing...' : 'Share via WhatsApp',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primary, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

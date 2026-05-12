import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:karereach/app/data/models/consultation.dart';

class PdfService {
  /// Generate referral slip PDF
  static Future<pw.Document> generateReferralSlip({
    required Consultation consultation,
    required String chwName,
    required String chwPhone,
    required String region,
  }) async {
    final pdf = pw.Document();

    // Load logo font
    final boldFont = await PdfGoogleFonts.robotoMedium();
    final regularFont = await PdfGoogleFonts.robotoRegular();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(boldFont, regularFont),
              pw.SizedBox(height: 24),

              // Title
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#0F6E56'),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(8),
                  ),
                ),
                child: pw.Text(
                  'MEDICAL REFERRAL SLIP',
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 18,
                    color: PdfColors.white,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.SizedBox(height: 24),

              // Patient Information
              _buildSection(
                'Patient Information',
                [
                  _buildInfoRow(
                    'Age',
                    '${consultation.patientAge} years',
                    regularFont,
                    boldFont,
                  ),
                  _buildInfoRow(
                    'Sex',
                    consultation.patientSex,
                    regularFont,
                    boldFont,
                  ),
                  _buildInfoRow(
                    'Chief Complaint',
                    consultation.chiefComplaint,
                    regularFont,
                    boldFont,
                  ),
                  _buildInfoRow(
                    'Duration',
                    consultation.duration,
                    regularFont,
                    boldFont,
                  ),
                ],
                boldFont,
                regularFont,
              ),
              pw.SizedBox(height: 16),

              // Symptoms
              _buildSection(
                'Reported Symptoms',
                [
                  pw.Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: consultation.symptoms
                        .map(
                          (symptom) => pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: pw.BoxDecoration(
                              color: PdfColor.fromHex(
                                '#5DCAA5',
                              ).flatten(background: PdfColors.white),
                              borderRadius: const pw.BorderRadius.all(
                                pw.Radius.circular(12),
                              ),
                              border: pw.Border.all(
                                color: PdfColor.fromHex('#5DCAA5'),
                                width: 1,
                              ),
                            ),
                            child: pw.Text(
                              symptom,
                              style: pw.TextStyle(
                                font: regularFont,
                                fontSize: 10,
                                color: PdfColor.fromHex('#0F6E56'),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                boldFont,
                regularFont,
              ),

              // AI Assessment
              if (consultation.aiResult != null) ...[
                pw.SizedBox(height: 16),
                _buildAIAssessment(
                  consultation.aiResult!,
                  boldFont,
                  regularFont,
                ),
              ],

              pw.Spacer(),

              // CHW Information
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 12),
              _buildCHWInfo(
                chwName,
                chwPhone,
                region,
                consultation.createdAt,
                regularFont,
                boldFont,
              ),

              // QR Code
              pw.SizedBox(height: 16),
              pw.Center(
                child: pw.BarcodeWidget(
                  data: 'KAREREACH-${consultation.id}',
                  barcode: pw.Barcode.qrCode(),
                  width: 80,
                  height: 80,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  'Consultation ID: ${consultation.id}',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _buildHeader(pw.Font boldFont, pw.Font regularFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'KareReach AI',
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 24,
                color: PdfColor.fromHex('#0F6E56'),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Community Health Worker Portal',
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 10,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
        pw.Container(
          width: 60,
          height: 60,
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#0F6E56'),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
          ),
          child: pw.Center(
            child: pw.Icon(
              const pw.IconData(0xe57f), // medical_services icon
              size: 36,
              color: PdfColors.white,
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildSection(
    String title,
    List<pw.Widget> children,
    pw.Font boldFont,
    pw.Font regularFont,
  ) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 14,
              color: PdfColor.fromHex('#0F6E56'),
            ),
          ),
          pw.SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(
    String label,
    String value,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 11,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 11,
                color: PdfColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildAIAssessment(
    AIResult aiResult,
    pw.Font boldFont,
    pw.Font regularFont,
  ) {
    final riskColor = _getRiskColor(aiResult.riskLevel);

    return pw.Column(
      children: [
        // Risk Badge
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: pw.BoxDecoration(
                      color: riskColor,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(12),
                      ),
                    ),
                    child: pw.Text(
                      'RISK LEVEL: ${aiResult.riskLevel.toUpperCase()}',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 12,
                        color: PdfColors.white,
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Text(
                'Probable Conditions:',
                style: pw.TextStyle(font: boldFont, fontSize: 11),
              ),
              pw.SizedBox(height: 6),
              ...aiResult.probableConditions.map(
                (condition) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4, left: 12),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('• ', style: pw.TextStyle(font: regularFont)),
                      pw.Expanded(
                        child: pw.Text(
                          condition,
                          style: pw.TextStyle(font: regularFont, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Text(
                'Recommended Action:',
                style: pw.TextStyle(font: boldFont, fontSize: 11),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                aiResult.nextAction,
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 11,
                  color: riskColor,
                ),
              ),
              if (aiResult.redFlags.isNotEmpty) ...[
                pw.SizedBox(height: 12),
                pw.Text(
                  'Red Flags:',
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 11,
                    color: PdfColor.fromHex('#A32D2D'),
                  ),
                ),
                pw.SizedBox(height: 6),
                ...aiResult.redFlags.map(
                  (flag) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 4, left: 12),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('⚠ ', style: pw.TextStyle(font: regularFont)),
                        pw.Expanded(
                          child: pw.Text(
                            flag,
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 10,
                              color: PdfColor.fromHex('#A32D2D'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildCHWInfo(
    String chwName,
    String chwPhone,
    String region,
    DateTime createdAt,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Community Health Worker',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 11,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(chwName, style: pw.TextStyle(font: boldFont, fontSize: 12)),
        pw.Text(
          '$chwPhone • $region',
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Date: ${DateFormat('MMMM dd, yyyy HH:mm').format(createdAt)}',
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),
      ],
    );
  }

  static PdfColor _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return PdfColor.fromHex('#3B6D11');
      case 'urgent':
        return PdfColor.fromHex('#BA7517');
      case 'emergency':
        return PdfColor.fromHex('#A32D2D');
      default:
        return PdfColors.grey;
    }
  }
}

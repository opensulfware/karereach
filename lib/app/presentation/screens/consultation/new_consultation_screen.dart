import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:karereach/app/core/constants.dart';
import 'package:karereach/app/core/theme.dart';
import 'package:karereach/app/data/models/consultation.dart';
import 'package:karereach/app/providers/consultation_provider.dart';
import 'package:karereach/app/providers/connectivity_provider.dart';
import 'package:karereach/app/presentation/screens/consultation/result_screen.dart';
import 'package:karereach/app/presentation/widgets/offline_banner.dart';
import 'package:karereach/app/presentation/widgets/voice_input_button.dart';

class NewConsultationScreen extends ConsumerStatefulWidget {
  const NewConsultationScreen({super.key});

  @override
  ConsumerState<NewConsultationScreen> createState() =>
      _NewConsultationScreenState();
}

class _NewConsultationScreenState extends ConsumerState<NewConsultationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _complaintController = TextEditingController();
  final _ageController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedSex = 'Male';
  String _selectedDuration = 'Less than 24 hours';
  final Set<String> _selectedSymptoms = {};
  final List<XFile> _selectedImages = [];
  bool _isSubmitting = false;

  final _imagePicker = ImagePicker();

  @override
  void dispose() {
    _complaintController.dispose();
    _ageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_selectedImages.length >= kMaxImagesPerConsultation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum $kMaxImagesPerConsultation images allowed'),
          backgroundColor: AppTheme.riskUrgent,
        ),
      );
      return;
    }

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        final fileSize = await image.length();
        if (fileSize > kMaxImageSizeBytes) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Image size must be less than 5MB'),
                backgroundColor: AppTheme.riskEmergency,
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: AppTheme.riskEmergency,
          ),
        );
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _submitConsultation() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one symptom'),
          backgroundColor: AppTheme.riskUrgent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Create consultation
      final consultation = Consultation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chiefComplaint: _complaintController.text,
        patientAge: int.parse(_ageController.text),
        patientSex: _selectedSex,
        duration: _selectedDuration,
        symptoms: _selectedSymptoms.toList(),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        imagePaths: _selectedImages.map((img) => img.path).toList(),
        createdAt: DateTime.now(),
      );

      // Add to provider — returns the server ID (or local ID if offline)
      final consultationId = await ref
          .read(consultationsProvider.notifier)
          .addConsultation(consultation);

      // Simulate AI analysis
      final aiResult = await AIAnalysisService.analyzeConsultation(
        consultation,
      );

      // Update consultation with AI result using the correct ID
      await ref
          .read(consultationsProvider.notifier)
          .updateConsultationWithAI(consultationId, aiResult);

      if (mounted) {
        setState(() => _isSubmitting = false);

        // Navigate to result screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResultScreen(consultationId: consultationId),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save consultation: $e'),
            backgroundColor: AppTheme.riskEmergency,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _submitConsultation,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('New Consultation'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Offline Banner
          const OfflineBanner(),

          // Form Content
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Chief Complaint
                  Text(
                    'Chief Complaint',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _complaintController,
                    decoration: const InputDecoration(
                      hintText: 'What is the main problem?',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the chief complaint';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Patient Details
                  Text(
                    'Patient Details',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ageController,
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            hintText: 'Years',
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Required';
                            }
                            final age = int.tryParse(value);
                            if (age == null || age < 0 || age > 120) {
                              return 'Invalid age';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedSex,
                          decoration: const InputDecoration(
                            labelText: 'Sex',
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: ['Male', 'Female', 'Other']
                              .map(
                                (sex) => DropdownMenuItem(
                                  value: sex,
                                  child: Text(sex),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedSex = value!);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Duration
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDuration,
                    decoration: const InputDecoration(
                      labelText: 'Duration of Symptoms',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items:
                        [
                              'Less than 24 hours',
                              '1-3 days',
                              '4-7 days',
                              'More than 1 week',
                            ]
                            .map(
                              (duration) => DropdownMenuItem(
                                value: duration,
                                child: Text(duration),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      setState(() => _selectedDuration = value!);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Symptoms
                  Text(
                    'Symptoms',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kSymptomOptions.map((symptom) {
                      final isSelected = _selectedSymptoms.contains(symptom);
                      return FilterChip(
                        label: Text(symptom),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedSymptoms.add(symptom);
                            } else {
                              _selectedSymptoms.remove(symptom);
                            }
                          });
                        },
                        selectedColor: AppTheme.accent,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Images
                  Text(
                    'Images (Optional)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_selectedImages.isNotEmpty)
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(_selectedImages[index].path),
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => _removeImage(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: AppTheme.riskEmergency,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: const Text('Camera'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded),
                          label: const Text('Gallery'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Notes
                  Text(
                    'Additional Notes (Optional)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      hintText: 'Any additional observations...',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 16),

                  // Voice Input Button
                  Center(
                    child: VoiceInputButton(
                      onResult: (text) {
                        // Append voice input to notes
                        final currentText = _notesController.text;
                        if (currentText.isEmpty) {
                          _notesController.text = text;
                        } else {
                          _notesController.text = '$currentText $text';
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: (_isSubmitting || !isOnline)
                          ? null
                          : _submitConsultation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOnline
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isOnline
                                      ? Icons.psychology_rounded
                                      : Icons.cloud_off_rounded,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isOnline
                                      ? 'Analyze with AI'
                                      : 'Offline - AI Disabled',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

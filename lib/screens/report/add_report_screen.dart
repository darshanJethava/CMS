import 'package:flutter/material.dart';
import '../../services/doctor_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Doctor screen — add a medical report for an appointment
class AddReportScreen extends StatefulWidget {
  final String appointmentId;

  const AddReportScreen({super.key, required this.appointmentId});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _service = DoctorService();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final titleErr = AppValidators.validateRequired(_titleCtrl.text, 'Title');
    final descErr =
        AppValidators.validateRequired(_descCtrl.text, 'Description');

    if (titleErr != null || descErr != null) {
      setState(() => _error = titleErr ?? descErr);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await _service.addReport(widget.appointmentId, {
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
      });

      if (mounted) {
        AppHelpers.showSnack(context, 'Report submitted successfully!');
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Medical Report',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.successColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(
                    color: AppColors.successColor.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.description_outlined,
                      color: AppColors.successColor, size: 18),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Provide a clinical summary or diagnosis report for this appointment.',
                      style: TextStyle(
                          color: AppColors.successColor,
                          fontSize: 13,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Report Title', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              controller: _titleCtrl,
              label: 'Title',
              hint: 'e.g. Blood Test Results',
              prefixIcon: const Icon(Icons.title_rounded,
                  color: AppColors.textSecondary, size: 20),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Description / Findings', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              controller: _descCtrl,
              label: 'Description',
              hint: 'Provide detailed findings or diagnosis...',
              maxLines: 6,
              prefixIcon: const Icon(Icons.article_outlined,
                  color: AppColors.textSecondary, size: 20),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.errorColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(
                      color: AppColors.errorColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.errorColor, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(_error!,
                          style: const TextStyle(
                              color: AppColors.errorColor, fontSize: 13)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            PrimaryButton(
              label: 'Submit Report',
              onPressed: _submit,
              isLoading: _isLoading,
              icon: Icons.upload_file_rounded,
            ),
          ],
        ),
      ),
    );
  }
}


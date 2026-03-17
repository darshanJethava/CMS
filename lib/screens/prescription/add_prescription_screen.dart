import 'package:flutter/material.dart';
import '../../models/prescription_model.dart';
import '../../services/doctor_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Doctor screen — add prescription to an appointment
class AddPrescriptionScreen extends StatefulWidget {
  final String appointmentId;

  const AddPrescriptionScreen({super.key, required this.appointmentId});

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _service = DoctorService();
  final _notesCtrl = TextEditingController();

  // Each medicine entry has 3 fields
  final List<_MedicineRow> _medicines = [_MedicineRow()];

  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _notesCtrl.dispose();
    for (final m in _medicines) {
      m.dispose();
    }
    super.dispose();
  }

  void _addMedicineRow() {
    setState(() => _medicines.add(_MedicineRow()));
  }

  void _removeMedicineRow(int index) {
    if (_medicines.length > 1) {
      _medicines[index].dispose();
      setState(() => _medicines.removeAt(index));
    }
  }

  Future<void> _submit() async {
    // Validate all medicine name fields are filled
    for (final m in _medicines) {
      if (m.nameCtrl.text.trim().isEmpty) {
        setState(() => _error = 'Please fill in all medicine names.');
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final medicines = _medicines
          .map((m) => MedicineEntry(
                name: m.nameCtrl.text.trim(),
                dosage: m.dosageCtrl.text.trim(),
                frequency: m.freqCtrl.text.trim(),
              ).toJson())
          .toList();

      await _service.addPrescription(widget.appointmentId, {
        'medicines': medicines,
        if (_notesCtrl.text.trim().isNotEmpty) 'notes': _notesCtrl.text.trim(),
      });

      if (mounted) {
        AppHelpers.showSnack(context, 'Prescription added successfully!');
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
        title: const Text('Add Prescription',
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
            const Text('Medicines', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            const Text('Add one or more medicines with dosage and frequency.',
                style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.md),
            // Medicine rows
            ...List.generate(_medicines.length, (i) {
              final m = _medicines[i];
              return _MedicineRowWidget(
                row: m,
                index: i,
                showDelete: _medicines.length > 1,
                onDelete: () => _removeMedicineRow(i),
              );
            }),
            // Add medicine button
            TextButton.icon(
              onPressed: _addMedicineRow,
              icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
              label: const Text('Add Another Medicine',
                  style: TextStyle(color: AppColors.primary)),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Additional Notes', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              controller: _notesCtrl,
              label: 'Notes (optional)',
              hint: 'Any special instructions...',
              maxLines: 3,
              prefixIcon: const Icon(Icons.notes_rounded,
                  color: AppColors.textSecondary, size: 20),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.errorColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border:
                      Border.all(color: AppColors.errorColor.withValues(alpha: 0.3)),
                ),
                child: Text(_error!,
                    style: const TextStyle(
                        color: AppColors.errorColor, fontSize: 13)),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            PrimaryButton(
              label: 'Save Prescription',
              onPressed: _submit,
              isLoading: _isLoading,
              icon: Icons.save_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

/// Holds controllers for a single medicine entry
class _MedicineRow {
  final nameCtrl = TextEditingController();
  final dosageCtrl = TextEditingController();
  final freqCtrl = TextEditingController();

  void dispose() {
    nameCtrl.dispose();
    dosageCtrl.dispose();
    freqCtrl.dispose();
  }
}

/// UI row for a single medicine entry
class _MedicineRowWidget extends StatelessWidget {
  final _MedicineRow row;
  final int index;
  final bool showDelete;
  final VoidCallback onDelete;

  const _MedicineRowWidget({
    required this.row,
    required this.index,
    required this.showDelete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Medicine ${index + 1}',
                  style: AppTextStyles.label
                      .copyWith(color: AppColors.primary)),
              const Spacer(),
              if (showDelete)
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.remove_circle_outline,
                      color: AppColors.errorColor, size: 20),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: row.nameCtrl,
            label: 'Medicine Name',
            hint: 'e.g. Paracetamol',
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: row.dosageCtrl,
                  label: 'Dosage',
                  hint: 'e.g. 500mg',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  controller: row.freqCtrl,
                  label: 'Frequency',
                  hint: 'e.g. Twice daily',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


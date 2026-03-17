import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../services/appointment_service.dart';
import '../../services/doctor_storage_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Screen for a patient to book a new appointment.
/// Doctors are selected from a local cache (populated when admin creates doctors).
/// This avoids API permission issues since patients can't access admin endpoints.
class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _appointmentService = AppointmentService();
  final _doctorStorage = DoctorStorageService();

  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  List<Map<String, String>> _doctors = [];
  String? _selectedDoctorId;
  bool _isLoadingDoctors = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Load doctors from local cache (no API call)
    _loadCachedDoctors();
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  /// Load doctors from local storage (cached when admin creates them)
  Future<void> _loadCachedDoctors() async {
    setState(() => _isLoadingDoctors = true);
    try {
      final doctors = await _doctorStorage.getDoctors();
      setState(() {
        _doctors = doctors;
        // Auto-select first doctor if available
        _selectedDoctorId = doctors.isNotEmpty ? doctors[0]['id'] : null;
        _errorMessage = null;
      });

      // Show helpful hint if no doctors cached yet
      if (doctors.isEmpty) {
        setState(() =>
            _errorMessage =
                'No doctors available. Admin must create a doctor first.');
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error loading doctors: $e');
    } finally {
      if (mounted) setState(() => _isLoadingDoctors = false);
    }
  }

  /// Opens date picker and fills the date field
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _dateCtrl.text = AppHelpers.toApiDate(picked);
    }
  }

  /// Opens time picker and fills the time field
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');
      _timeCtrl.text = '$hour:$minute';
    }
  }

  /// Submits appointment booking with selected doctor ID.
  /// patientId is intentionally omitted — the server reads it from the JWT token.
  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    // Guard: doctor must be selected
    if (_selectedDoctorId == null || _selectedDoctorId!.isEmpty) {
      setState(() => _errorMessage = 'Please select a doctor.');
      return;
    }

    final date = _dateCtrl.text.trim();
    final time = _timeCtrl.text.trim();
    final reason = _reasonCtrl.text.trim();

    // Guard: all fields must be non-empty before hitting the API
    if (date.isEmpty || time.isEmpty || reason.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all required fields.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // API expects exactly these four fields — no patientId, no extras
      final payload = {
        'doctorId': _selectedDoctorId!, // non-null guaranteed by guard above
        'date': date,                   // YYYY-MM-DD from date picker
        'time': time,                   // HH:mm from time picker
        'reason': reason,
      };

      // Log payload in debug builds to help catch field name / format issues
      debugPrint('[BookAppointment] POST /appointments payload: $payload');

      await _appointmentService.bookAppointment(payload);
      if (mounted) {
        AppHelpers.showSnack(context, 'Appointment booked successfully!');
        Navigator.pop(context);
      }
    } catch (e) {
      // Strip Dart's "Exception: " prefix so the user sees the raw server message
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book Appointment',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          // Refresh — useful if admin synced doctors after this screen was opened
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            tooltip: 'Refresh doctor list',
            onPressed: _loadCachedDoctors,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border:
                      Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Fill in the details below to schedule your visit.',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Doctor selection section
              const Text('Doctor', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.xs),
              if (_isLoadingDoctors)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Text('Loading available doctors...'),
                    ],
                  ),
                )
              else if (_doctors.isEmpty)
                // No doctors cached — show helpful message with retry
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.warningColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(
                      color: AppColors.warningColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline,
                              color: AppColors.warningColor, size: 18),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'No doctors available yet',
                              style: TextStyle(
                                color: AppColors.warningColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Padding(
                        padding: const EdgeInsets.only(left: 26),
                        child: Text(
                          'Admin must open the app once to sync doctors, then tap refresh.',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.warningColor),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton.icon(
                        onPressed: _loadCachedDoctors,
                        icon: const Icon(Icons.refresh_rounded,
                            color: AppColors.primary, size: 16),
                        label: const Text('Tap to Refresh',
                            style: TextStyle(color: AppColors.primary)),
                      ),
                    ],
                  ),
                )
              else
                // Doctor dropdown — easy selection by name
                DropdownButtonFormField<String>(
                  initialValue: _selectedDoctorId,
                  decoration: InputDecoration(
                    labelText: 'Select Doctor',
                    prefixIcon: const Icon(Icons.medical_services_outlined,
                        color: AppColors.textSecondary, size: 20),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      borderSide: const BorderSide(color: AppColors.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      borderSide: const BorderSide(color: AppColors.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 1.5),
                    ),
                  ),
                  items: _doctors
                      .map((doctor) => DropdownMenuItem<String>(
                            value: doctor['id'],
                            child: Text(doctor['name'] ?? 'Unknown'),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedDoctorId = value),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Please select a doctor' : null,
                ),
              const SizedBox(height: AppSpacing.md),
              // Appointment Date
              const Text('Appointment Date', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _dateCtrl,
                label: 'Date',
                hint: 'YYYY-MM-DD',
                readOnly: true,
                onTap: _pickDate,
                prefixIcon: const Icon(Icons.calendar_today_outlined,
                    color: AppColors.textSecondary, size: 20),
                validator: AppValidators.validateDate,
              ),
              const SizedBox(height: AppSpacing.md),
              // Preferred Time
              const Text('Preferred Time', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _timeCtrl,
                label: 'Time',
                hint: 'HH:MM',
                readOnly: true,
                onTap: _pickTime,
                prefixIcon: const Icon(Icons.access_time_rounded,
                    color: AppColors.textSecondary, size: 20),
                validator: (v) => AppValidators.validateRequired(v, 'Time'),
              ),
              const SizedBox(height: AppSpacing.md),
              // Reason for Visit
              const Text('Reason for Visit', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _reasonCtrl,
                label: 'Reason',
                hint: 'Briefly describe your symptoms or reason...',
                maxLines: 3,
                prefixIcon: const Icon(Icons.notes_rounded,
                    color: AppColors.textSecondary, size: 20),
                validator: (v) =>
                    AppValidators.validateRequired(v, 'Reason'),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Error message display
              if (_errorMessage != null) ...[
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
                          child: Text(_errorMessage!,
                              style: const TextStyle(
                                  color: AppColors.errorColor, fontSize: 13))),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              PrimaryButton(
                label: 'Confirm Booking',
                onPressed: _submitBooking,
                isLoading: _isLoading,
                icon: Icons.check_circle_outline_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


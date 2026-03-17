import 'package:flutter/material.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/error_card.dart';
import '../../widgets/info_card.dart';
import '../../widgets/loading_overlay.dart';

/// Shows full details of a single appointment
class AppointmentDetailScreen extends StatefulWidget {
  final String appointmentId;

  const AppointmentDetailScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  final _service = AppointmentService();
  AppointmentModel? _appointment;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      _appointment = await _service.getAppointmentById(widget.appointmentId);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Appointment Details',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: _isLoading
          ? const InlineLoader()
          : _error != null
              ? ErrorCard(message: _error!, onRetry: _loadDetail)
              : _appointment == null
                  ? const ErrorCard(message: 'Appointment not found.')
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          // Status header card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppHelpers.statusColor(_appointment!.status),
                                  AppHelpers.statusColor(_appointment!.status)
                                      .withValues(alpha: 0.6),
                                ],
                              ),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.large),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Status',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  _appointment!.status,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          // Details card
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: AppColors.cardBg,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.large),
                              boxShadow: const [
                                BoxShadow(
                                    color: AppColors.shadowColor,
                                    blurRadius: 8,
                                    offset: Offset(0, 2))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Visit Information',
                                    style: AppTextStyles.sectionTitle),
                                const SizedBox(height: AppSpacing.md),
                                InfoRow(
                                    label: 'Reason',
                                    value: _appointment!.reason,
                                    icon: Icons.notes_rounded),
                                InfoRow(
                                    label: 'Date',
                                    value: _appointment!.date,
                                    icon: Icons.calendar_today_outlined),
                                InfoRow(
                                    label: 'Time',
                                    value: AppHelpers.formatTime(
                                        _appointment!.time),
                                    icon: Icons.access_time_rounded),
                                if (_appointment!.notes != null &&
                                    _appointment!.notes!.isNotEmpty)
                                  InfoRow(
                                      label: 'Notes',
                                      value: _appointment!.notes!,
                                      icon: Icons.comment_outlined),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (_appointment!.doctor != null) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.large),
                                boxShadow: const [
                                  BoxShadow(
                                      color: AppColors.shadowColor,
                                      blurRadius: 8,
                                      offset: Offset(0, 2))
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Assigned Doctor',
                                      style: AppTextStyles.sectionTitle),
                                  const SizedBox(height: AppSpacing.md),
                                  InfoRow(
                                      label: 'Name',
                                      value:
                                          'Dr. ${_appointment!.doctor!.name}',
                                      icon: Icons.person_outline),
                                  InfoRow(
                                      label: 'Email',
                                      value: _appointment!.doctor!.email,
                                      icon: Icons.mail_outline),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
    );
  }
}


import 'package:flutter/material.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/error_card.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/info_card.dart';
import 'appointment_detail_screen.dart';

/// Lists all appointments for the currently logged-in patient
class AppointmentListScreen extends StatefulWidget {
  const AppointmentListScreen({super.key});

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen> {
  final _service = AppointmentService();
  List<AppointmentModel> _appointments = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      _appointments = await _service.getMyAppointments();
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
        title: const Text('My Appointments',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: _isLoading
          ? const InlineLoader()
          : _error != null
              ? ErrorCard(message: _error!, onRetry: _loadAppointments)
              : _appointments.isEmpty
                  ? const EmptyState(
                      message: 'No appointments found.\nBook one to get started.',
                      icon: Icons.event_busy_rounded,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadAppointments,
                      color: AppColors.primary,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: _appointments.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final appt = _appointments[index];
                          return _AppointmentCard(
                            appointment: appt,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AppointmentDetailScreen(appointmentId: appt.id),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onTap;

  const _AppointmentCard({required this.appointment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppRadius.large),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    appointment.reason,
                    style: AppTextStyles.cardTitle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                StatusBadge(status: appointment.status),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(color: AppColors.borderColor, height: 1),
            const SizedBox(height: AppSpacing.sm),
            InfoRow(
              label: 'Date',
              value: appointment.date,
              icon: Icons.calendar_today_outlined,
            ),
            InfoRow(
              label: 'Time',
              value: AppHelpers.formatTime(appointment.time),
              icon: Icons.access_time_rounded,
            ),
            if (appointment.doctor != null)
              InfoRow(
                label: 'Doctor',
                value: 'Dr. ${appointment.doctor!.name}',
                icon: Icons.person_outline,
              ),
          ],
        ),
      ),
    );
  }
}


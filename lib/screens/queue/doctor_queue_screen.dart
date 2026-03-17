import 'package:flutter/material.dart';
import '../../models/queue_model.dart';
import '../../services/doctor_service.dart';
import '../../utils/constants.dart';
import '../../widgets/error_card.dart';
import '../../widgets/info_card.dart';
import '../../widgets/loading_overlay.dart';
import '../prescription/add_prescription_screen.dart';
import '../report/add_report_screen.dart';

/// Doctor screen — shows today's patient queue with actions for each patient
class DoctorQueueScreen extends StatefulWidget {
  const DoctorQueueScreen({super.key});

  @override
  State<DoctorQueueScreen> createState() => _DoctorQueueScreenState();
}

class _DoctorQueueScreenState extends State<DoctorQueueScreen> {
  final _service = DoctorService();
  List<QueueModel> _queue = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQueue();
  }

  Future<void> _loadQueue() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      _queue = await _service.getTodayQueue();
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
        title: const Text("Today's Queue",
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: _loadQueue,
          ),
        ],
      ),
      body: _isLoading
          ? const InlineLoader()
          : _error != null
              ? ErrorCard(message: _error!, onRetry: _loadQueue)
              : _queue.isEmpty
                  ? const EmptyState(
                      message: "No patients in today's queue.",
                      icon: Icons.person_off_outlined,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadQueue,
                      color: AppColors.primary,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: _queue.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final entry = _queue[index];
                          return _DoctorQueueCard(
                            entry: entry,
                            onAddPrescription: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddPrescriptionScreen(
                                  appointmentId: entry.appointmentId,
                                ),
                              ),
                            ),
                            onAddReport: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddReportScreen(
                                  appointmentId: entry.appointmentId,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}

class _DoctorQueueCard extends StatelessWidget {
  final QueueModel entry;
  final VoidCallback onAddPrescription;
  final VoidCallback onAddReport;

  const _DoctorQueueCard({
    required this.entry,
    required this.onAddPrescription,
    required this.onAddReport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 8,
              offset: Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          // Header row with queue number and patient info
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${entry.queueNumber}',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.patientName, style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      StatusBadge(status: entry.status),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Action buttons row
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderColor)),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppRadius.large),
                bottomRight: Radius.circular(AppRadius.large),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onAddPrescription,
                    icon: const Icon(Icons.medication_outlined,
                        size: 16, color: AppColors.primary),
                    label: const Text('Prescription',
                        style: TextStyle(
                            color: AppColors.primary, fontSize: 12)),
                  ),
                ),
                Container(
                    width: 1,
                    height: 32,
                    color: AppColors.borderColor),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onAddReport,
                    icon: const Icon(Icons.description_outlined,
                        size: 16, color: AppColors.successColor),
                    label: const Text('Report',
                        style: TextStyle(
                            color: AppColors.successColor, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


import 'package:flutter/material.dart';
import '../../models/queue_model.dart';
import '../../services/queue_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/error_card.dart';
import '../../widgets/info_card.dart';
import '../../widgets/loading_overlay.dart';

/// Receptionist screen — view and update patient queue by date
class QueueManagementScreen extends StatefulWidget {
  const QueueManagementScreen({super.key});

  @override
  State<QueueManagementScreen> createState() => _QueueManagementScreenState();
}

class _QueueManagementScreenState extends State<QueueManagementScreen> {
  final _service = QueueService();
  List<QueueModel> _queue = [];
  bool _isLoading = false;
  String? _error;

  // Default to today's date
  DateTime _selectedDate = DateTime.now();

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
      final dateStr = AppHelpers.toApiDate(_selectedDate);
      _queue = await _service.getQueueByDate(dateStr);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadQueue();
    }
  }

  /// Shows a bottom sheet with status options to update queue entry
  void _showStatusPicker(QueueModel entry) {
    final statuses = ['Waiting', 'InProgress', 'Completed', 'Skipped'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xlarge)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Status for #${entry.queueNumber}',
                style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            ...statuses.map((s) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 10,
                    backgroundColor: AppHelpers.statusColor(s),
                  ),
                  title: Text(s, style: AppTextStyles.label),
                  trailing: entry.status == s
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () async {
                    Navigator.pop(context);
                    await _updateStatus(entry, s);
                  },
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(QueueModel entry, String newStatus) async {
    try {
      final updated = await _service.updateQueueStatus(entry.id, newStatus);
      setState(() {
        final idx = _queue.indexWhere((q) => q.id == entry.id);
        if (idx != -1) _queue[idx] = updated;
      });
      if (mounted) {
        AppHelpers.showSnack(context, 'Status updated to $newStatus');
      }
    } catch (e) {
      if (mounted) {
        AppHelpers.showSnack(context, e.toString(), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Queue Management',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Column(
        children: [
          // Date selector bar
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(color: AppColors.borderColor),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      AppHelpers.formatDate(_selectedDate),
                      style: AppTextStyles.label,
                    ),
                    const Spacer(),
                    const Icon(Icons.expand_more,
                        color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
          // Queue list
          Expanded(
            child: _isLoading
                ? const InlineLoader()
                : _error != null
                    ? ErrorCard(message: _error!, onRetry: _loadQueue)
                    : _queue.isEmpty
                        ? const EmptyState(
                            message: 'No queue entries for this date.',
                            icon: Icons.queue_rounded,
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
                                return _QueueCard(
                                  entry: entry,
                                  onUpdateTap: () =>
                                      _showStatusPicker(entry),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _QueueCard extends StatelessWidget {
  final QueueModel entry;
  final VoidCallback onUpdateTap;

  const _QueueCard({required this.entry, required this.onUpdateTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppHelpers.statusColor(entry.status);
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
        border: Border(
          left: BorderSide(color: statusColor, width: 4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            // Queue number badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${entry.queueNumber}',
                  style: TextStyle(
                      color: statusColor,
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
                  Text('Dr. ${entry.doctorName}',
                      style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.xs),
                  StatusBadge(status: entry.status),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined,
                  color: AppColors.primary, size: 20),
              onPressed: onUpdateTap,
              tooltip: 'Update Status',
            ),
          ],
        ),
      ),
    );
  }
}


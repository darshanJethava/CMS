import 'package:flutter/material.dart';
import '../../models/clinic_model.dart';
import '../../services/admin_service.dart';
import '../../utils/constants.dart';
import '../../widgets/error_card.dart';
import '../../widgets/info_card.dart';
import '../../widgets/loading_overlay.dart';

/// Admin screen — displays clinic information
class ClinicInfoScreen extends StatefulWidget {
  const ClinicInfoScreen({super.key});

  @override
  State<ClinicInfoScreen> createState() => _ClinicInfoScreenState();
}

class _ClinicInfoScreenState extends State<ClinicInfoScreen> {
  final _service = AdminService();
  ClinicModel? _clinic;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadClinic();
  }

  Future<void> _loadClinic() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      _clinic = await _service.getClinicInfo();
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
        title: const Text('Clinic Information',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: _isLoading
          ? const InlineLoader()
          : _error != null
              ? ErrorCard(message: _error!, onRetry: _loadClinic)
              : _clinic == null
                  ? const ErrorCard(message: 'Clinic data not available.')
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          // Clinic brand header
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primaryDark,
                                  AppColors.primary
                                ],
                              ),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.large),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(
                                        AppRadius.medium),
                                  ),
                                  child: const Icon(
                                      Icons.local_hospital_rounded,
                                      color: Colors.white,
                                      size: 36),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  _clinic!.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (_clinic!.description != null &&
                                    _clinic!.description!.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    _clinic!.description!,
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 13),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          // Contact details card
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
                                const Text('Contact & Location',
                                    style: AppTextStyles.sectionTitle),
                                const SizedBox(height: AppSpacing.md),
                                InfoRow(
                                    label: 'Address',
                                    value: _clinic!.address,
                                    icon: Icons.location_on_outlined),
                                InfoRow(
                                    label: 'Phone',
                                    value: _clinic!.phone,
                                    icon: Icons.phone_outlined),
                                InfoRow(
                                    label: 'Email',
                                    value: _clinic!.email,
                                    icon: Icons.mail_outline),
                                if (_clinic!.timings != null &&
                                    _clinic!.timings!.isNotEmpty)
                                  InfoRow(
                                      label: 'Timings',
                                      value: _clinic!.timings!,
                                      icon: Icons.access_time_rounded),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}


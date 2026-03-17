import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_service.dart';
import '../../services/doctor_storage_service.dart';
import '../../utils/constants.dart';
import '../../widgets/info_card.dart';
import '../login_screen.dart';
import '../admin/clinic_info_screen.dart';
import '../admin/user_list_screen.dart';
import '../admin/create_user_screen.dart';

/// Admin dashboard — shows clinic overview and navigation to admin features.
/// Also syncs doctor list to local storage on load so patients can book appointments.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    // Sync doctors to local cache right after admin logs in.
    // Patient booking reads this cache since patients cannot access /admin/users.
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncDoctorCache());
  }

  /// Loads all users from admin endpoint, filters doctors, and caches them locally.
  Future<void> _syncDoctorCache() async {
    try {
      final users = await AdminService().listUsers();
      final doctors = users
          .where((u) => u.role.toLowerCase() == 'doctor')
          .map((u) => {'id': u.id, 'name': u.name})
          .toList();
      await DoctorStorageService().syncDoctors(doctors);
    } catch (_) {
      // Silently fail — patient will see empty state and can retry
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Teal header section
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.local_hospital_rounded,
                                color: Colors.white, size: 22),
                            SizedBox(width: AppSpacing.sm),
                            Text(
                              'ClinicMS',
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout_rounded,
                              color: Colors.white70),
                          onPressed: () => _confirmLogout(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Hello, ${user?.name ?? 'Admin'} 👋',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Administrator Panel',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Summary stat cards
                  const Text('Quick Access', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.md),
                  DashboardNavCard(
                    title: 'Clinic Information',
                    subtitle: 'View and manage clinic details',
                    icon: Icons.business_rounded,
                    iconBgColor: AppColors.primary,
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ClinicInfoScreen())),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DashboardNavCard(
                    title: 'Manage Users',
                    subtitle: 'View all registered users',
                    icon: Icons.people_alt_rounded,
                    iconBgColor: const Color(0xFF7C3AED),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const UserListScreen())),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DashboardNavCard(
                    title: 'Create New User',
                    subtitle: 'Register a doctor, receptionist, or patient',
                    icon: Icons.person_add_alt_1_rounded,
                    iconBgColor: const Color(0xFF0284C7),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const CreateUserScreen())),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  // System info footer card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(color: AppColors.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Logged In As',
                            style: AppTextStyles.caption),
                        const SizedBox(height: AppSpacing.sm),
                        InfoRow(
                          label: 'Name',
                          value: user?.name ?? '—',
                          icon: Icons.person_outline,
                        ),
                        InfoRow(
                          label: 'Email',
                          value: user?.email ?? '—',
                          icon: Icons.mail_outline,
                        ),
                        InfoRow(
                          label: 'Role',
                          value: 'Administrator',
                          icon: Icons.admin_panel_settings_outlined,
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
            child: const Text('Sign Out',
                style: TextStyle(color: AppColors.errorColor)),
          ),
        ],
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'dashboard/admin_dashboard.dart';
import 'dashboard/doctor_dashboard.dart';
import 'dashboard/patient_dashboard.dart';
import 'dashboard/receptionist_dashboard.dart';

/// Login screen — first screen the user sees.
/// Validates credentials locally, calls API on submit.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    // Dismiss stale server-side error as soon as the user edits either field.
    // Without this, a failed-login message would persist while the user retypes.
    _emailCtrl.addListener(_dismissServerError);
    _passwordCtrl.addListener(_dismissServerError);
  }

  void _dismissServerError() => context.read<AuthProvider>().clearError();

  @override
  void dispose() {
    _emailCtrl.removeListener(_dismissServerError);
    _passwordCtrl.removeListener(_dismissServerError);
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  /// Submits the login form, shows errors or navigates by role
  Future<void> _handleLogin() async {
    // Run form-level validation first
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.login(_emailCtrl.text, _passwordCtrl.text);

    if (!mounted) return;

    if (success) {
      _navigateByRole(auth.role);
    }
    // If failed, the error is shown from auth.errorMessage via the builder
  }

  /// Pushes the correct dashboard based on the user's role
  void _navigateByRole(String role) {
    Widget screen;
    switch (role.toLowerCase()) {
      case 'admin':
        screen = const AdminDashboard();
        break;
      case 'doctor':
        screen = const DoctorDashboard();
        break;
      case 'receptionist':
        screen = const ReceptionistDashboard();
        break;
      default:
        screen = const PatientDashboard();
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xxl),
              // App brand area
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                    child: const Icon(Icons.local_hospital_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ClinicMS',
                          style: AppTextStyles.pageTitle
                              .copyWith(color: AppColors.primary)),
                      const Text('Queue Management System',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              const Text('Welcome back', style: AppTextStyles.pageTitle),
              const SizedBox(height: AppSpacing.xs),
              const Text('Sign in to continue to your account',
                  style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.xl),
              // Login form
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      controller: _emailCtrl,
                      label: 'Email Address',
                      hint: 'you@example.com',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.mail_outline_rounded,
                          color: AppColors.textSecondary, size: 20),
                      validator: AppValidators.validateEmail,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _passwordCtrl,
                      label: 'Password',
                      hint: 'Enter your password',
                      obscureText: !_passwordVisible,
                      prefixIcon: const Icon(Icons.lock_outline_rounded,
                          color: AppColors.textSecondary, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        onPressed: () => setState(
                            () => _passwordVisible = !_passwordVisible),
                      ),
                      validator: AppValidators.validatePassword,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Show server-side error if any
                    Consumer<AuthProvider>(
                      builder: (_, auth, _) {
                        if (auth.errorMessage != null) {
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.errorColor.withValues(alpha: 0.08),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.medium),
                                border: Border.all(
                                    color:
                                        AppColors.errorColor.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded,
                                      color: AppColors.errorColor, size: 18),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      auth.errorMessage!,
                                      style: const TextStyle(
                                          color: AppColors.errorColor,
                                          fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    Consumer<AuthProvider>(
                      builder: (_, auth, _) => PrimaryButton(
                        label: 'Sign In',
                        onPressed: _handleLogin,
                        isLoading: auth.isLoading,
                        icon: Icons.login_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // Footer note
              Center(
                child: Text(
                  'Access is restricted to registered clinic staff and patients.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'utils/constants.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard/admin_dashboard.dart';
import 'screens/dashboard/doctor_dashboard.dart';
import 'screens/dashboard/patient_dashboard.dart';
import 'screens/dashboard/receptionist_dashboard.dart';

void main() {
  runApp(
    // Wrap the entire app in AuthProvider so any widget can access session data
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const ClinicApp(),
    ),
  );
}

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClinicMS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const _SplashRouter(),
    );
  }
}

/// Shown at startup — checks for a saved session and routes accordingly.
/// This avoids forcing the user to log in every time.
class _SplashRouter extends StatefulWidget {
  const _SplashRouter();

  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  @override
  void initState() {
    super.initState();
    // Attempt to restore session after the first frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreAndRoute();
    });
  }

  Future<void> _restoreAndRoute() async {
    final auth = context.read<AuthProvider>();

    // Run session restore and a minimum splash delay together —
    // prevents the screen from flickering away instantly on fast devices.
    await Future.wait([
      auth.tryRestoreSession(),
      Future.delayed(const Duration(milliseconds: 1400)),
    ]);

    if (!mounted) return;

    if (auth.isLoggedIn) {
      // Navigate to the appropriate dashboard based on role
      _navigateByRole(auth.role);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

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
    // Show a branded splash while session is being checked
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: const Icon(
                Icons.local_hospital_rounded,
                color: Colors.white,
                size: 48,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'ClinicMS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Queue Management System',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: AppSpacing.xl),
            const CircularProgressIndicator(
              color: Colors.white54,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}

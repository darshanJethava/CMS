import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';

/// Miscellaneous helper utilities used across the app
class AppHelpers {
  /// Formats a DateTime to a readable string like "Mar 17, 2026"
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Formats a DateTime to API-compatible YYYY-MM-DD string
  static String toApiDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Formats a time string like "14:30" to "2:30 PM"
  static String formatTime(String time24) {
    try {
      final parts = time24.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final dt = DateTime(0, 0, 0, hour, minute);
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return time24;
    }
  }

  /// Returns a color based on appointment/queue status
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'waiting':
        return AppColors.warningColor;
      case 'confirmed':
      case 'inprogress':
      case 'in progress':
        return AppColors.primary;
      case 'completed':
        return AppColors.successColor;
      case 'cancelled':
      case 'skipped':
        return AppColors.errorColor;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Returns a user-friendly label for a role key
  static String roleLabel(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrator';
      case 'patient':
        return 'Patient';
      case 'receptionist':
        return 'Receptionist';
      case 'doctor':
        return 'Doctor';
      default:
        return role;
    }
  }

  /// Shows a SnackBar with a given message and optional error styling
  static void showSnack(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? AppColors.errorColor : AppColors.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        margin: const EdgeInsets.all(AppSpacing.md),
      ),
    );
  }
}


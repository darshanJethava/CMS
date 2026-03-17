import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Manages doctor list storage locally.
/// Doctors are synced from admin's user list and cached for patient booking.
/// Patients cannot access admin endpoints, so this bridge solves the permission gap.
class DoctorStorageService {
  static const String _doctorsKey = 'cached_doctors_list';

  /// Replaces the entire doctor cache with a fresh list from admin's user data.
  /// Call this whenever admin loads the user list — keeps cache always up-to-date.
  Future<void> syncDoctors(List<Map<String, String>> doctors) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      doctors
          .map((d) => {
                'id': d['id'],
                'name': d['name'],
                'addedAt': DateTime.now().toIso8601String(),
              })
          .toList(),
    );
    await prefs.setString(_doctorsKey, encoded);
  }

  /// Saves a single doctor to local storage (used when admin creates a new doctor).
  /// Skips if the same ID already exists to avoid duplicates.
  Future<void> addDoctor(String doctorId, String doctorName) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_doctorsKey) ?? '[]';
    final List<dynamic> doctors = jsonDecode(jsonStr);

    final exists = doctors.any((d) => d['id'] == doctorId);
    if (!exists) {
      doctors.add({
        'id': doctorId,
        'name': doctorName,
        'addedAt': DateTime.now().toIso8601String(),
      });
      await prefs.setString(_doctorsKey, jsonEncode(doctors));
    }
  }

  /// Retrieves all cached doctors for the patient booking dropdown.
  /// Returns an empty list if cache is empty.
  Future<List<Map<String, String>>> getDoctors() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_doctorsKey) ?? '[]';
    final List<dynamic> rawList = jsonDecode(jsonStr);

    return rawList
        .map((d) => {
              'id': d['id'].toString(),
              'name': d['name'].toString(),
            })
        .toList();
  }

  /// Removes a specific doctor by ID from cache
  Future<void> removeDoctor(String doctorId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_doctorsKey) ?? '[]';
    final List<dynamic> doctors = jsonDecode(jsonStr);
    doctors.removeWhere((d) => d['id'] == doctorId);
    await prefs.setString(_doctorsKey, jsonEncode(doctors));
  }

  /// Clears entire doctor cache
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_doctorsKey);
  }
}




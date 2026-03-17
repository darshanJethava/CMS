/// Valid roles used in the app.
/// The enum names are intentionally lowercase to match API enum values.
enum UserRole {
  patient,
  doctor,
  receptionist,
  admin,
}

/// Role helpers for API payloads and UI labels.
extension UserRoleX on UserRole {
  /// API expects these exact lowercase values.
  String get apiValue => name;

  /// Friendly text for chips/buttons.
  String get label {
    switch (this) {
      case UserRole.patient:
        return 'Patient';
      case UserRole.doctor:
        return 'Doctor';
      case UserRole.receptionist:
        return 'Receptionist';
      case UserRole.admin:
        return 'Admin';
    }
  }

  /// Backend currently allows only these roles for user creation.
  static const List<UserRole> creatableRoles = [
    UserRole.patient,
    UserRole.doctor,
    UserRole.receptionist,
  ];

  /// Convert API/user input to a typed role safely.
  static UserRole? fromAny(String? value) {
    if (value == null) return null;
    switch (value.trim().toLowerCase()) {
      case 'patient':
        return UserRole.patient;
      case 'doctor':
        return UserRole.doctor;
      case 'receptionist':
        return UserRole.receptionist;
      case 'admin':
        return UserRole.admin;
      default:
        return null;
    }
  }
}

/// Represents an authenticated user in the system
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? clinicId;
  final String? phone;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.clinicId,
    this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      clinicId: json['clinicId']?.toString(),
      phone: json['phone']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'role': role,
        if (clinicId != null) 'clinicId': clinicId,
        if (phone != null) 'phone': phone,
      };
}


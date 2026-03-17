import 'user_model.dart';

/// Represents a patient appointment record
class AppointmentModel {
  final String id;
  final String patientId;
  final String doctorId;
  final String date;
  final String time;
  final String reason;
  final String status;
  final String? clinicId;
  final UserModel? patient;
  final UserModel? doctor;
  final String? notes;

  const AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.date,
    required this.time,
    required this.reason,
    required this.status,
    this.clinicId,
    this.patient,
    this.doctor,
    this.notes,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      clinicId: json['clinicId']?.toString(),
      patient: json['patient'] != null
          ? UserModel.fromJson(json['patient'] as Map<String, dynamic>)
          : null,
      doctor: json['doctor'] != null
          ? UserModel.fromJson(json['doctor'] as Map<String, dynamic>)
          : null,
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'patientId': patientId,
        'doctorId': doctorId,
        'date': date,
        'time': time,
        'reason': reason,
        if (clinicId != null) 'clinicId': clinicId,
        if (notes != null) 'notes': notes,
      };
}


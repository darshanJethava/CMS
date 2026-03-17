import 'appointment_model.dart';

/// Represents a queue entry for a clinic visit
class QueueModel {
  final String id;
  final String appointmentId;
  final String patientName;
  final String doctorName;
  final int queueNumber;
  final String status;
  final String date;
  final AppointmentModel? appointment;

  const QueueModel({
    required this.id,
    required this.appointmentId,
    required this.patientName,
    required this.doctorName,
    required this.queueNumber,
    required this.status,
    required this.date,
    this.appointment,
  });

  factory QueueModel.fromJson(Map<String, dynamic> json) {
    return QueueModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      appointmentId: json['appointmentId']?.toString() ?? '',
      patientName: json['patientName']?.toString() ?? '',
      doctorName: json['doctorName']?.toString() ?? '',
      queueNumber: (json['queueNumber'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'Waiting',
      date: json['date']?.toString() ?? '',
      appointment: json['appointment'] != null
          ? AppointmentModel.fromJson(
              json['appointment'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
      };
}


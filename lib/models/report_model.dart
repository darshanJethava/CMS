/// Represents a medical report linked to an appointment
class ReportModel {
  final String id;
  final String appointmentId;
  final String doctorId;
  final String title;
  final String description;
  final String? createdAt;

  const ReportModel({
    required this.id,
    required this.appointmentId,
    required this.doctorId,
    required this.title,
    required this.description,
    this.createdAt,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      appointmentId: json['appointmentId']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      createdAt: json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
      };
}


/// Minimal doctor data for patient booking dropdown.
class DoctorOptionModel {
  final String id;
  final String name;

  const DoctorOptionModel({
    required this.id,
    required this.name,
  });

  factory DoctorOptionModel.fromJson(Map<String, dynamic> json) {
    return DoctorOptionModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Doctor',
    );
  }
}


/// Represents clinic/organization information
class ClinicModel {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String? timings;
  final String? description;

  const ClinicModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    this.timings,
    this.description,
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      timings: json['timings']?.toString(),
      description: json['description']?.toString(),
    );
  }
}


/// A single medicine entry within a prescription
class MedicineEntry {
  final String name;
  final String dosage;
  final String frequency;

  const MedicineEntry({
    required this.name,
    required this.dosage,
    required this.frequency,
  });

  factory MedicineEntry.fromJson(Map<String, dynamic> json) {
    return MedicineEntry(
      name: json['name']?.toString() ?? '',
      dosage: json['dosage']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'dosage': dosage,
        'frequency': frequency,
      };
}

/// Represents a prescription linked to an appointment
class PrescriptionModel {
  final String id;
  final String appointmentId;
  final String doctorId;
  final List<MedicineEntry> medicines;
  final String? notes;
  final String? createdAt;

  const PrescriptionModel({
    required this.id,
    required this.appointmentId,
    required this.doctorId,
    required this.medicines,
    this.notes,
    this.createdAt,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    final rawMeds = json['medicines'] as List<dynamic>? ?? [];
    return PrescriptionModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      appointmentId: json['appointmentId']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      medicines: rawMeds
          .map((m) => MedicineEntry.fromJson(m as Map<String, dynamic>))
          .toList(),
      notes: json['notes']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'medicines': medicines.map((m) => m.toJson()).toList(),
        if (notes != null) 'notes': notes,
      };
}


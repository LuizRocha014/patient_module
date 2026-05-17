class PatientEntity {
  final int? id;
  final String fullName;
  final String? documentId;
  final DateTime? birthDate;
  final String? phone;
  final String? notes;
  final DateTime createdAt;

  PatientEntity({
    this.id,
    required this.fullName,
    this.documentId,
    this.birthDate,
    this.phone,
    this.notes,
    required this.createdAt,
  });

  PatientEntity copyWith({
    int? id,
    String? fullName,
    String? documentId,
    DateTime? birthDate,
    String? phone,
    String? notes,
    DateTime? createdAt,
  }) {
    return PatientEntity(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      documentId: documentId ?? this.documentId,
      birthDate: birthDate ?? this.birthDate,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

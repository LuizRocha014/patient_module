enum ClinicalRecordKind {
  consultation('Consulta'),
  exam('Exame'),
  procedure('Procedimento'),
  note('Anotação'),
  prescription('Medicamento'),
  other('Outro');

  final String label;
  const ClinicalRecordKind(this.label);

  static ClinicalRecordKind fromStored(String raw) {
    for (final k in ClinicalRecordKind.values) {
      if (k.name == raw) return k;
    }
    return ClinicalRecordKind.other;
  }
}

class ClinicalRecordItemEntity {
  final int? id;
  final int patientId;
  final String title;
  final String? details;
  final DateTime occurredAt;
  final ClinicalRecordKind kind;

  ClinicalRecordItemEntity({
    this.id,
    required this.patientId,
    required this.title,
    this.details,
    required this.occurredAt,
    required this.kind,
  });

  ClinicalRecordItemEntity copyWith({
    int? id,
    int? patientId,
    String? title,
    String? details,
    DateTime? occurredAt,
    ClinicalRecordKind? kind,
  }) {
    return ClinicalRecordItemEntity(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      title: title ?? this.title,
      details: details ?? this.details,
      occurredAt: occurredAt ?? this.occurredAt,
      kind: kind ?? this.kind,
    );
  }
}

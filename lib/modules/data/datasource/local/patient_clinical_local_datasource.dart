import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';
import 'package:sqflite/sqflite.dart';

class PatientClinicalLocalDatasource {
  PatientClinicalLocalDatasource(this._db);

  final Database _db;

  Future<List<Map<String, Object?>>> fetchPatientsOrdered() async {
    return _db.query('patients', orderBy: 'full_name COLLATE NOCASE ASC');
  }

  Future<Map<String, Object?>?> fetchPatientRow(int id) async {
    final rows = await _db.query(
      'patients',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single;
  }

  Future<int> insertPatient(Map<String, Object?> values) {
    return _db.insert('patients', values);
  }

  Future<int> updatePatient(int id, Map<String, Object?> values) {
    return _db.update(
      'patients',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> rawDeletePatient(int id) {
    return _db.delete('patients', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> fetchClinicalItems(int patientId) {
    return _db.query(
      'clinical_items',
      where: 'patient_id = ?',
      whereArgs: [patientId],
      orderBy: 'occurred_at DESC, id DESC',
    );
  }

  Future<int> insertClinicalItem(Map<String, Object?> values) {
    return _db.insert('clinical_items', values);
  }

  Future<int> updateClinicalItem(int id, Map<String, Object?> values) {
    return _db.update(
      'clinical_items',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> rawDeleteClinicalItem(int id) {
    return _db.delete('clinical_items', where: 'id = ?', whereArgs: [id]);
  }

  PatientEntity patientFromRow(Map<String, Object?> m) {
    return PatientEntity(
      id: m['id'] as int?,
      fullName: m['full_name'] as String,
      documentId: m['document_id'] as String?,
      birthDate: _parseIso(m['birth_date'] as String?),
      phone: m['phone'] as String?,
      notes: m['notes'] as String?,
      createdAt:
          DateTime.tryParse((m['created_at'] as String?) ?? '') ?? DateTime.now(),
    );
  }

  ClinicalRecordItemEntity itemFromRow(Map<String, Object?> m) {
    return ClinicalRecordItemEntity(
      id: m['id'] as int?,
      patientId: m['patient_id'] as int,
      title: m['title'] as String,
      details: m['details'] as String?,
      occurredAt:
          DateTime.tryParse((m['occurred_at'] as String?) ?? '') ??
          DateTime.now(),
      kind: ClinicalRecordKind.fromStored(m['kind'] as String),
    );
  }

  Map<String, Object?> patientToRow(PatientEntity p) => {
        'full_name': p.fullName.trim(),
        'document_id': _nonEmptyOrNull(p.documentId),
        'birth_date': p.birthDate?.toUtc().toIso8601String(),
        'phone': _nonEmptyOrNull(p.phone),
        'notes': _nonEmptyOrNull(p.notes),
        'created_at': p.createdAt.toUtc().toIso8601String(),
      };

  Map<String, Object?> clinicalItemToRow(ClinicalRecordItemEntity e) => {
        'patient_id': e.patientId,
        'title': e.title.trim(),
        'details': _nonEmptyOrNull(e.details),
        'occurred_at': e.occurredAt.toUtc().toIso8601String(),
        'kind': e.kind.name,
      };

  DateTime? _parseIso(String? s) =>
      s == null || s.isEmpty ? null : DateTime.tryParse(s);

  String? _nonEmptyOrNull(String? s) {
    final t = (s ?? '').trim();
    return t.isEmpty ? null : t;
  }
}

import 'package:patient_module/modules/data/datasource/local/patient_clinical_local_datasource.dart';
import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';
import 'package:patient_module/modules/domain/repositories/patient_clinical_repository.dart';

class PatientClinicalRepositoryImpl implements IPatientClinicalRepository {
  PatientClinicalRepositoryImpl(this._ds);

  final PatientClinicalLocalDatasource _ds;

  @override
  Future<List<PatientEntity>> listPatients() async {
    final rows = await _ds.fetchPatientsOrdered();
    return rows.map(_ds.patientFromRow).toList();
  }

  @override
  Future<PatientEntity?> getPatientById(int id) async {
    final row = await _ds.fetchPatientRow(id);
    return row == null ? null : _ds.patientFromRow(row);
  }

  @override
  Future<int> savePatient(PatientEntity patient) async {
    final row = _ds.patientToRow(patient);
    if (patient.id == null) {
      return _ds.insertPatient(row);
    }
    await _ds.updatePatient(patient.id!, row);
    return patient.id!;
  }

  @override
  Future<void> deletePatient(int id) async {
    await _ds.rawDeletePatient(id);
  }

  @override
  Future<List<ClinicalRecordItemEntity>> listClinicalItems(int patientId) async {
    final rows = await _ds.fetchClinicalItems(patientId);
    return rows.map(_ds.itemFromRow).toList();
  }

  @override
  Future<int> saveClinicalItem(ClinicalRecordItemEntity item) async {
    final row = _ds.clinicalItemToRow(item);
    if (item.id == null) {
      return _ds.insertClinicalItem(row);
    }
    await _ds.updateClinicalItem(item.id!, row);
    return item.id!;
  }

  @override
  Future<void> deleteClinicalItem(int id) async {
    await _ds.rawDeleteClinicalItem(id);
  }
}

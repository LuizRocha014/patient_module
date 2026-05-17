import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';

abstract class IPatientClinicalRepository {
  Future<List<PatientEntity>> listPatients();
  Future<PatientEntity?> getPatientById(int id);
  Future<int> savePatient(PatientEntity patient);
  Future<void> deletePatient(int id);

  Future<List<ClinicalRecordItemEntity>> listClinicalItems(int patientId);
  Future<int> saveClinicalItem(ClinicalRecordItemEntity item);
  Future<void> deleteClinicalItem(int id);
}

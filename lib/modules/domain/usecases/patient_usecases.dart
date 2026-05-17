import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';
import 'package:patient_module/modules/domain/repositories/patient_clinical_repository.dart';

class ListPatientsUseCase {
  final IPatientClinicalRepository repo;
  ListPatientsUseCase(this.repo);
  Future<List<PatientEntity>> call() => repo.listPatients();
}

class GetPatientByIdUseCase {
  final IPatientClinicalRepository repo;
  GetPatientByIdUseCase(this.repo);
  Future<PatientEntity?> call(int id) => repo.getPatientById(id);
}

class SavePatientUseCase {
  final IPatientClinicalRepository repo;
  SavePatientUseCase(this.repo);
  Future<int> call(PatientEntity p) => repo.savePatient(p);
}

class DeletePatientUseCase {
  final IPatientClinicalRepository repo;
  DeletePatientUseCase(this.repo);
  Future<void> call(int id) => repo.deletePatient(id);
}

class ListClinicalItemsUseCase {
  final IPatientClinicalRepository repo;
  ListClinicalItemsUseCase(this.repo);
  Future<List<ClinicalRecordItemEntity>> call(int patientId) =>
      repo.listClinicalItems(patientId);
}

class SaveClinicalItemUseCase {
  final IPatientClinicalRepository repo;
  SaveClinicalItemUseCase(this.repo);
  Future<int> call(ClinicalRecordItemEntity item) => repo.saveClinicalItem(item);
}

class DeleteClinicalItemUseCase {
  final IPatientClinicalRepository repo;
  DeleteClinicalItemUseCase(this.repo);
  Future<void> call(int id) => repo.deleteClinicalItem(id);
}

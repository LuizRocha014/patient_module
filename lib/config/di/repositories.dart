import 'package:get/get.dart';

import 'package:patient_module/modules/data/repositories/patient_clinical_repository_impl.dart';
import 'package:patient_module/modules/data/datasource/local/patient_clinical_local_datasource.dart';
import 'package:patient_module/modules/domain/repositories/patient_clinical_repository.dart';

void initPatientRepositories() {
  if (Get.isRegistered<IPatientClinicalRepository>()) {
    Get.delete<IPatientClinicalRepository>();
  }
  Get.put<IPatientClinicalRepository>(
    PatientClinicalRepositoryImpl(Get.find<PatientClinicalLocalDatasource>()),
    permanent: true,
  );
}

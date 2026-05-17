import 'package:get/get.dart';

import 'package:patient_module/modules/domain/repositories/patient_clinical_repository.dart';
import 'package:patient_module/modules/domain/usecases/patient_usecases.dart';

void initPatientUseCases() {
  final repo = Get.find<IPatientClinicalRepository>();

  if (Get.isRegistered<GetPatientByIdUseCase>()) {
    Get.delete<GetPatientByIdUseCase>();
  }
  if (Get.isRegistered<ListPatientsUseCase>()) Get.delete<ListPatientsUseCase>();
  if (Get.isRegistered<SavePatientUseCase>()) Get.delete<SavePatientUseCase>();
  if (Get.isRegistered<DeletePatientUseCase>()) Get.delete<DeletePatientUseCase>();
  if (Get.isRegistered<ListClinicalItemsUseCase>()) {
    Get.delete<ListClinicalItemsUseCase>();
  }
  if (Get.isRegistered<SaveClinicalItemUseCase>()) {
    Get.delete<SaveClinicalItemUseCase>();
  }
  if (Get.isRegistered<DeleteClinicalItemUseCase>()) {
    Get.delete<DeleteClinicalItemUseCase>();
  }

  Get.put(ListPatientsUseCase(repo), permanent: true);
  Get.put(GetPatientByIdUseCase(repo), permanent: true);
  Get.put(SavePatientUseCase(repo), permanent: true);
  Get.put(DeletePatientUseCase(repo), permanent: true);
  Get.put(ListClinicalItemsUseCase(repo), permanent: true);
  Get.put(SaveClinicalItemUseCase(repo), permanent: true);
  Get.put(DeleteClinicalItemUseCase(repo), permanent: true);
}

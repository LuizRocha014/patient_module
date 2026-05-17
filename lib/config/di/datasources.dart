import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

import 'package:patient_module/modules/data/datasource/local/patient_clinical_local_datasource.dart';

void initPatientDataSources(Database db) {
  if (Get.isRegistered<PatientClinicalLocalDatasource>()) {
    Get.delete<PatientClinicalLocalDatasource>();
  }
  Get.put<PatientClinicalLocalDatasource>(
    PatientClinicalLocalDatasource(db),
    permanent: true,
  );
}

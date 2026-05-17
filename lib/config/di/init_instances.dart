import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:patient_module/config/di/datasources.dart';
import 'package:patient_module/config/di/repositories.dart';
import 'package:patient_module/config/di/usecases.dart';

/// Registra datasources, repositório e casos de uso do [patient_module].
void initPatientInstances(Database db) {
  initPatientDataSources(db);
  initPatientRepositories();
  initPatientUseCases();
}

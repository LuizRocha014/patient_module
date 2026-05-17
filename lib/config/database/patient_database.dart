import 'dart:io';

import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:patient_module/config/di/init_instances.dart';

/// Abre o SQLite (FFI em desktop) e inicializa injeções do módulo.
Future<Database> openPatientModuleDatabaseAndInitDi() async {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final root = await getApplicationSupportDirectory();
  final dir = Directory(p.join(root.path, 'VidaClinic'));
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final path = p.join(dir.path, 'patient_clinical.db');

  final db = await openDatabase(
    path,
    version: 1,
    onConfigure: (d) async {
      await d.execute('PRAGMA foreign_keys = ON');
    },
    onCreate: (d, version) async {
      await d.execute('''
CREATE TABLE patients (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  full_name TEXT NOT NULL,
  document_id TEXT,
  birth_date TEXT,
  phone TEXT,
  notes TEXT,
  created_at TEXT NOT NULL
)
''');
      await d.execute('''
CREATE TABLE clinical_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id INTEGER NOT NULL,
  title TEXT NOT NULL,
  details TEXT,
  occurred_at TEXT NOT NULL,
  kind TEXT NOT NULL,
  FOREIGN KEY (patient_id) REFERENCES patients (id) ON DELETE CASCADE
)
''');
      await d.execute(
        'CREATE INDEX idx_clinical_items_patient ON clinical_items(patient_id)',
      );
    },
  );

  if (Get.isRegistered<Database>()) {
    Get.delete<Database>(force: true);
  }
  Get.put<Database>(db, permanent: true);
  initPatientInstances(db);
  return db;
}

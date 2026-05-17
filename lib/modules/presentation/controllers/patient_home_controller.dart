import 'package:get/get.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';
import 'package:patient_module/modules/domain/usecases/patient_usecases.dart';

class PatientHomeController extends GetxController {
  final patients = <PatientEntity>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final filterQuery = ''.obs;

  ListPatientsUseCase get _list => Get.find<ListPatientsUseCase>();
  SavePatientUseCase get _save => Get.find<SavePatientUseCase>();
  DeletePatientUseCase get _delete => Get.find<DeletePatientUseCase>();

  List<PatientEntity> get filtered {
    filterQuery.value;
    final q = filterQuery.value.trim().toLowerCase();
    if (q.isEmpty) return patients.toList();
    return patients.where((p) {
      if (p.fullName.toLowerCase().contains(q)) return true;
      if ((p.documentId ?? '').toLowerCase().contains(q)) return true;
      if ((p.phone ?? '').toLowerCase().contains(q)) return true;
      return false;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    refreshList();
  }

  Future<void> refreshList() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      patients.assignAll(await _list.call());
    } catch (e) {
      errorMessage.value = e.toString();
      patients.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<int> upsertPatient(PatientEntity draft) async {
    final id = await _save.call(draft);
    await refreshList();
    return id;
  }

  Future<void> removePatient(PatientEntity p) async {
    final id = p.id;
    if (id == null) return;
    await _delete.call(id);
    await refreshList();
  }
}

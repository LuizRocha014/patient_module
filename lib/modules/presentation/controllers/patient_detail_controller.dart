import 'package:get/get.dart';
import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';
import 'package:patient_module/modules/domain/usecases/patient_usecases.dart';

class PatientDetailController extends GetxController {
  PatientDetailController({required this.patientId});

  final int patientId;

  final patient = Rxn<PatientEntity>();
  final items = <ClinicalRecordItemEntity>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  GetPatientByIdUseCase get _getPatient => Get.find<GetPatientByIdUseCase>();
  ListClinicalItemsUseCase get _listItems => Get.find<ListClinicalItemsUseCase>();
  SaveClinicalItemUseCase get _saveItem => Get.find<SaveClinicalItemUseCase>();
  DeleteClinicalItemUseCase get _deleteItem =>
      Get.find<DeleteClinicalItemUseCase>();

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      patient.value = await _getPatient.call(patientId);
      items.assignAll(await _listItems.call(patientId));
    } catch (e) {
      errorMessage.value = e.toString();
      items.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<int> upsertItem(ClinicalRecordItemEntity draft) async {
    final id = await _saveItem.call(draft);
    await refreshItemsOnly();
    return id;
  }

  Future<void> refreshItemsOnly() async {
    try {
      items.assignAll(await _listItems.call(patientId));
    } catch (_) {
      items.clear();
    }
  }

  Future<void> removeItem(ClinicalRecordItemEntity row) async {
    final id = row.id;
    if (id == null) return;
    await _deleteItem.call(id);
    await refreshItemsOnly();
  }
}

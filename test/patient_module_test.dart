import 'package:flutter_test/flutter_test.dart';

import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';

void main() {
  test('ClinicalRecordKind fromStored faz fallback para other', () {
    expect(
      ClinicalRecordKind.fromStored('consultation'),
      ClinicalRecordKind.consultation,
    );
    expect(ClinicalRecordKind.fromStored('inexistente'), ClinicalRecordKind.other);
  });
}

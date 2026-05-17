import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';
import 'package:patient_module/modules/presentation/controllers/patient_home_controller.dart';
import 'package:patient_module/modules/presentation/widgets/patient_editor_sheet.dart';

class PatientHomePage extends StatefulWidget {
  const PatientHomePage({super.key});

  static const heroTagPatients = '/patients';

  @override
  State<PatientHomePage> createState() => _PatientHomePageState();
}

class _PatientHomePageState extends State<PatientHomePage> {
  late final PatientHomeController controller =
      Get.put(PatientHomeController(), tag: PatientHomePage.heroTagPatients);

  @override
  void dispose() {
    Get.delete<PatientHomeController>(
      tag: PatientHomePage.heroTagPatients,
    );
    super.dispose();
  }

  Future<void> _openEditor({PatientEntity? initial}) async {
    final drafted = await showPatientEditorSheet(context, initial: initial);
    if (drafted == null || !context.mounted) return;
    final newId = await controller.upsertPatient(drafted);
    if (!context.mounted) return;
    if (initial == null) {
      Get.toNamed('/patient/detail', arguments: newId);
    }
  }

  Future<void> _confirmDelete(PatientEntity p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir paciente?'),
        content: Text('Isso também remove todos os registros clínicos de ${p.fullName}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await controller.removePatient(p);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateFmt = DateFormat.yMd('pt_BR');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pacientes • Prontuário'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Get.back()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Paciente'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por nome, documento ou telefone…',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
              onChanged: (v) => controller.filterQuery.value = v,
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (controller.isLoading.value && controller.patients.isEmpty) {
                return const Expanded(child: Center(child: CircularProgressIndicator()));
              }
              final err = controller.errorMessage.value;
              if (err.isNotEmpty && controller.patients.isEmpty) {
                return Expanded(
                  child: Center(child: Text(err, textAlign: TextAlign.center)),
                );
              }
              final list = controller.filtered;
              if (controller.patients.isEmpty) {
                return Expanded(
                  child: Center(
                    child: Text(
                      'Nenhum paciente cadastrado. Toque em “Paciente”.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (list.isEmpty) {
                return Expanded(
                  child: Center(
                    child: Text(
                      'Nenhum resultado para o filtro.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                );
              }
              return Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.refreshList,
                  child: ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final p = list[index];
                      final sub = [
                        if (p.documentId != null && p.documentId!.isNotEmpty) p.documentId,
                        if (p.phone != null && p.phone!.isNotEmpty) p.phone,
                        if (p.birthDate != null) 'Nasc.: ${dateFmt.format(p.birthDate!.toLocal())}',
                      ].join(' • ');
                      return Material(
                        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            final id = p.id;
                            if (id != null) Get.toNamed('/patient/detail', arguments: id);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(child: Text(_initials(p.fullName))),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.fullName,
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                      ),
                                      if (sub.isNotEmpty)
                                        Text(sub, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (v) {
                                    if (v == 'edit') _openEditor(initial: p);
                                    if (v == 'del') _confirmDelete(p);
                                  },
                                  itemBuilder: (ctx) => const [
                                    PopupMenuItem(value: 'edit', child: Text('Editar cadastro')),
                                    PopupMenuDivider(),
                                    PopupMenuItem(value: 'del', child: Text('Excluir paciente')),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final p = name.trim().split(RegExp(r'\s+'));
    String one(String s) => s.isEmpty ? '' : s.substring(0, 1).toUpperCase();
    final a = one(p.isNotEmpty ? p.first : '?');
    final b = p.length > 1 ? one(p[1]) : '';
    return '$a$b';
  }
}

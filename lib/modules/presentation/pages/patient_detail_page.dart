import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';
import 'package:patient_module/modules/domain/usecases/patient_usecases.dart';
import 'package:patient_module/modules/presentation/controllers/patient_detail_controller.dart';
import 'package:patient_module/modules/presentation/widgets/clinical_item_editor_sheet.dart';
import 'package:patient_module/modules/presentation/widgets/patient_editor_sheet.dart';

class PatientDetailPage extends StatefulWidget {
  const PatientDetailPage({super.key, required this.patientId});

  final int patientId;

  @override
  State<PatientDetailPage> createState() => _PatientDetailPageState();
}

class _PatientDetailPageState extends State<PatientDetailPage> {
  late final PatientDetailController controller =
      Get.put(PatientDetailController(patientId: widget.patientId), tag: _tag);

  String get _tag => 'patient_detail_${widget.patientId}';

  @override
  void dispose() {
    Get.delete<PatientDetailController>(tag: _tag);
    super.dispose();
  }

  Future<void> _openItemEditor({ClinicalRecordItemEntity? initial}) async {
    final draft = await showClinicalItemEditorSheet(
      context,
      patientId: widget.patientId,
      initial: initial,
    );
    if (draft != null && mounted) await controller.upsertItem(draft);
  }

  Future<void> _confirmDeleteItem(ClinicalRecordItemEntity row) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir registro?'),
        content: Text('“${row.title}” será removido permanentemente.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true && mounted) await controller.removeItem(row);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'pt_BR');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prontuário do paciente'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Get.back()),
        actions: [
          IconButton(
            tooltip: 'Editar cadastro',
            onPressed: () async {
              final current = controller.patient.value;
              if (current == null) return;
              final draft = await showPatientEditorSheet(context, initial: current);
              if (draft != null && mounted) {
                await Get.find<SavePatientUseCase>().call(draft);
                await controller.refreshAll();
              }
            },
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openItemEditor(),
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('Registro'),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.patient.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final p = controller.patient.value;
        if (p == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                controller.errorMessage.value.isNotEmpty
                    ? controller.errorMessage.value
                    : 'Paciente não encontrado.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final items = controller.items.toList();

        return RefreshIndicator(
          onRefresh: controller.refreshAll,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                child: Text(
                                  _initialsOf(p.fullName),
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.fullName,
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      [
                                        if (p.documentId != null && p.documentId!.isNotEmpty)
                                          'Doc.: ${p.documentId}',
                                        if (p.phone != null && p.phone!.isNotEmpty) p.phone!,
                                        if (p.birthDate != null)
                                          'Nasc.: ${DateFormat.yMd('pt_BR').format(p.birthDate!.toLocal())}',
                                      ].join(' • '),
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (p.notes != null && p.notes!.trim().isNotEmpty) ...[
                            const Divider(height: 24),
                            Text('Observações', style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 6),
                            Text(p.notes!),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Itens do prontuário',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Nenhum item ainda. Toque em “Registro” para anotar consultas, exames e outros.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final row = items[index];
                      return Material(
                        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openItemEditor(initial: row),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(row.kind.label),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    const Spacer(),
                                    Text(
                                      dateFmt.format(row.occurredAt.toLocal()),
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (v) {
                                        if (v == 'edit') _openItemEditor(initial: row);
                                        if (v == 'del') _confirmDeleteItem(row);
                                      },
                                      itemBuilder: (ctx) => const [
                                        PopupMenuItem(value: 'edit', child: Text('Editar')),
                                        PopupMenuDivider(),
                                        PopupMenuItem(value: 'del', child: Text('Excluir')),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  row.title,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                ),
                                if (row.details != null && row.details!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(row.details!),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  static String _initialsOf(String name) {
    final p = name.trim().split(RegExp(r'\s+'));
    String one(String s) => s.isEmpty ? '' : s.substring(0, 1).toUpperCase();
    final a = one(p.isNotEmpty ? p.first : '?');
    final b = p.length > 1 ? one(p[1]) : '';
    return '$a$b';
  }
}

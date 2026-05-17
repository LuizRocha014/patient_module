import 'package:flutter/material.dart';
import 'package:patient_module/modules/domain/entities/clinical_record_item_entity.dart';

Future<ClinicalRecordItemEntity?> showClinicalItemEditorSheet(
  BuildContext context, {
  required int patientId,
  ClinicalRecordItemEntity? initial,
}) {
  return showModalBottomSheet<ClinicalRecordItemEntity>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: _ClinicalItemBody(patientId: patientId, initial: initial),
      );
    },
  );
}

class _ClinicalItemBody extends StatefulWidget {
  const _ClinicalItemBody({required this.patientId, this.initial});

  final int patientId;
  final ClinicalRecordItemEntity? initial;

  @override
  State<_ClinicalItemBody> createState() => _ClinicalItemBodyState();
}

class _ClinicalItemBodyState extends State<_ClinicalItemBody> {
  final _title = TextEditingController();
  final _details = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime _when = DateTime.now();
  ClinicalRecordKind _kind = ClinicalRecordKind.consultation;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    if (i != null) {
      _title.text = i.title;
      _details.text = i.details ?? '';
      _when = i.occurredAt;
      _kind = i.kind;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _pickWhen() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(1970),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (time == null) return;
    setState(() {
      _when = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final i = widget.initial;
    Navigator.of(context).pop(
      ClinicalRecordItemEntity(
        id: i?.id,
        patientId: widget.patientId,
        title: _title.text.trim(),
        details: _details.text.trim().isEmpty ? null : _details.text.trim(),
        occurredAt: _when,
        kind: _kind,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initial?.id == null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isNew ? 'Novo registro clínico' : 'Editar registro',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ClinicalRecordKind>(
              // ignore: deprecated_member_use
              value: _kind,
              decoration: const InputDecoration(
                labelText: 'Tipo',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final k in ClinicalRecordKind.values)
                  DropdownMenuItem(value: k, child: Text(k.label)),
              ],
              onChanged: (v) => setState(() => _kind = v ?? _kind),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if ((v ?? '').trim().length < 2) return 'Informe um título.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _details,
              minLines: 3,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Descrição / notas',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Data e hora: ${_when.toLocal()}'),
              trailing: IconButton(onPressed: _pickWhen, icon: const Icon(Icons.event)),
              onTap: _pickWhen,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                const Spacer(),
                FilledButton(onPressed: _submit, child: Text(isNew ? 'Adicionar' : 'Salvar')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

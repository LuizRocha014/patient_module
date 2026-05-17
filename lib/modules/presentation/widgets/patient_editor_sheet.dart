import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:patient_module/modules/domain/entities/patient_entity.dart';

/// Formulário de cadastro ou edição de paciente em bottom sheet / dialog.
Future<PatientEntity?> showPatientEditorSheet(
  BuildContext context, {
  PatientEntity? initial,
}) {
  return showModalBottomSheet<PatientEntity>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: _PatientEditorBody(initial: initial),
      );
    },
  );
}

class _PatientEditorBody extends StatefulWidget {
  const _PatientEditorBody({this.initial});

  final PatientEntity? initial;

  @override
  State<_PatientEditorBody> createState() => _PatientEditorBodyState();
}

class _PatientEditorBodyState extends State<_PatientEditorBody> {
  final _name = TextEditingController();
  final _doc = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _birth;
  final _nameKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    if (i != null) {
      _name.text = i.fullName;
      _doc.text = i.documentId ?? '';
      _phone.text = i.phone ?? '';
      _notes.text = i.notes ?? '';
      _birth = i.birthDate;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _doc.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickBirth() async {
    final base = DateTime(DateTime.now().year - 30);
    final d = await showDatePicker(
      context: context,
      initialDate: _birth ?? base,
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _birth = d);
  }

  void _submit() {
    if (!(_nameKey.currentState?.validate() ?? false)) return;
    final i = widget.initial;
    Navigator.of(context).pop(
      PatientEntity(
        id: i?.id,
        fullName: _name.text.trim(),
        documentId: _doc.text.trim().isEmpty ? null : _doc.text.trim(),
        birthDate: _birth,
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        createdAt: i?.createdAt ?? DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initial?.id == null;
    final title = isNew ? 'Novo paciente' : 'Editar paciente';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Form(
        key: _nameKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nome completo',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if ((v ?? '').trim().length < 2) {
                  return 'Informe o nome.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _doc,
              decoration: const InputDecoration(
                labelText: 'Documento (CPF, carteirinha…)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _birth == null
                    ? 'Data de nascimento'
                    : DateFormat.yMd('pt_BR').format(_birth!.toLocal()),
              ),
              subtitle: const Text('Toque para escolher (opcional)'),
              trailing: IconButton(
                onPressed: _pickBirth,
                icon: const Icon(Icons.calendar_today_outlined),
              ),
              onTap: _pickBirth,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Observações',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                const Spacer(),
                FilledButton(onPressed: _submit, child: Text(isNew ? 'Cadastrar' : 'Salvar')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../models/upcycling_request.dart';
import 'upcycling_form_fields.dart';

class UpcyclingHandoffForm extends StatefulWidget {
  const UpcyclingHandoffForm({
    required this.detail,
    required this.saving,
    required this.onSave,
    super.key,
  });

  final UpcyclingRequestDetail detail;
  final bool saving;
  final void Function(FabricHandoffMethod method, String note)? onSave;

  @override
  State<UpcyclingHandoffForm> createState() => _UpcyclingHandoffFormState();
}

class _UpcyclingHandoffFormState extends State<UpcyclingHandoffForm> {
  final _formKey = GlobalKey<FormState>();
  late FabricHandoffMethod? _method = widget.detail.handoffMethod;
  late final _note = TextEditingController(text: widget.detail.handoffLocation);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onSave?.call(_method!, _note.text);
  }

  @override
  Widget build(BuildContext context) {
    final deadline = widget.detail.fabricDeadline?.toLocal();
    final expired = deadline?.isBefore(DateTime.now()) ?? false;
    final canSave = !expired && widget.onSave != null;
    final localizations = MaterialLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          const Text('Rencana penyerahan kain', style: upcyclingFieldLabel),
          if (deadline != null)
            Text(
              'Tenggat ${localizations.formatShortDate(deadline)}, '
              '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(deadline))}',
              style: upcyclingFieldText,
            ),
          if (expired)
            const Text(
              'Tenggat penyerahan kain sudah lewat.',
              style: TextStyle(color: AppColors.danger),
            )
          else ...[
            const Text(
              'Admin akan mengoordinasikan lokasi drop-off atau alamat tujuan pengiriman.',
              style: upcyclingFieldText,
            ),
            DropdownButtonFormField<FabricHandoffMethod>(
              initialValue: _method,
              isExpanded: true,
              decoration: upcyclingInput('Pilih cara menyerahkan kain'),
              items: [
                for (final method in FabricHandoffMethod.values)
                  DropdownMenuItem(value: method, child: Text(method.label)),
              ],
              onChanged: canSave ? (method) => _method = method : null,
              validator: (method) =>
                  method == null ? 'Pilih cara menyerahkan kain.' : null,
            ),
            const Text(
              'Catatan penyerahan (opsional)',
              style: upcyclingFieldLabel,
            ),
            TextFormField(
              controller: _note,
              enabled: canSave,
              maxLength: 255,
              maxLines: 2,
              decoration: upcyclingInput('Contoh: waktu yang diinginkan')
                  .copyWith(counterText: ''),
            ),
            PrimaryActionButton(
              label: widget.saving ? 'Menyimpan…' : 'Simpan rencana penyerahan',
              fontSize: 14,
              expand: true,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              onPressed: canSave ? _save : null,
            ),
          ],
        ],
      ),
    );
  }
}

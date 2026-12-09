import 'package:flutter/material.dart';

import '../../../core/widgets/primary_action_button.dart';
import '../models/upcycling_request.dart';
import 'upcycling_form_fields.dart';

class UpcyclingProductDeliveryForm extends StatefulWidget {
  const UpcyclingProductDeliveryForm({
    required this.detail,
    required this.saving,
    required this.onSave,
    super.key,
  });

  final UpcyclingRequestDetail detail;
  final bool saving;
  final void Function(ProductDeliveryMethod method, String address)? onSave;

  @override
  State<UpcyclingProductDeliveryForm> createState() =>
      _UpcyclingProductDeliveryFormState();
}

class _UpcyclingProductDeliveryFormState
    extends State<UpcyclingProductDeliveryForm> {
  final _formKey = GlobalKey<FormState>();
  late ProductDeliveryMethod? _method = widget.detail.deliveryMethod;
  late final _address = TextEditingController(
    text: widget.detail.deliveryAddress,
  );

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _save() {
    final method = _method;
    if (!(_formKey.currentState?.validate() ?? false) || method == null) return;
    FocusScope.of(context).unfocus();
    widget.onSave?.call(method, _address.text);
  }

  @override
  Widget build(BuildContext context) {
    final canSave = widget.onSave != null;
    final addressLabel = switch (_method) {
      ProductDeliveryMethod.courier => 'Alamat pengiriman',
      ProductDeliveryMethod.dropOff => 'Lokasi pengambilan',
      null => 'Alamat atau lokasi pengambilan',
    };
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          const Text(
            'Harga sudah disetujui. Produksi akan dimulai setelah detail penerimaan disimpan.',
            style: upcyclingFieldText,
          ),
          const Text('Cara menerima produk *', style: upcyclingFieldLabel),
          DropdownButtonFormField<ProductDeliveryMethod>(
            initialValue: _method,
            isExpanded: true,
            decoration: upcyclingInput('Pilih cara menerima produk'),
            items: [
              for (final method in ProductDeliveryMethod.values)
                DropdownMenuItem(value: method, child: Text(method.label)),
            ],
            onChanged: canSave
                ? (method) => setState(() => _method = method)
                : null,
            validator: (method) =>
                method == null ? 'Pilih cara menerima produk.' : null,
          ),
          Text('$addressLabel *', style: upcyclingFieldLabel),
          TextFormField(
            controller: _address,
            enabled: canSave,
            maxLines: 2,
            maxLength: 255,
            decoration: upcyclingInput(addressLabel).copyWith(counterText: ''),
            validator: (value) => (value ?? '').trim().isEmpty
                ? '$addressLabel wajib diisi.'
                : null,
          ),
          PrimaryActionButton(
            label: widget.saving ? 'Menyimpan…' : 'Simpan detail penerimaan',
            expand: true,
            fontSize: 14,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            onPressed: canSave ? _save : null,
          ),
        ],
      ),
    );
  }
}

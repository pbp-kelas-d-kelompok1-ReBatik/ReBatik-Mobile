import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'donasi_history_page.dart';
import 'services/donasi_service.dart';

class DonasiFormPage extends StatefulWidget {
  const DonasiFormPage({super.key});

  @override
  State<DonasiFormPage> createState() => _DonasiFormPageState();
}

class _DonasiFormPageState extends State<DonasiFormPage> {
  final _service = DonasiService();

  final _formKeys = List.generate(3, (_) => GlobalKey<FormState>());

  final _controllers = {
    for (final key in [
      'donor_name',
      'whatsapp',
      'email',
      'address',
      'city',
      'item_name',
      'quantity',
      'description',
      'additional_notes',
    ])
      key: TextEditingController(),
  };

  int _step = 0;
  bool _loading = false;

  String? _donationType;
  String? _category;
  String? _condition;
  String? _method;

  DateTime? _pickupDate;
  XFile? _photo;
  Uint8List? _preview;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  String _value(String key) {
    return _controllers[key]!.text.trim();
  }

  Widget _field(
    String key,
    String label, {
    String? hint,
    int lines = 1,
    int? maxLength,
    bool required = true,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _controllers[key],
        maxLines: lines,
        maxLength: maxLength,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: AppColors.creamLight,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return '$label wajib diisi.';
          }

          return validator?.call(value);
        },
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required Map<String, String> options,
    required String? value,
    required ValueChanged<String?> onChanged,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.creamLight,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        items: options.entries.map((entry) {
          return DropdownMenuItem(value: entry.key, child: Text(entry.value));
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (required && value == null) {
            return 'Pilih $label.';
          }

          return null;
        },
      ),
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1800,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 5 * 1024 * 1024) {
        _message('Ukuran foto maksimal 5 MB.');
        return;
      }

      setState(() {
        _photo = image;
        _preview = bytes;
      });
    } catch (_) {
      if (mounted) {
        _message('Foto tidak dapat dibuka.');
      }
    }
  }

  String _dateValue(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  Future<void> _pickDate() async {
    final now = DateUtils.dateOnly(DateTime.now());

    final selected = await showDatePicker(
      context: context,
      initialDate: _pickupDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );

    if (!mounted || selected == null) return;

    setState(() {
      _pickupDate = selected;
    });
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _next() async {
    if (_loading) return;

    if (!_formKeys[_step].currentState!.validate()) {
      return;
    }

    if (_step < 2) {
      setState(() => _step++);
      return;
    }

    await _submit();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);

    try {
      await _service.createDonasi(
        fields: {
          for (final key in _controllers.keys) key: _value(key),
          'donation_type': _donationType!,
          'clothing_category': _category ?? '',
          'condition': _condition!,
          'donation_method': _method!,
          'pickup_date': _pickupDate == null ? '' : _dateValue(_pickupDate!),
        },
        photo: _photo,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle_rounded,
              size: 64,
              color: Colors.green,
            ),
            title: const Text('Donasi Berhasil!'),
            content: const Text(
              'Terima kasih sudah berbagi. '
              'Donasimu sedang menunggu konfirmasi.',
              textAlign: TextAlign.center,
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Lihat Riwayat'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DonasiHistoryPage()),
      );
    } catch (error) {
      if (mounted) {
        _message(error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<Widget> _donorFields() {
    return [
      _field(
        'donor_name',
        'Nama Donatur',
        hint: 'Nama lengkap',
        maxLength: 120,
      ),
      _field(
        'whatsapp',
        'Nomor WhatsApp',
        hint: '081234567890',
        maxLength: 25,
        keyboard: TextInputType.phone,
        validator: (value) {
          final text = value?.trim() ?? '';

          if (!RegExp(r'^\+?[0-9\s-]{8,25}$').hasMatch(text)) {
            return 'Nomor WhatsApp tidak valid.';
          }

          return null;
        },
      ),
      _field(
        'email',
        'Email',
        keyboard: TextInputType.emailAddress,
        validator: (value) {
          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
              .hasMatch(value?.trim() ?? '')) {
            return 'Email tidak valid.';
          }

          return null;
        },
      ),
      _field('city', 'Kota/Kabupaten', maxLength: 100),
      _field('address', 'Alamat Lengkap', lines: 3),
    ];
  }

  List<Widget> _itemFields() {
    return [
      _field(
        'item_name',
        'Nama Barang',
        hint: 'Contoh: Kemeja batik',
        maxLength: 150,
      ),
      _dropdown(
        label: 'Jenis Donasi',
        value: _donationType,
        options: const {
          'PAKAIAN': 'Pakaian',
          'KAIN': 'Kain Bekas',
          'HIJAB': 'Hijab/Aksesori',
          'LAINNYA': 'Lainnya',
        },
        onChanged: (value) {
          setState(() => _donationType = value);
        },
      ),
      _dropdown(
        label: 'Kategori Pakaian (Opsional)',
        value: _category,
        required: false,
        options: const {
          '': 'Tidak dipilih',
          'ANAK': 'Anak-anak',
          'DEWASA_LAKI': 'Dewasa laki-laki',
          'DEWASA_PEREMPUAN': 'Dewasa perempuan',
          'TIDAK_SPESIFIK': 'Tidak spesifik',
        },
        onChanged: (value) {
          setState(() => _category = value);
        },
      ),
      _field(
        'quantity',
        'Jumlah Barang (pcs)',
        keyboard: TextInputType.number,
        validator: (value) {
          final quantity = int.tryParse(value?.trim() ?? '');

          if (quantity == null || quantity < 1 || quantity > 32767) {
            return 'Masukkan jumlah yang valid.';
          }

          return null;
        },
      ),
      _dropdown(
        label: 'Kondisi Barang',
        value: _condition,
        options: const {
          'SANGAT_BAIK': 'Sangat Baik',
          'BAIK': 'Baik',
          'CUKUP': 'Cukup',
          'TIDAK_LAYAK': 'Tidak layak pakai',
        },
        onChanged: (value) {
          setState(() => _condition = value);
        },
      ),
      _field(
        'description',
        'Deskripsi Barang',
        hint: 'Motif, warna, bahan, dan kondisi',
        lines: 4,
      ),
      const Text(
        'Foto Barang (Opsional)',
        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.brown),
      ),
      const SizedBox(height: 10),
      InkWell(
        onTap: _pickPhoto,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 170,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.creamLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: _preview != null
              ? Image.memory(_preview!, fit: BoxFit.cover)
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 40,
                      color: AppColors.button,
                    ),
                    SizedBox(height: 10),
                    Text('Pilih foto dari galeri'),
                    Text('Maksimal 5 MB'),
                  ],
                ),
        ),
      ),
      if (_photo != null)
        TextButton.icon(
          onPressed: () {
            setState(() {
              _photo = null;
              _preview = null;
            });
          },
          icon: const Icon(Icons.delete_outline),
          label: const Text('Hapus Foto'),
        ),
    ];
  }

  List<Widget> _deliveryFields() {
    return [
      _dropdown(
        label: 'Metode Donasi',
        value: _method,
        options: const {
          'JEMPUT': 'Dijemput oleh pengelola',
          'KIRIM_SENDIRI': 'Saya mengirim sendiri',
        },
        onChanged: (value) {
          setState(() => _method = value);
        },
      ),
      ListTile(
        tileColor: AppColors.creamLight,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        leading: const Icon(
          Icons.calendar_month_outlined,
          color: AppColors.button,
        ),
        title: Text(
          _pickupDate == null
              ? 'Pilih Tanggal (Opsional)'
              : _dateValue(_pickupDate!),
        ),
        trailing: _pickupDate == null
            ? const Icon(Icons.chevron_right)
            : IconButton(
                onPressed: () {
                  setState(() => _pickupDate = null);
                },
                icon: const Icon(Icons.close),
              ),
        onTap: _pickDate,
      ),
      const SizedBox(height: 16),
      _field('additional_notes', 'Catatan Tambahan', lines: 4, required: false),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: AppColors.brown),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Setelah donasi dikirim, pengelola '
                'akan melakukan konfirmasi. '
                'Pantau status melalui halaman '
                'Riwayat Donasi.',
                style: TextStyle(color: AppColors.brown, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Informasi Donatur', 'Detail Barang', 'Pengiriman Barang'];

    final descriptions = [
      'Lengkapi data diri agar pengelola dapat '
          'menghubungimu.',
      'Ceritakan barang yang ingin kamu donasikan.',
      'Tentukan bagaimana barang akan diserahkan.',
    ];

    final fields = [_donorFields, _itemFields, _deliveryFields];

    return ReBatikScaffold(
      title: 'Form Donasi',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LANGKAH ${_step + 1} DARI 3',
                  style: const TextStyle(
                    color: AppColors.brownMuted,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: (_step + 1) / 3,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.button,
                  backgroundColor: AppColors.cream,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: ValueKey(_step),
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Form(
                  key: _formKeys[_step],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titles[_step],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brown,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(descriptions[_step]),
                      const SizedBox(height: 24),
                      ...fields[_step](),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.creamLight,
            child: Row(
              children: [
                if (_step > 0) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _loading
                          ? null
                          : () {
                              setState(() => _step--);
                            },
                      child: const Text('Kembali'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brown,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _loading ? null : _next,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(_step == 2 ? 'Kirim Donasi' : 'Lanjutkan'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import 'profile_overview.dart';
import 'services/profile_service.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({required this.profile, super.key});

  final ProfileData? profile;

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _phoneNumber = TextEditingController();
  final _address = TextEditingController();
  final _bio = TextEditingController();
  final _service = const ProfileService();

  XFile? _avatar;
  Uint8List? _avatarBytes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _displayName.text = widget.profile?.displayName ?? '';
    _phoneNumber.text = widget.profile?.phoneNumber ?? '';
    _address.text = widget.profile?.address ?? '';
    _bio.text = widget.profile?.bio ?? '';
  }

  @override
  void dispose() {
    _displayName.dispose();
    _phoneNumber.dispose();
    _address.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (bytes.length > 5 * 1024 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ukuran foto maksimal 5 MB.')),
      );
      return;
    }

    setState(() {
      _avatar = image;
      _avatarBytes = bytes;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;

    setState(() => _saving = true);

    try {
      await _service.saveProfile(
        profileExists: widget.profile != null,
        update: ProfileUpdate(
          displayName: _displayName.text.trim(),
          phoneNumber: _phoneNumber.text.trim(),
          address: _address.text.trim(),
          bio: _bio.text.trim(),
        ),
        avatar: _avatar,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } on ProfileException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _avatarPreview() {
    if (_avatarBytes != null) {
      return CircleAvatar(
        radius: 48,
        backgroundImage: MemoryImage(_avatarBytes!),
      );
    }

    final url = widget.profile?.avatarUrl;
    if (url != null && url.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          url,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _avatarFallback(),
        ),
      );
    }

    return _avatarFallback();
  }

  Widget _avatarFallback() => const CircleAvatar(
    radius: 48,
    backgroundColor: AppColors.drawerAvatar,
    child: Icon(Icons.person_outline, size: 42, color: AppColors.storyMahogany),
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.storyCard,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: validator,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Edit Profil'),
      body: ReBatikPageBackground(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Column(
                  children: [
                    _avatarPreview(),
                    TextButton.icon(
                      onPressed: _saving ? null : _pickAvatar,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Ubah Foto Profil'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _field(
                controller: _displayName,
                label: 'Nama Tampilan',
                maxLength: 100,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tampilan tidak boleh kosong.';
                  }
                  return null;
                },
              ),
              _field(
                controller: _phoneNumber,
                label: 'Nomor Telepon',
                keyboardType: TextInputType.phone,
                maxLength: 25,
              ),
              _field(controller: _address, label: 'Alamat', maxLines: 2),
              _field(
                controller: _bio,
                label: 'Bio',
                maxLines: 3,
                maxLength: 300,
              ),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_saving ? 'Menyimpan...' : 'Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

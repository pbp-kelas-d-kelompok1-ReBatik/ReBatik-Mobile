import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import 'upcycling_draft.dart';
import 'upcycling_fabric_image.dart';

const upcyclingFieldLabel = TextStyle(
  fontFamily: AppFonts.garamond,
  fontSize: 18,
  fontWeight: FontWeight.bold,
  color: AppColors.brownDark,
);

const upcyclingFieldText = TextStyle(
  fontFamily: AppFonts.garamond,
  fontSize: 17,
  color: AppColors.brownMuted,
);

InputDecoration upcyclingInput(String hint) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.upcyclingCardBorder),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: upcyclingFieldText,
    filled: true,
    fillColor: AppColors.upcyclingSurface,
    border: border,
    enabledBorder: border,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
  );
}

class UpcyclingChoiceField extends StatelessWidget {
  const UpcyclingChoiceField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.missingMessage,
    this.help,
    this.stretchLast = false,
    super.key,
  });

  final String label;
  final String? help;
  final Map<String, String> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final String missingMessage;
  final bool stretchLast;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: value,
      validator: (selection) => selection == null ? missingMessage : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: upcyclingFieldLabel),
          if (help != null) ...[
            const SizedBox(height: 6),
            Text(help!, style: upcyclingFieldText),
          ],
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final half = (constraints.maxWidth - spacing) / 2;
              final entries = options.entries.toList();
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (var index = 0; index < entries.length; index++)
                    SizedBox(
                      width:
                          stretchLast &&
                              entries.length.isOdd &&
                              index == entries.length - 1
                          ? constraints.maxWidth
                          : half,
                      child: _ChoiceTile(
                        label: entries[index].value,
                        selected: entries[index].key == field.value,
                        onTap: () {
                          final selected = entries[index].key;
                          field.didChange(selected);
                          onChanged(selected);
                        },
                      ),
                    ),
                ],
              );
            },
          ),
          if (field.errorText case final error?) _FieldError(error),
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: selected
            ? AppColors.actionAccent
            : AppColors.upcyclingCardBorder,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        shape: shape,
        color: selected ? AppColors.upcyclingSoft : AppColors.upcyclingSurface,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: upcyclingFieldLabel.copyWith(fontSize: 16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<List<XFile>> pickUpcyclingPhotos() => openFiles(
  acceptedTypeGroups: const [
    XTypeGroup(
      label: 'Foto',
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
      mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
      uniformTypeIdentifiers: [
        'public.jpeg',
        'public.png',
        'org.webmproject.webp',
      ],
    ),
  ],
);

class UpcyclingPhotosField extends StatefulWidget {
  const UpcyclingPhotosField({
    required this.label,
    required this.help,
    required this.initialPhotos,
    required this.onChanged,
    required this.pickPhotos,
    this.isRequired = false,
    this.savedPhotos = const [],
    super.key,
  });

  final String label;
  final String help;
  final List<XFile> initialPhotos;
  final ValueChanged<List<XFile>> onChanged;
  final Future<List<XFile>> Function() pickPhotos;
  final bool isRequired;
  final List<String> savedPhotos;

  @override
  State<UpcyclingPhotosField> createState() => _UpcyclingPhotosFieldState();
}

class _UpcyclingPhotosFieldState extends State<UpcyclingPhotosField> {
  bool _picking = false;
  String? _error;

  Future<void> _pick(FormFieldState<List<XFile>> field) async {
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final selected = await widget.pickPhotos();
      if (!mounted || selected.isEmpty) return;
      final current = field.value ?? const <XFile>[];
      if (widget.savedPhotos.length + current.length + selected.length >
          upcyclingPhotoLimit) {
        setState(() => _error = 'Maksimal 3 foto untuk bagian ini.');
        return;
      }
      for (final photo in selected) {
        final size = await photo.length();
        final imageName = photo.name.toLowerCase();
        if (size <= 0 ||
            size > upcyclingPhotoMaxBytes ||
            !['.jpg', '.jpeg', '.png', '.webp'].any(imageName.endsWith)) {
          if (mounted) {
            setState(
              () => _error = 'Pilih foto JPG, PNG, atau WebP maksimal 5 MB.',
            );
          }
          return;
        }
      }
      if (mounted) _update(field, [...current, ...selected]);
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Foto tidak bisa dibuka. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _update(FormFieldState<List<XFile>> field, List<XFile> photos) {
    field.didChange(photos);
    widget.onChanged(photos);
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) => FormField<List<XFile>>(
    initialValue: widget.initialPhotos,
    validator: (photos) =>
        widget.isRequired &&
            widget.savedPhotos.isEmpty &&
            (photos == null || photos.isEmpty)
        ? 'Tambahkan minimal satu foto.'
        : null,
    builder: (field) {
      final photos = field.value ?? const <XFile>[];
      final limitReached =
          widget.savedPhotos.length + photos.length >= upcyclingPhotoLimit;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.label, style: upcyclingFieldLabel),
          const SizedBox(height: 8),
          if (widget.savedPhotos.isNotEmpty) ...[
            Text('Foto tersimpan', style: upcyclingFieldText),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final photo in widget.savedPhotos)
                  SizedBox.square(
                    dimension: 58,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: UpcyclingFabricImage(path: photo),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Material(
            color: AppColors.upcyclingSurface,
            borderRadius: BorderRadius.circular(12),
            child: CustomPaint(
              foregroundPainter: const _UploadBorder(),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _picking || limitReached ? null : () => _pick(field),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.add,
                        size: 24,
                        color: AppColors.brownDark,
                      ),
                      Text(
                        _picking
                            ? 'Membuka foto…'
                            : limitReached
                            ? 'Batas foto tercapai'
                            : 'Tambah foto',
                        style: upcyclingFieldLabel,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.help,
                        textAlign: TextAlign.center,
                        style: upcyclingFieldText.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Maks. 3 gambar · 5 MB per gambar',
                        textAlign: TextAlign.center,
                        style: upcyclingFieldText.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          for (var index = 0; index < photos.length; index++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(photos[index].name),
              leading: const Icon(Icons.image_outlined),
              trailing: IconButton(
                tooltip: 'Hapus foto ${index + 1}',
                onPressed: _picking
                    ? null
                    : () {
                        final updated = [...photos]..removeAt(index);
                        _update(field, updated);
                      },
                icon: const Icon(Icons.close),
              ),
            ),
          if ((_error ?? field.errorText) case final error?) _FieldError(error),
        ],
      );
    },
  );
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(message, style: const TextStyle(color: AppColors.danger)),
  );
}

class _UploadBorder extends CustomPainter {
  const _UploadBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(12),
        ),
      );
    final paint = Paint()
      ..color = AppColors.actionAccent
      ..style = PaintingStyle.stroke;
    for (final metric in path.computeMetrics()) {
      for (double start = 0; start < metric.length; start += 9) {
        canvas.drawPath(
          metric.extractPath(start, math.min(start + 5, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_UploadBorder oldDelegate) => false;
}

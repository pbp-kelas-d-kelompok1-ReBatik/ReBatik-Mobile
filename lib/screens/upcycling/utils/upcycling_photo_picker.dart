import 'package:file_selector/file_selector.dart';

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

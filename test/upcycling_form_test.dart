import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/upcycling/screens/upcycling_form_page.dart';
import 'package:rebatik_mobile/screens/upcycling/screens/upcycling_request_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Tiga halaman menyimpan isian dan mengirim form multipart', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AuthSession.current = const AuthUser(username: 'rani');
    AuthSession.sessionId = 'test-session';
    AuthSession.csrfToken = 'test-csrf';
    addTearDown(AuthSession.clear);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    var submissions = 0;
    final client = MockClient((request) async {
      submissions++;
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/upcycling/requests/');
      expect(request.headers['x-csrftoken'], 'test-csrf');
      expect(
        request.headers['content-type'],
        startsWith('multipart/form-data;'),
      );
      final payload = utf8.decode(request.bodyBytes, allowMalformed: true);
      for (final (field, value) in [
        ('current_item_form', 'PANTS'),
        ('fabric', 'DENIM'),
        ('has_batik_pattern', 'YES'),
        ('category', 'POUCH'),
        ('product', 'PENCIL_CASE'),
        ('quantity', '1'),
        ('whatsapp', '+6281234567890'),
      ]) {
        expect(payload, contains('name="$field"\r\n\r\n$value\r\n'));
      }
      expect(payload, contains('name="fabric_photos"; filename="kain.png"'));
      return http.Response(
        jsonEncode({
          'id': '972ae928-c36c-4c8b-89aa-071d9a2a3bed',
          'reference_code': 'UPC-001',
          'product_name': 'Tempat Pensil',
          'fabric_label': 'Denim/jeans',
          'status': 'PENDING_ASSIGNMENT',
          'status_label': 'Menunggu penugasan artisan',
          'quantity': 1,
          'created_at': '2026-12-07T06:34:00Z',
          'status_timeline': [],
        }),
        201,
      );
    });
    final photo = XFile.fromData(
      Uint8List.fromList([137, 80, 78, 71]),
      path: 'kain.png',
      name: 'kain.png',
    );
    bool? submitted;

    Future<void> tapText(String label) async {
      final finder = find.text(label).first;
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await http.runWithClient(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  submitted = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) =>
                          UpcyclingFormPage(pickPhotos: () async => [photo]),
                    ),
                  );
                },
                child: const Text('Buka form'),
              ),
            ),
          ),
        ),
      );
      await tapText('Buka form');
      expect(find.text('Langkah 1 dari 3'), findsOneWidget);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(320, 720);
      await tester.pumpAndSettle();
      await tapText('Lanjut →');
      expect(find.text('Tambahkan minimal satu foto.'), findsOneWidget);
      final notice = find.byType(SnackBar);
      expect(
        find.descendant(
          of: notice,
          matching: find.textContaining('Pilih jenis bahan utama.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: notice,
          matching: find.textContaining('Tambahkan minimal satu foto.'),
        ),
        findsOneWidget,
      );
      await tapText('Celana');
      await tapText('Denim/jeans');
      await tapText('Ya, bermotif batik');
      await tapText('Tambah foto');
      expect(find.text('kain.png'), findsOneWidget);
      await tapText('Lanjut →');

      expect(find.text('Langkah 2 dari 3'), findsOneWidget);
      await tapText('Lanjut →');
      expect(
        find.descendant(
          of: notice,
          matching: find.textContaining('Pilih kategori produk.'),
        ),
        findsOneWidget,
      );
      await tapText('Pouch');
      final model = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(model);
      await tester.pumpAndSettle();
      await tester.tap(model);
      await tester.pumpAndSettle();
      await tapText('Tempat Pensil');
      await tapText('← Kembali');
      expect(find.text('kain.png'), findsOneWidget);
      await tapText('Lanjut →');
      expect(find.text('Tempat Pensil'), findsOneWidget);
      await tapText('Lanjut →');

      expect(find.text('Langkah 3 dari 3'), findsOneWidget);
      expect(find.text('Pouch · Tempat Pensil'), findsOneWidget);
      await tapText('Ajukan Upcycling →');
      expect(
        find.text('Masukkan nomor WhatsApp Indonesia yang valid.'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: notice,
          matching: find.textContaining('Masukkan nomor WhatsApp Indonesia'),
        ),
        findsOneWidget,
      );
      expect(submissions, 0);
      final phone = find.byKey(const ValueKey('whatsapp'));
      await tester.ensureVisible(phone);
      await tester.enterText(phone, '+6281234567890');
      await tapText('Ajukan Upcycling →');
      expect(submissions, 1);
      expect(submitted, isTrue);
      expect(find.text('Buka form'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, () => client);
  });

  testWidgets(
    'Edit memuat isian dan menyimpan perubahan tanpa mengunggah ulang foto',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      AuthSession.current = const AuthUser(username: 'rani');
      AuthSession.sessionId = 'test-session';
      AuthSession.csrfToken = 'test-csrf';
      addTearDown(AuthSession.clear);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      const id = '972ae928-c36c-4c8b-89aa-071d9a2a3bed';
      var saved = false;
      var refreshes = 0;
      http.Request? patchRequest;
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/upcycling/requests/$id/');
        if (request.method == 'PATCH') {
          patchRequest = request;
          saved = true;
        } else {
          expect(request.method, 'GET');
        }
        return http.Response(
          jsonEncode({
            'id': id,
            'reference_code': 'UPC-001',
            'product_name': 'Pouch',
            'fabric_label': 'Denim/jeans',
            'current_item_form': 'PANTS',
            'fabric': 'DENIM',
            'has_batik_pattern': 'YES',
            'category': 'POUCH',
            'product': 'POUCH',
            'whatsapp': '+6281234567890',
            'notes': saved ? '' : 'Catatan lama',
            'status': 'PENDING_ASSIGNMENT',
            'status_label': 'Menunggu penugasan artisan',
            'quantity': saved ? 3 : 2,
            'created_at': '2026-12-07T06:34:00Z',
            'status_timeline': [],
            'fabric_photos': [
              '/media/kain-1.png',
              '/media/kain-2.png',
              '/media/kain-3.png',
            ],
          }),
          200,
        );
      });

      Future<void> tapText(String label) async {
        final text = find.text(label);
        await tester.ensureVisible(text);
        await tester.pumpAndSettle();
        await tester.tap(text);
        await tester.pumpAndSettle();
      }

      await http.runWithClient(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: UpcyclingRequestPage(
              requestId: id,
              onChanged: () => refreshes++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tapText('Edit permintaan');
        expect(find.text('Edit Permintaan'), findsOneWidget);
        expect(find.text('Foto tersimpan'), findsOneWidget);
        expect(find.text('Batas foto tercapai'), findsOneWidget);
        await tapText('Lanjut →');
        await tapText('Lanjut →');

        final quantity = find.byKey(const ValueKey('quantity'));
        final notes = find.byKey(const ValueKey('notes'));
        expect(tester.widget<TextFormField>(quantity).initialValue, '2');
        expect(
          tester.widget<TextFormField>(notes).initialValue,
          'Catatan lama',
        );
        await tester.enterText(quantity, '3');
        await tester.ensureVisible(notes);
        await tester.enterText(notes, '');
        await tapText('Simpan Perubahan');
        expect(saved, isTrue);
        final request = patchRequest!;
        expect(request.headers['x-csrftoken'], 'test-csrf');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data;'),
        );
        expect(request.body, contains('name="quantity"\r\n\r\n3\r\n'));
        expect(
          request.body,
          matches(r'name="notes"\r\n(?:[^\r\n]+\r\n)*\r\n\r\n--'),
        );
        expect(request.body, isNot(contains('name="fabric_photos"')));
        expect(refreshes, 1);
        expect(find.text('3 produk'), findsOneWidget);
        expect(find.text('Catatan lama'), findsNothing);
        expect(tester.takeException(), isNull);
      }, () => client);
    },
  );
}

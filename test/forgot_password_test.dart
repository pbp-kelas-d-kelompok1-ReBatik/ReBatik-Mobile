import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:rebatik_mobile/screens/auth/forgot_password_page.dart';
import 'package:rebatik_mobile/screens/auth/login_page.dart';
import 'package:rebatik_mobile/screens/auth/reset_password_page.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';

AuthService _service(int status) => AuthService(
  client: MockClient((_) async => http.Response('{}', status)),
);

/// Layar tinggi supaya semua kolom halaman reset terlihat dan bisa diketuk.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Lupa password? di Sign In membuka halaman Lupa Password', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: _service(200))));

    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.text('Kirim Kode Reset'), findsOneWidget);
  });

  testWidgets('Email kosong atau tidak valid ditolak', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordPage(auth: _service(200))),
    );

    await tester.tap(find.text('Kirim Kode Reset'));
    await tester.pump();
    expect(find.text('Email wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'bukan-email');
    await tester.tap(find.text('Kirim Kode Reset'));
    await tester.pump();
    expect(find.text('Format email tidak valid'), findsOneWidget);
  });

  testWidgets('Email valid mengirim kode lalu membuka halaman reset', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: _service(200))));
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'alisa@example.com');
    await tester.tap(find.text('Kirim Kode Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa Password?'), findsNothing);
    expect(find.text('Atur Ulang Password'), findsOneWidget);
    expect(
      find.textContaining('kode reset password sudah dikirim'),
      findsOneWidget,
    );
  });

  testWidgets('Sudah punya kode? langsung membuka halaman reset', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordPage(auth: _service(200))),
    );

    await tester.tap(find.text('Sudah punya kode?'));
    await tester.pumpAndSettle();

    expect(find.byType(ResetPasswordPage), findsOneWidget);
  });

  testWidgets('Halaman reset memvalidasi kode dan password', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(home: ResetPasswordPage(auth: _service(200))),
    );

    await tester.tap(find.text('Simpan Password'));
    await tester.pump();
    expect(find.text('Kode dari email wajib diisi'), findsOneWidget);
    expect(find.text('Password baru wajib diisi'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'tanpa-titik');
    await tester.enterText(fields.at(1), 'Baru-98765');
    await tester.enterText(fields.at(2), 'beda-sekali');
    await tester.tap(find.text('Simpan Password'));
    await tester.pump();
    expect(find.text('Kode dari email tidak valid'), findsOneWidget);
    expect(find.text('Konfirmasi password tidak sama'), findsOneWidget);
  });

  testWidgets('Reset berhasil: kembali ke Sign In dengan pesan sukses', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: _service(200))));
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sudah punya kode?'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Mg.abc-123');
    await tester.enterText(fields.at(1), 'Baru-98765');
    await tester.enterText(fields.at(2), 'Baru-98765');
    await tester.tap(find.text('Simpan Password'));
    await tester.pumpAndSettle();

    expect(find.text('Atur Ulang Password'), findsNothing);
    expect(find.textContaining('Password berhasil diperbarui'), findsOneWidget);
  });

  testWidgets('Server tanpa endpoint reset menampilkan pesan jelas', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordPage(auth: _service(404))),
    );

    await tester.enterText(find.byType(TextFormField), 'alisa@example.com');
    await tester.tap(find.text('Kirim Kode Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.textContaining('belum tersedia di server'), findsOneWidget);
  });
}

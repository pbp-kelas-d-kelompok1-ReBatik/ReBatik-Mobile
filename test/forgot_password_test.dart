import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:rebatik_mobile/screens/auth/forgot_password_page.dart';
import 'package:rebatik_mobile/screens/auth/login_page.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';

AuthService _service(int status) => AuthService(
  client: MockClient((_) async => http.Response('{}', status)),
);

void main() {
  testWidgets('Lupa password? di Sign In membuka halaman Lupa Password', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: _service(200))));

    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.text('Kirim Link Reset'), findsOneWidget);
  });

  testWidgets('Email kosong atau tidak valid ditolak', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordPage(auth: _service(200))),
    );

    await tester.tap(find.text('Kirim Link Reset'));
    await tester.pump();
    expect(find.text('Email wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'bukan-email');
    await tester.tap(find.text('Kirim Link Reset'));
    await tester.pump();
    expect(find.text('Format email tidak valid'), findsOneWidget);
  });

  testWidgets('Email valid mengirim link lalu kembali ke Sign In', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: _service(200))));
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'alisa@example.com');
    await tester.tap(find.text('Kirim Link Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa Password?'), findsNothing);
    expect(
      find.textContaining('link reset password sudah dikirim'),
      findsOneWidget,
    );
  });

  testWidgets('Server tanpa endpoint reset menampilkan pesan jelas', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordPage(auth: _service(404))),
    );

    await tester.enterText(find.byType(TextFormField), 'alisa@example.com');
    await tester.tap(find.text('Kirim Link Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.textContaining('belum tersedia di server'), findsOneWidget);
  });
}

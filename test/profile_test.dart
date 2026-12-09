import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/profile/profile_overview.dart';
import 'package:rebatik_mobile/screens/profile/services/profile_service.dart';

Map<String, dynamic> _overviewJson() => {
  'user': {
    'id': 1,
    'username': 'dhafa',
    'email': 'dhafa@example.com',
    'role': 'eco_member',
  },
  'profile': {
    'id': 1,
    'display_name': 'Dhafa',
    'phone_number': '081234567890',
    'address': 'Depok',
    'bio': 'ReBatik member',
    'avatar_url': null,
  },
  'summary': {
    'donation_count': 3,
    'upcycling_count': 2,
    'completed_upcycling_count': 1,
    'saved_weight_kg': '1.250',
    'available_points': 150,
    'lifetime_points': 200,
    'order_count': 1,
  },
  'recent_donations': [],
  'recent_upcycling': [],
  'recent_transactions': [],
  'recent_custom_orders': [],
};

http.Response _json(Object data, [int status = 200]) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json'},
);

void _signIn() {
  AuthSession.current = const AuthUser(username: 'dhafa');
  AuthSession.sessionId = 'test-session';
  AuthSession.csrfToken = 'test-csrf';
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthSession.clear();
  });

  tearDown(AuthSession.clear);

  test('ProfileOverview membaca data dari JSON', () {
    final overview = ProfileOverview.fromJson(_overviewJson());

    expect(overview.user.username, 'dhafa');
    expect(overview.displayName, 'Dhafa');
    expect(overview.summary.donationCount, 3);
    expect(overview.summary.savedWeightKg, 1.25);
  });

  test('ProfileOverview tetap bisa dibaca tanpa UserProfile', () {
    final data = _overviewJson()..['profile'] = null;
    final overview = ProfileOverview.fromJson(data);

    expect(overview.profile, isNull);
    expect(overview.displayName, 'dhafa');
  });

  test('ProfileService mengambil overview dari API', () async {
    _signIn();
    late http.Request request;

    await http.runWithClient(
      () async {
        final overview = await const ProfileService().fetchOverview();

        expect(overview.user.username, 'dhafa');
        expect(overview.summary.donationCount, 3);
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/profile/overview/');
        expect(
          request.headers['cookie'],
          'sessionid=test-session; csrftoken=test-csrf',
        );
      },
      () => MockClient((sent) async {
        request = sent;
        return _json(_overviewJson());
      }),
    );
  });

  test('ProfileService mengirim PATCH dengan CSRF', () async {
    _signIn();
    late http.Request request;

    await http.runWithClient(
      () async {
        await const ProfileService().saveProfile(
          profileExists: true,
          update: const ProfileUpdate(
            displayName: 'Dhafa Baru',
            phoneNumber: '081234567890',
            address: 'Depok',
            bio: 'ReBatik member',
          ),
        );

        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/v1/profile/');
        expect(request.headers['x-csrftoken'], 'test-csrf');
        expect(jsonDecode(request.body)['display_name'], 'Dhafa Baru');
      },
      () => MockClient((sent) async {
        request = sent;
        return _json({'id': 1});
      }),
    );
  });

  test('ProfileService meminta login kembali jika API menolak sesi', () async {
    _signIn();

    await expectLater(
      http.runWithClient(
        () => const ProfileService().fetchOverview(),
        () => MockClient((_) async => _json({'detail': 'Unauthorized'}, 401)),
      ),
      throwsA(
        isA<ProfileException>().having(
          (error) => error.requiresLogin,
          'requiresLogin',
          true,
        ),
      ),
    );
  });
}

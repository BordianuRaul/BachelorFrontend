import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/services/app_usage_service.dart';
import 'package:frontend/src/services/auth_service.dart';
import 'package:frontend/src/services/habit_service.dart';
import 'package:frontend/src/services/srhi_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Login returns `token-<email>`; every other request has its token recorded.
class FakeBackend {
  final authHeaders = <String?>[];
  void Function()? onLastUpdate;

  late final client = MockClient((request) async {
    final endpoint = request.url.pathSegments.last;
    if (endpoint == 'login') {
      final email = jsonDecode(request.body)['email'];
      return http.Response(
        jsonEncode({
          'token': 'token-$email',
          'user': {
            'id': '1',
            'email': email,
            'firstName': 'First',
            'lastName': 'Last',
            'password': '',
          },
        }),
        200,
      );
    }
    authHeaders.add(request.headers['Authorization']);
    if (endpoint == 'lastUpdate') {
      onLastUpdate?.call();
      return http.Response(DateTime.now().toIso8601String(), 200);
    }
    final status = switch (endpoint) { 'addHabit' => 201, 'bulk' => 202, _ => 200 };
    return http.Response('[]', status);
  });

  Future<void> run(Future<void> Function() body) =>
      http.runWithClient(body, () => client);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    FlutterSecureStorage.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('app_usage_channel'), (_) async => {});
    messenger.setMockMethodCallHandler(
        const MethodChannel('installed_apps'), (_) async => []);
  });

  // Each call, with the number of requests it makes.
  final calls = <String, (Future<void> Function(), int)>{
    'addHabit': (() => HabitService().addHabit('Reading'), 1),
    'submitSRHI': (() => SRHIService().submitSRHI([1, 2, 3]), 1),
    'fetchPossibleHabits': (() => AppUsageService().fetchPossibleHabits(), 1),
    'transferAppUsageInfo': (() => AppUsageService().transferAppUsageInfo(), 2),
  };

  calls.forEach((name, entry) {
    final (call, requests) = entry;

    test('$name sends the new token after logging in as someone else',
        () async {
      await backend.run(() async {
        await AuthService().login('ana', 'pw');
        await call();
        await AuthService().logout();
        await AuthService().login('bob', 'pw');
        await call();
      });

      expect(backend.authHeaders, [
        ...List.filled(requests, 'Bearer token-ana'),
        ...List.filled(requests, 'Bearer token-bob'),
      ]);
    });

    test('$name sends nothing after logout', () async {
      await backend.run(() async {
        await AuthService().login('ana', 'pw');
        await AuthService().logout();
        await expectLater(call(), throwsException);
      });

      expect(backend.authHeaders, isEmpty);
    });
  });

  test('one sync keeps one token when the user changes halfway', () async {
    backend.onLastUpdate = () => AuthService.token = 'token-bob';

    await backend.run(() async {
      await AuthService().login('ana', 'pw');
      await AppUsageService().transferAppUsageInfo();
    });

    expect(backend.authHeaders, ['Bearer token-ana', 'Bearer token-ana']);
  });
}

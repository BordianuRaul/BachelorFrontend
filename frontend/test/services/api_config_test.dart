import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/services/api_config.dart';
import 'package:frontend/src/services/app_usage_service.dart';
import 'package:frontend/src/services/auth_service.dart';
import 'package:frontend/src/services/habit_service.dart';
import 'package:frontend/src/services/srhi_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUp(() => AuthService.token = 'token');

  // Expected URLs are built from apiBaseUrl, so these also pass when the suite
  // runs with --dart-define=API_BASE_URL=...
  final calls = <String, Future<Object?> Function()>{
    '/api/users/getHabits': () => AuthService().getHabitsForUser(),
    '/api/users/addHabit': () => HabitService().addHabit('Reading'),
    '/api/SRHI/result': () => SRHIService().submitSRHI([1, 2, 3]),
    '/api/appUsage/findPossibleHabits': () =>
        AppUsageService().fetchPossibleHabits(),
  };

  calls.forEach((path, call) {
    test('$path is requested on apiBaseUrl', () async {
      final requested = <Uri>[];
      final client = MockClient((request) async {
        requested.add(request.url);
        return http.Response('[]', path.endsWith('addHabit') ? 201 : 200);
      });

      await http.runWithClient(call, () => client);

      expect(requested, [Uri.parse('$apiBaseUrl$path')]);
    });
  });

  test('defaults to the physical-device address', () {
    expect(apiBaseUrl, 'http://192.168.1.219:8080');
  },
      skip: const bool.hasEnvironment('API_BASE_URL')
          ? 'overridden by --dart-define'
          : false);
}

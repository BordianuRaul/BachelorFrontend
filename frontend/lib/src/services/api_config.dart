/// Scheme, host and port of the backend, without a trailing slash.
///
/// Override it per run or build, e.g. for the emulator:
/// `--dart-define=API_BASE_URL=http://10.0.2.2:8080`
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.1.219:8080',
);

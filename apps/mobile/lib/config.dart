/// Backend address. Override at run time:
///   flutter run --dart-define=API_URL=http://192.168.1.10:8000
///
/// The default `10.0.2.2` is how the Android emulator reaches the host machine.
/// On a real phone, use the LAN IP of the computer running the API.
const String apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

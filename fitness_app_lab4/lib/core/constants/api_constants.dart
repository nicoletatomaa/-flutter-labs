/// Adresele serviciului Web REST.
class ApiConstants {
  const ApiConstants._();

  /// Se poate schimba la build: --dart-define=API_BASE_URL=...
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://test-api-jlbn.onrender.com/lab2026/v3',
  );

  static const feed = '/feed';
  static const feedDetails = '/feed/details';

  /// Serverul de pe Render "adoarme" când nu e folosit, iar prima cerere
  /// poate dura ~30-50 s, de aceea timeout-ul e generos.
  static const timeout = Duration(seconds: 60);
}

/// Configuration d'exécution, lue depuis les `--dart-define`.
///
/// Exemple : `flutter run --dart-define=WAMI_FAKE_BACKEND=false
/// --dart-define=WAMI_API_URL=https://api.wami.bj`.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.useFakeBackend,
    required this.showDevTools,
    this.fakeLatency = const Duration(milliseconds: 700),
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      apiBaseUrl: String.fromEnvironment(
        'WAMI_API_URL',
        // À valider : URL de l'API WAMI (cahier des charges, section 3.4).
        defaultValue: 'https://api.wami.example/v1',
      ),
      useFakeBackend: bool.fromEnvironment('WAMI_FAKE_BACKEND', defaultValue: true),
      showDevTools: bool.fromEnvironment('WAMI_DEV_TOOLS', defaultValue: true),
    );
  }

  /// Adresse de base des API REST (préfixe `/v1` compris).
  final String apiBaseUrl;

  /// `true` : les sources de données simulées remplacent les appels HTTP.
  final bool useFakeBackend;

  /// Affiche la galerie des composants et le choix iOS/Android dans Réglages.
  /// Toujours `false` en production.
  final bool showDevTools;

  /// Délai artificiel des sources simulées, pour voir les états de chargement.
  final Duration fakeLatency;
}

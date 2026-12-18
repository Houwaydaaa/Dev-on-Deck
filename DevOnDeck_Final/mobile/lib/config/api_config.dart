
// Configuration de l'application : valeurs modifiables au lancement (--dart-define).
class ApiConfig {
  // false : connexion réelle au backend Spring Boot.
  // true : mode démonstration.
  static const bool modeDemo = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );

  // Adresse du backend Spring Boot (port 8081).
  //
  // Émulateur Android : http://10.0.2.2:8081
  // Chrome / Windows : http://localhost:8081
  // Téléphone réel : http://IP_DU_PC:8081

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );
}

// Configuration de l'application : valeurs modifiables au lancement.
class ApiConfig {
  // false : connexion réelle au backend Spring Boot.
  // true : mode démonstration.
  static const bool modeDemo = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );

  // Edge / Chrome sur Windows : localhost:8081
  // Émulateur Android : http://10.0.2.2:8081
  // Téléphone réel : http://IP_DU_PC:8081

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8081',
  );
}

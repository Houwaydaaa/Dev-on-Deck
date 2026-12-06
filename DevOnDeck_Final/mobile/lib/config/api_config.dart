// Configuration de l'application : valeurs modifiables au lancement (--dart-define).
class ApiConfig {
  // false (défaut) : connexion réelle au backend Spring Boot.
  // true : mode démonstration (boutons « Tester : Développeur / Organisation / Administrateur »).
  static const bool modeDemo = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );

  // Depuis l'émulateur Android, 10.0.2.2 désigne le PC hôte.
  // Chrome / Windows / iOS : --dart-define=API_BASE_URL=http://localhost:8080
  // Téléphone réel : l'adresse IP du PC (ex. http://192.168.1.20:8080).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );
}

class Config {
  /// 10.0.2.2 = machine hôte vue depuis l'émulateur Android.
  /// Téléphone réel : flutter run --dart-define=API_URL=http://IP_DU_PC:8080/api/v1
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );
}

class ExpirySettings {
  ExpirySettings._internal();

  static final ExpirySettings _instance = ExpirySettings._internal();
  factory ExpirySettings() => _instance;

  /// Días ANTES de caducar para considerar "Remate"
  int remateDaysBefore = 3;

  /// Días DESPUÉS de caducar para considerar "Crítico"
  /// (producto ya lleva varios días vencido).
  int criticoDaysAfter = 0;
}
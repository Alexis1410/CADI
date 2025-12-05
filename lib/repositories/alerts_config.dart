class AlertsConfig {
  AlertsConfig._internal();

  static final AlertsConfig instance = AlertsConfig._internal();

  /// Días antes de caducar para considerar "Remate".
  int diasAntesRemate = 3;

  /// Días después de la caducidad para considerarlo aún "crítico".
  /// (Puedes usarlo en el futuro para marcar caducados muy viejos).
  int diasDespuesCritico = 0;
}
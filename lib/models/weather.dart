/// The current weather in Dahab, read from the Open-Meteo API.
class Weather {
  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.code,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final values =
        current is Map<String, dynamic> ? current : <String, dynamic>{};
    return Weather(
      temperature: (values['temperature_2m'] as num?)?.toDouble() ?? 0,
      windSpeed: (values['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      code: (values['weather_code'] as num?)?.toInt() ?? 0,
    );
  }

  final double temperature;
  final double windSpeed;

  /// The WMO weather code sent by Open-Meteo, e.g. 0 means a clear sky.
  final int code;

  String get description {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Cloudy';
  }
}

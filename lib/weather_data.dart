class WeatherData {
  final String city;
  final double temperature;
  final int humidity;
  final int weatherCode;

  WeatherData({
    required this.city,
    required this.temperature,
    required this.humidity,
    required this.weatherCode,
  });

  factory WeatherData.fromJson(String city, Map<String, dynamic> json) {
    final current = json['current'];
    return WeatherData(
      city: city,
      temperature: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      weatherCode: (current['weather_code'] as num).toInt(),
    );
  }
}

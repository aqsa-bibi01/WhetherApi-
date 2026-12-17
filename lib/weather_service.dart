import 'dart:convert';
import 'package:http/http.dart' as http;
import 'weather_data.dart';

class WeatherService {
  Future<WeatherData> getWeather(String city) async {
    final geoHost = 'geocoding-api.' + 'open-meteo.' + 'com';
    final apiHost = 'api.' + 'open-meteo.' + 'com';

    // A. Convert the city name into coordinates.
    final geoUri = Uri.https(
      geoHost,
      '/v1/search',
      {
        'name': city,
        'count': '1',
        'language': 'en',
        'format': 'json',
      },
    );

    final geoResponse = await http.get(geoUri);

    if (geoResponse.statusCode != 200) {
      throw Exception('Could not find the location. Try again.');
    }

    final geoData = jsonDecode(geoResponse.body);
    final results = geoData['results'];

    if (results == null || results.isEmpty) {
      throw Exception('City not found. Check the spelling.');
    }

    final location = results[0];
    final latitude = location['latitude'];
    final longitude = location['longitude'];
    final cityName = location['name'].toString();

    // B. Request current weather using the coordinates.
    final weatherUri = Uri.https(
      apiHost,
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': 'temperature_2m,relative_humidity_2m,weather_code',
        'temperature_unit': 'celsius',
        'timezone': 'auto',
      },
    );

    final weatherResponse = await http.get(weatherUri);

    if (weatherResponse.statusCode != 200) {
      throw Exception('Weather service is not responding.');
    }

    final weatherJson = jsonDecode(weatherResponse.body);
    return WeatherData.fromJson(cityName, weatherJson);
  }
}

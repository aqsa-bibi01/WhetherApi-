import 'package:flutter/material.dart';
import 'weather_data.dart';
import 'weather_service.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController cityController =
      TextEditingController(text: 'Rawalpindi');

  final WeatherService weatherService = WeatherService();

  WeatherData? weather;
  bool isLoading = false;
  String? errorMessage;

  Future<void> searchWeather() async {
    final city = cityController.text.trim();

    if (city.isEmpty) {
      setState(() {
        errorMessage = 'Please enter a city name.';
        weather = null;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      weather = null;
    });

    try {
      final result = await weatherService.getWeather(city);

      if (!mounted) return;
      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // Simplified to only return Sunny, Cloudy, or Rainy
  String weatherDescription(int code) {
    if (code == 0) return 'Sunny';
    if ([1, 2, 3, 45, 48].contains(code)) return 'Cloudy';
    return 'Rainy';
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Information'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: 'Enter city name',
                hintText: 'For example: Rawalpindi',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
              ),
              onSubmitted: (_) => searchWeather(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : searchWeather,
                child: const Text('Get Weather'),
              ),
            ),
            const SizedBox(height: 20),
            if (isLoading) const CircularProgressIndicator(),
            if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            if (weather != null) ...[
              const Icon(
                Icons.wb_sunny,
                size: 65,
                color: Colors.orange,
              ),
              Text(
                weather!.city,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${weather!.temperature.toStringAsFixed(1)} °C',
                style: const TextStyle(fontSize: 35),
              ),
              Text(weatherDescription(weather!.weatherCode)),
              const Divider(height: 30),
              Text('Humidity: ${weather!.humidity}%'),
            ],
          ],
        ),
      ),
    );
  }
}

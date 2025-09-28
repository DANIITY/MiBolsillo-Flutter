import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Weather {
  final double temperature;
  final String time;

  Weather({
    required this.temperature,
    required this.time,
  });

  factory Weather.fromJson(Map<String, dynamic> json, int index) {
    return Weather(
      temperature: json['hourly']['temperature_2m'][index],
      time: json['hourly']['time'][index],
    );
  }
}

class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';
  static const double _latitude = 19.6049;
  static const double _longitude = -99.0606;

  Weather? _weather;
  bool _isLoading = false;

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
    });

    final url = '$_baseUrl?latitude=$_latitude&longitude=$_longitude&hourly=temperature_2m';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Seleccionar el primer registro como ejemplo
        setState(() {
          _weather = Weather.fromJson(data, 0);
        });
      } else {
        throw Exception('Failed to fetch weather');
      }
    } catch (e) {
      print(e);
      setState(() {
        _weather = null; // Manejo explícito
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Open-Meteo Weather App'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _fetchWeather,
              child: const Text('Get Weather'),
            ),
            const SizedBox(height: 16.0),
            if (_isLoading) const CircularProgressIndicator(),
            if (_weather != null && !_isLoading)
              Column(
                children: [
                  Text(
                    'Temperature: ${_weather!.temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Time: ${_weather!.time}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherScreen(),
    );
  }
}

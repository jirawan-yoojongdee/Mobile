import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Weather extends StatefulWidget {
  const Weather({super.key});

  @override
  _WeatherState createState() => _WeatherState();
}

class _WeatherState extends State<Weather> {
  WeatherData? weatherData;

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  // ------------------- ดึงข้อมูลจาก API -------------------
  Future<void> fetchWeather() async {
    final url = Uri.parse(
      'https://api.waqi.info/feed/here/?token=f728c2eebf30edc0394cbac1084f1407c497a257',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        setState(() {
          weatherData = WeatherData.fromJson(responseData);
        });
      } else {
        setState(() {
          weatherData = WeatherData(city: 'Error', aqi: 0, temperature: 0);
        });
      }
    } catch (e) {
      setState(() {
        weatherData = WeatherData(city: 'Error', aqi: 0, temperature: 0);
      });
    }
  }

  // ------------------- ฟังก์ชันแปลง AQI → String -------------------
  String getAqiScale(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy for Sensitive Groups';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  Color getAqiColor(int aqi) {
    if (aqi <= 50) return Color(0xFFa0cf31);
    if (aqi <= 100) return Colors.yellow[700]!;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return const Color.fromARGB(255, 254, 38, 23);
    if (aqi <= 300) return Colors.purple;
    return Colors.brown;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        appBar: AppBar(
          title: Text('Air Quality Index'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        extendBodyBehindAppBar: true,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.fromARGB(255, 34, 211, 255),
                Color.fromARGB(255, 250, 250, 250),
              ],
            ),
          ),
          child: Center(
            child: weatherData == null
                ? const CircularProgressIndicator(color: Colors.white)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${weatherData!.aqi}',
                        style: TextStyle(
                          fontSize: 110,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Mitr',
                          color: getAqiColor(weatherData!.aqi),
                          shadows: [
                            Shadow(
                              offset: Offset(4.0, 2.0), // ระยะเลื่อนเงา (x, y)
                              blurRadius: 5.0, // ความฟุ้งของเงา
                              color: const Color.fromARGB(
                                115,
                                255,
                                255,
                                255,
                              ), // สีเงา
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),

                      Text(
                        weatherData!.city,
                        style: const TextStyle(
                          fontSize: 24,
                          fontFamily: 'Kanit',
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Text(
                        'Air Quality: ${getAqiScale(weatherData!.aqi)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: getAqiColor(weatherData!.aqi),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),

                      Text(
                        'Temperature: ${weatherData!.temperature.toStringAsFixed(1)} °C',
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),

                      ElevatedButton.icon(
                        onPressed: fetchWeather,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          foregroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ------------------- Model Class -------------------
class WeatherData {
  final String city;
  final int aqi;
  final double temperature;

  WeatherData({
    required this.city,
    required this.aqi,
    required this.temperature,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      city: json['data']['city']['name'] ?? 'Unknown',
      aqi: json['data']['aqi'] ?? 0,
      temperature: (json['data']['iaqi']['t']['v'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'city': city, 'aqi': aqi, 'temperature': temperature};
  }
}

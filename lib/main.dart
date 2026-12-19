
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WeatherlyApp());
}

class WeatherlyApp extends StatelessWidget {
  const WeatherlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weatherly',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorSchemeSeed: Colors.indigo,
      ),
      home: const WeatherHome(),
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final TextEditingController cityController =
  TextEditingController(text: 'Coimbatore');

  bool isLoading = false;
  String? error;

  Map<String, dynamic>? weather;
  String city = 'Coimbatore';
  String country = '';

  @override
  void initState() {
    super.initState();
    fetchWeather('Coimbatore');
  }

  Future<void> fetchWeather(String cityName) async {
    if (cityName.trim().isEmpty) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      // Step 1: Get city coordinates
      final geoUrl = Uri.https(
        'geocoding-api.open-meteo.com',
        '/v1/search',
        {
          'name': cityName.trim(),
          'count': '1',
          'language': 'en',
          'format': 'json',
        },
      );

      final geoResponse = await http.get(geoUrl);

      if (geoResponse.statusCode != 200) {
        throw Exception('Unable to find location.');
      }

      final geoData = jsonDecode(geoResponse.body);
      final results = geoData['results'];

      if (results == null || results.isEmpty) {
        throw Exception('City not found. Try another city.');
      }

      final location = results[0];

      // Step 2: Fetch weather information
      final weatherUrl = Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        {
          'latitude': location['latitude'].toString(),
          'longitude': location['longitude'].toString(),
          'current': 'temperature_2m,relative_humidity_2m,'
              'apparent_temperature,is_day,precipitation,'
              'weather_code,wind_speed_10m',
          'timezone': 'auto',
        },
      );

      final response = await http.get(weatherUrl);

      if (response.statusCode != 200) {
        throw Exception('Unable to fetch weather data.');
      }

      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        weather = data['current'];
        city = location['name'];
        country = location['country'] ?? '';
        cityController.text = city;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  String getWeatherDescription(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snowy';
    if (code <= 82) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Cloudy';
  }

  IconData getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.cloud_rounded;
    if (code <= 48) return Icons.foggy;
    if (code <= 67 || code <= 82) {
      return Icons.water_drop_rounded;
    }
    if (code >= 95) return Icons.thunderstorm_rounded;
    return Icons.cloud_queue_rounded;
  }

  Widget detailCard(
      IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 12),
            Text(label,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF101C45),
              Color(0xFF263F80),
              Color(0xFF536DB5),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WEATHERLY',
                  style: TextStyle(
                    color: Colors.white70,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Weather Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),

                // Search field
                TextField(
                  controller: cityController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Enter city name',
                    hintStyle:
                    const TextStyle(color: Colors.white60),
                    prefixIcon: const Icon(
                        Icons.location_city,
                        color: Colors.white70),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search,
                          color: Colors.white),
                      onPressed: () =>
                          fetchWeather(cityController.text),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: fetchWeather,
                ),

                const SizedBox(height: 35),

                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(
                        color: Colors.white),
                  )
                else if (error != null)
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.white, size: 45),
                        const SizedBox(height: 12),
                        Text(error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white)),
                        TextButton(
                          onPressed: () =>
                              fetchWeather(cityController.text),
                          child: const Text('Try Again',
                              style: TextStyle(color: Colors.white)),
                        )
                      ],
                    ),
                  )
                else if (weather != null) ...[
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.location_on,
                              color: Colors.white70, size: 22),
                          Text(
                            '$city, $country',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 30),
                          Icon(
                            getWeatherIcon(
                                weather!['weather_code']),
                            size: 95,
                            color: const Color(0xFFFFD166),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            '${weather!['temperature_2m']}°C',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 65,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          Text(
                            getWeatherDescription(
                                weather!['weather_code']),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 19,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Feels like ${weather!['apparent_temperature']}°C',
                            style: const TextStyle(
                                color: Colors.white60),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 45),

                    const Text(
                      'Weather Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        detailCard(
                          Icons.water_drop,
                          'Humidity',
                          '${weather!['relative_humidity_2m']}%',
                        ),
                        detailCard(
                          Icons.air,
                          'Wind Speed',
                          '${weather!['wind_speed_10m']} km/h',
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        detailCard(
                          Icons.grain,
                          'Precipitation',
                          '${weather!['precipitation']} mm',
                        ),
                        detailCard(
                          Icons.wb_sunny,
                          'Day / Night',
                          weather!['is_day'] == 1
                              ? 'Day'
                              : 'Night',
                        ),
                      ],
                    ),
                  ],

                const SizedBox(height: 30),
                const Center(
                  child: Text(
                    'Powered by Open-Meteo API',
                    style: TextStyle(
                        color: Colors.white54, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }
}



import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';
import '../models/city_model.dart';
import '../models/forecast_model.dart';

class WeatherService {
  // Apni existing OpenWeatherMap API key yahan rakho.
  static const String apiKey = 'd0f7c04010e17c3299fccefdadfe414d';

  Future<WeatherModel> getWeather(String city) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather'
          '?q=${Uri.encodeComponent(city)}&appid=$apiKey&units=metric',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Weather not found. Please check city name.');
    }
  }

  Future<List<CityModel>> searchCities(String query) async {
    if (query.trim().isEmpty) return [];

    final url = Uri.parse(
      'https://api.openweathermap.org/geo/1.0/direct'
          '?q=${Uri.encodeComponent(query)}&limit=10&appid=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((city) => CityModel.fromJson(city)).toList();
    } else {
      throw Exception('Unable to search cities.');
    }
  }

  Future<WeatherModel> getWeatherByCoordinates(
      double latitude,
      double longitude,
      ) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather'
          '?lat=$latitude&lon=$longitude&appid=$apiKey&units=metric',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Unable to get weather.');
    }
  }

  Future<List<ForecastModel>> getForecast(String city) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast'
          '?q=${Uri.encodeComponent(city)}&appid=$apiKey&units=metric',
    );

    return _fetchForecast(url);
  }

  Future<List<ForecastModel>> getForecastByCoordinates(
      double latitude,
      double longitude,
      ) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast'
          '?lat=$latitude&lon=$longitude&appid=$apiKey&units=metric',
    );

    return _fetchForecast(url);
  }

  Future<List<ForecastModel>> _fetchForecast(Uri url) async {
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Unable to load 5-day forecast.');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> entries = data['list'];

    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final item in entries) {
      final Map<String, dynamic> entry =
      Map<String, dynamic>.from(item);

      final date = DateTime.fromMillisecondsSinceEpoch(
        (entry['dt'] as num).toInt() * 1000,
      );

      final key = '${date.year}-${date.month}-${date.day}';

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(entry);
    }

    final List<ForecastModel> forecasts = [];

    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        final dateA = DateTime.parse(
          '${a.split('-')[0]}-${a.split('-')[1].padLeft(2, '0')}-${a.split('-')[2].padLeft(2, '0')}',
        );
        final dateB = DateTime.parse(
          '${b.split('-')[0]}-${b.split('-')[1].padLeft(2, '0')}-${b.split('-')[2].padLeft(2, '0')}',
        );
        return dateA.compareTo(dateB);
      });

    for (final key in sortedKeys.take(5)) {
      final dayEntries = grouped[key]!;

      // Noon ke qareeb forecast entry select karo.
      dayEntries.sort((a, b) {
        final dateA = DateTime.fromMillisecondsSinceEpoch(
          (a['dt'] as num).toInt() * 1000,
        );
        final dateB = DateTime.fromMillisecondsSinceEpoch(
          (b['dt'] as num).toInt() * 1000,
        );

        final differenceA = (dateA.hour - 12).abs();
        final differenceB = (dateB.hour - 12).abs();

        return differenceA.compareTo(differenceB);
      });

      final selected = dayEntries.first;
      final main = selected['main'];
      final weather = selected['weather'][0];

      final temperatures = dayEntries.map(
            (entry) => (entry['main']['temp'] as num).toDouble(),
      );

      final minTemp = temperatures.reduce(
            (a, b) => a < b ? a : b,
      );

      final maxTemp = temperatures.reduce(
            (a, b) => a > b ? a : b,
      );

      forecasts.add(
        ForecastModel(
          date: DateTime.fromMillisecondsSinceEpoch(
            (selected['dt'] as num).toInt() * 1000,
          ),
          temperature: (main['temp'] as num).toDouble(),
          minTemperature: minTemp,
          maxTemperature: maxTemp,
          description: weather['description'] ?? '',
          icon: weather['icon'] ?? '01d',
          humidity: main['humidity'] ?? 0,
          windSpeed: (selected['wind']['speed'] as num).toDouble(),
        ),
      );
    }

    return forecasts;
  }
}

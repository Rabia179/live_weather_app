
class ForecastModel {
  final DateTime date;
  final double temperature;
  final double minTemperature;
  final double maxTemperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;

  ForecastModel({
    required this.date,
    required this.temperature,
    required this.minTemperature,
    required this.maxTemperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
  });

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'];
    final weather = json['weather'][0];

    return ForecastModel(
      date: DateTime.fromMillisecondsSinceEpoch(
        json['dt'] * 1000,
      ),
      temperature: (main['temp'] as num).toDouble(),
      minTemperature: (main['temp_min'] as num).toDouble(),
      maxTemperature: (main['temp_max'] as num).toDouble(),
      description: weather['description'] ?? '',
      icon: weather['icon'] ?? '01d',
      humidity: main['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
    );
  }
}


class WeatherModel {
  final String city;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final String icon;
  final int dateTime;
  final int pressure;
  final int visibility;

  WeatherModel({
    required this.city,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
    required this.dateTime,
    this.pressure = 0,
    this.visibility = 0,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      city: json['name'] ?? '',
      country: json['sys']?['country'] ?? '',
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '01d',
      dateTime: json['dt'] ?? 0,
      pressure: json['main']['pressure'] ?? 0,
      visibility: json['visibility'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'city': city,
      'country': country,
      'temperature': temperature,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'description': description,
      'icon': icon,
      'dateTime': dateTime,
      'pressure': pressure,
      'visibility': visibility,
    };
  }

  factory WeatherModel.fromMap(Map<String, dynamic> map) {
    return WeatherModel(
      city: map['city'],
      country: map['country'],
      temperature: (map['temperature'] as num).toDouble(),
      feelsLike: (map['feelsLike'] as num).toDouble(),
      humidity: map['humidity'],
      windSpeed: (map['windSpeed'] as num).toDouble(),
      description: map['description'],
      icon: map['icon'],
      dateTime: map['dateTime'],
      pressure: map['pressure'] ?? 0,
      visibility: map['visibility'] ?? 0,
    );
  }
}

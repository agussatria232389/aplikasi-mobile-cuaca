class WeatherForecast {
  final DateTime dateTime;
  final double temperature;
  final double minTemperature;
  final double maxTemperature;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final int windDirection;
  final double precipitationProbability;
  final double? precipitationVolume;
  final int cloudCoverage;
  final double? uvIndex;

  WeatherForecast({
    required this.dateTime,
    required this.temperature,
    required this.minTemperature,
    required this.maxTemperature,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    this.windDirection = 0,
    required this.precipitationProbability,
    this.precipitationVolume,
    this.cloudCoverage = 0,
    this.uvIndex,
  });

  // Factory constructor for One Call API 3.0
  factory WeatherForecast.fromOneCallApi(Map<String, dynamic> json) {
    return WeatherForecast(
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: json['temp'].toDouble(),
      minTemperature: json['temp'].toDouble(), // Same for hourly forecast
      maxTemperature: json['temp'].toDouble(), // Same for hourly forecast
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      humidity: json['humidity'],
      windSpeed: json['wind_speed'].toDouble(),
      windDirection: json['wind_deg'] ?? 0,
      precipitationProbability: (json['pop']?.toDouble() ?? 0.0) * 100,
      precipitationVolume: json['rain']?['1h']?.toDouble(),
      cloudCoverage: json['clouds'] ?? 0,
      uvIndex: json['uvi']?.toDouble(),
    );
  }

  // Factory for legacy API (5 Day Forecast)
  factory WeatherForecast.fromLegacyApi(Map<String, dynamic> json) {
    return WeatherForecast(
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: json['main']['temp'].toDouble(),
      minTemperature: json['main']['temp_min'].toDouble(),
      maxTemperature: json['main']['temp_max'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      windDirection: json['wind']['deg'] ?? 0,
      precipitationProbability: (json['pop']?.toDouble() ?? 0.0) * 100,
      cloudCoverage: json['clouds']?['all'] ?? 0,
    );
  }

  // Legacy factory for backward compatibility
  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    return WeatherForecast.fromLegacyApi(json);
  }

  Map<String, dynamic> toJson() {
    return {
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'main': {
        'temp': temperature,
        'temp_min': minTemperature,
        'temp_max': maxTemperature,
        'humidity': humidity,
      },
      'weather': [
        {
          'description': description,
          'icon': icon,
        }
      ],
      'wind': {
        'speed': windSpeed,
      },
      'pop': precipitationProbability / 100,
    };
  }

  String get formattedTime {
    return '${dateTime.hour.toString().padLeft(2, '0')}:00';
  }

  String get formattedDate {
    return '${dateTime.day}/${dateTime.month}';
  }

  String get formattedTemperature => '${temperature.round()}°';

  String get formattedMinMaxTemp =>
      '${minTemperature.round()}° / ${maxTemperature.round()}°';
}
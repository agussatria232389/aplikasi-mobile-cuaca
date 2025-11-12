import 'package:flutter/material.dart';
import 'weather_forecast.dart';
import 'daily_forecast.dart';
import 'weather_alert.dart';

class Weather {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;
  final int windDirection;
  final int pressure;
  final int visibility;
  final int cloudCoverage;
  final double uvIndex;
  final double dewPoint;
  final DateTime sunrise;
  final DateTime sunset;
  final List<WeatherForecast> hourlyForecast;
  final List<DailyForecast> dailyForecast;
  final List<WeatherAlert> alerts;
  final double? aqi; // Air Quality Index (optional)

  Weather({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    this.windDirection = 0,
    required this.pressure,
    required this.visibility,
    this.cloudCoverage = 0,
    required this.uvIndex,
    required this.dewPoint,
    required this.sunrise,
    required this.sunset,
    required this.hourlyForecast,
    required this.dailyForecast,
    this.alerts = const [],
    this.aqi,
  });

  // Factory constructor for One Call API 3.0
  factory Weather.fromOneCallApi(Map<String, dynamic> json, String cityName) {
    final current = json['current'] as Map<String, dynamic>;

    return Weather(
      cityName: cityName,
      temperature: current['temp'].toDouble(),
      feelsLike: current['feels_like'].toDouble(),
      description: current['weather'][0]['description'],
      icon: current['weather'][0]['icon'],
      humidity: current['humidity'],
      windSpeed: current['wind_speed'].toDouble(),
      windDirection: current['wind_deg'] ?? 0,
      pressure: current['pressure'],
      visibility: current['visibility'] ?? 10000,
      cloudCoverage: current['clouds'] ?? 0,
      uvIndex: current['uvi']?.toDouble() ?? 0.0,
      dewPoint: current['dew_point']?.toDouble() ?? current['temp'].toDouble(),
      sunrise: DateTime.fromMillisecondsSinceEpoch(current['sunrise'] * 1000),
      sunset: DateTime.fromMillisecondsSinceEpoch(current['sunset'] * 1000),
      hourlyForecast: (json['hourly'] as List<dynamic>)
          .map((item) => WeatherForecast.fromOneCallApi(item))
          .toList(),
      dailyForecast: (json['daily'] as List<dynamic>)
          .map((item) => DailyForecast.fromOneCallApi(item))
          .toList(),
      alerts: (json['alerts'] as List<dynamic>?)
          ?.map((item) => WeatherAlert.fromOneCallApi(item))
          .toList() ?? [],
      aqi: json['current']?['air_quality']?['main']?['aqi']?.toDouble(),
    );
  }

  // Factory for legacy API (Current Weather + 5 Day Forecast)
  factory Weather.fromLegacyApi(
    Map<String, dynamic> json,
    String cityName, {
    List<WeatherForecast> hourlyForecasts = const [],
    List<DailyForecast> dailyForecasts = const [],
    List<WeatherAlert> alerts = const [],
    double? aqi,
  }) {
    // Calculate dew point if not available
    double dewPoint = 0.0;
    try {
      final temp = json['main']['temp'] as double;
      final humidity = json['main']['humidity'] as int;
      // Simplified dew point calculation
      dewPoint = temp - ((100 - humidity) / 5);
    } catch (e) {
      dewPoint = json['main']['temp']?.toDouble() ?? 0.0;
    }

    return Weather(
      cityName: cityName,
      temperature: json['main']['temp'].toDouble(),
      feelsLike: json['main']['feels_like'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      windDirection: json['wind']['deg'] ?? 0,
      pressure: json['main']['pressure'],
      visibility: json['visibility'] ?? 10000,
      cloudCoverage: json['clouds']?['all'] ?? 0,
      uvIndex: 0.0, // Not available in free API
      dewPoint: dewPoint,
      sunrise: DateTime.fromMillisecondsSinceEpoch(json['sys']['sunrise'] * 1000),
      sunset: DateTime.fromMillisecondsSinceEpoch(json['sys']['sunset'] * 1000),
      hourlyForecast: hourlyForecasts,
      dailyForecast: dailyForecasts,
      alerts: alerts,
      aqi: aqi,
    );
  }

  // Legacy factory for backward compatibility
  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather.fromLegacyApi(json, json['name'] ?? 'Unknown');
  }

  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'main': {
        'temp': temperature,
        'feels_like': feelsLike,
        'humidity': humidity,
        'pressure': pressure,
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
      'visibility': visibility,
      'uvi': uvIndex,
      'sys': {
        'sunrise': sunrise.millisecondsSinceEpoch ~/ 1000,
        'sunset': sunset.millisecondsSinceEpoch ~/ 1000,
      },
      'hourly_forecast': hourlyForecast.map((item) => item.toJson()).toList(),
      'daily_forecast': dailyForecast.map((item) => item.toJson()).toList(),
      'alerts': alerts.map((item) => item.toJson()).toList(),
    };
  }

  String get temperatureUnit => '°C';

  String get formattedTemperature => '${temperature.round()}$temperatureUnit';

  String get formattedFeelsLike => 'Feels like ${feelsLike.round()}$temperatureUnit';

  // Backward compatibility - get first 5 days from hourly forecast for old forecast list
  List<WeatherForecast> get forecast {
    // Convert daily forecast to WeatherForecast for backward compatibility
    return dailyForecast.take(5).map((daily) => WeatherForecast(
      dateTime: daily.dateTime,
      temperature: daily.maxTemperature,
      minTemperature: daily.minTemperature,
      maxTemperature: daily.maxTemperature,
      description: daily.description,
      icon: daily.icon,
      humidity: daily.humidity,
      windSpeed: daily.windSpeed,
      precipitationProbability: daily.precipitationProbability,
      cloudCoverage: daily.cloudCoverage,
    )).toList();
  }

  // Additional getters for new features
  String get formattedDewPoint => '${dewPoint.round()}°C';

  String get formattedWindDirection {
    const directions = [
      'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
      'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW'
    ];
    final index = ((windDirection + 11.25) / 22.5).floor() % 16;
    return directions[index];
  }

  String get formattedCloudCoverage => '$cloudCoverage%';

  String get aqiDescription {
    if (aqi == null) return 'Not available';
    if (aqi! <= 50) return 'Good';
    if (aqi! <= 100) return 'Moderate';
    if (aqi! <= 150) return 'Unhealthy for Sensitive';
    if (aqi! <= 200) return 'Unhealthy';
    if (aqi! <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  Color get aqiColor {
    if (aqi == null) return Colors.grey;
    if (aqi! <= 50) return Colors.green;
    if (aqi! <= 100) return Colors.yellow;
    if (aqi! <= 150) return Colors.orange;
    if (aqi! <= 200) return Colors.red;
    if (aqi! <= 300) return Colors.purple;
    return Colors.purple.shade900;
  }

  bool get hasActiveAlerts {
    return alerts.any((alert) => alert.isActive);
  }

  List<WeatherAlert> get activeAlerts {
    return alerts.where((alert) => alert.isActive).toList();
  }
}
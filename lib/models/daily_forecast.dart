class DailyForecast {
  final DateTime dateTime;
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
  final double uvIndex;
  final double dewPoint;
  final DateTime sunrise;
  final DateTime sunset;
  final double moonPhase;
  final int? pressure;
  final int? visibility;

  DailyForecast({
    required this.dateTime,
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
    required this.uvIndex,
    required this.dewPoint,
    required this.sunrise,
    required this.sunset,
    required this.moonPhase,
    this.pressure,
    this.visibility,
  });

  // Factory constructor for One Call API 3.0
  factory DailyForecast.fromOneCallApi(Map<String, dynamic> json) {
    return DailyForecast(
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      minTemperature: json['temp']['min'].toDouble(),
      maxTemperature: json['temp']['max'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      humidity: json['humidity'],
      windSpeed: json['wind_speed'].toDouble(),
      windDirection: json['wind_deg'] ?? 0,
      precipitationProbability: (json['pop']?.toDouble() ?? 0.0) * 100,
      precipitationVolume: json['rain']?.toDouble(),
      cloudCoverage: json['clouds'] ?? 0,
      uvIndex: json['uvi']?.toDouble() ?? 0.0,
      dewPoint: json['dew_point']?.toDouble() ?? 0.0,
      sunrise: DateTime.fromMillisecondsSinceEpoch(json['sunrise'] * 1000),
      sunset: DateTime.fromMillisecondsSinceEpoch(json['sunset'] * 1000),
      moonPhase: json['moon_phase']?.toDouble() ?? 0.0,
      pressure: json['pressure'],
      visibility: json['visibility'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dt': dateTime.millisecondsSinceEpoch ~/ 1000,
      'temp': {
        'min': minTemperature,
        'max': maxTemperature,
      },
      'weather': [
        {
          'description': description,
          'icon': icon,
        }
      ],
      'humidity': humidity,
      'wind_speed': windSpeed,
      'wind_deg': windDirection,
      'pop': precipitationProbability / 100,
      'rain': precipitationVolume != null ? {'1h': precipitationVolume} : null,
      'clouds': cloudCoverage,
      'uvi': uvIndex,
      'dew_point': dewPoint,
      'sunrise': sunrise.millisecondsSinceEpoch ~/ 1000,
      'sunset': sunset.millisecondsSinceEpoch ~/ 1000,
      'moon_phase': moonPhase,
      'pressure': pressure,
      'visibility': visibility,
    };
  }

  // Getters for display purposes
  String get formattedDate {
    return '${dateTime.day}/${dateTime.month}';
  }

  String get formattedDay {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));

    if (dateTime.day == now.day && dateTime.month == now.month) {
      return 'Today';
    } else if (dateTime.day == tomorrow.day && dateTime.month == tomorrow.month) {
      return 'Tomorrow';
    } else {
      return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][dateTime.weekday - 1];
    }
  }

  String get formattedMinMaxTemp =>
      '${minTemperature.round()}° / ${maxTemperature.round()}°';

  String get formattedPrecipitation {
    if (precipitationVolume != null && precipitationVolume! > 0) {
      return '${precipitationVolume!.toStringAsFixed(1)}mm';
    } else if (precipitationProbability > 20) {
      return '${precipitationProbability.round()}%';
    }
    return '';
  }

  String get moonPhaseDescription {
    if (moonPhase == 0 || moonPhase == 1) return 'New Moon';
    if (moonPhase < 0.25) return 'Waxing Crescent';
    if (moonPhase == 0.25) return 'First Quarter';
    if (moonPhase < 0.5) return 'Waxing Gibbous';
    if (moonPhase == 0.5) return 'Full Moon';
    if (moonPhase < 0.75) return 'Waning Gibbous';
    if (moonPhase == 0.75) return 'Last Quarter';
    return 'Waning Crescent';
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/weather_forecast.dart';
import '../models/daily_forecast.dart';
import '../models/weather_alert.dart';

class WeatherService {
  static const String _currentWeatherUrl = 'https://api.openweathermap.org/data/2.5/weather';
  static const String _forecastUrl = 'https://api.openweathermap.org/data/2.5/forecast';
  static const String _airPollutionUrl = 'https://api.openweathermap.org/data/2.5/air_pollution';
  static const String _apiKey = '021b8bc58269253fb19175df5982d03c'; // Ganti dengan API key Anda

  // Default location: Denpasar, Bali
  static const double _defaultLat = -8.6705;
  static const double _defaultLon = 115.2126;
  static const String _defaultCityName = 'Denpasar, Bali';

  // Get current weather data for default location
  Future<Weather> getWeatherData() async {
    return _getWeatherDataForCoordinates(_defaultLat, _defaultLon, _defaultCityName);
  }

  // Get weather data for specific coordinates (used for city search)
  Future<Weather> getWeatherDataForCoordinates(double lat, double lon, String cityName) async {
    return _getWeatherDataForCoordinates(lat, lon, cityName);
  }

  // Internal method to get weather data
  Future<Weather> _getWeatherDataForCoordinates(double lat, double lon, String cityName) async {
    try {
      // Get current weather
      final currentWeatherUrl = Uri.parse(
        '$_currentWeatherUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );

      final currentResponse = await http.get(currentWeatherUrl);

      if (currentResponse.statusCode != 200) {
        throw Exception('Failed to load current weather: ${currentResponse.statusCode}');
      }

      final Map<String, dynamic> currentData = json.decode(currentResponse.body);

      // Get 5-day forecast
      final forecastUrl = Uri.parse(
        '$_forecastUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );

      final forecastResponse = await http.get(forecastUrl);

      List<WeatherForecast> hourlyForecasts = [];
      List<DailyForecast> dailyForecasts = [];
      List<WeatherAlert> alerts = [];

      if (forecastResponse.statusCode == 200) {
        final Map<String, dynamic> forecastData = json.decode(forecastResponse.body);
        final List<dynamic> forecastList = forecastData['list'];

        // Convert to hourly forecasts
        hourlyForecasts = forecastList.map((item) => WeatherForecast.fromLegacyApi(item)).toList();

        // Create daily forecasts from hourly data
        dailyForecasts = _createDailyForecastsFromHourly(forecastList);
      }

      // Get air pollution data (free)
      double? aqi;
      try {
        final airPollutionUrl = Uri.parse(
          '$_airPollutionUrl?lat=$lat&lon=$lon&appid=$_apiKey',
        );
        final airResponse = await http.get(airPollutionUrl);
        if (airResponse.statusCode == 200) {
          final Map<String, dynamic> airData = json.decode(airResponse.body);
          if (airData['list'] is List && airData['list'].isNotEmpty) {
            final firstAirData = airData['list'][0];
            if (firstAirData is Map<String, dynamic> &&
                firstAirData['main'] is Map<String, dynamic>) {
              final mainData = firstAirData['main'] as Map<String, dynamic>;
              aqi = (mainData['aqi'] as num?)?.toDouble();
            }
          }
        }
      } catch (e) {
        // Air pollution is optional, don't fail if it doesn't work
        print('Error fetching air pollution data: $e');
      }

      return Weather.fromLegacyApi(
        currentData,
        cityName,
        hourlyForecasts: hourlyForecasts,
        dailyForecasts: dailyForecasts,
        alerts: alerts,
        aqi: aqi,
      );

    } catch (e) {
      throw Exception('Error fetching weather data: $e');
    }
  }

  // Create daily forecasts from hourly data
  List<DailyForecast> _createDailyForecastsFromHourly(List<dynamic> hourlyData) {
    final Map<String, List<Map<String, dynamic>>> dailyGroups = {};

    // Group hourly data by day
    for (final hourly in hourlyData) {
      if (hourly is Map<String, dynamic>) {
        final dt = hourly['dt'];
        if (dt is int) {
          final date = DateTime.fromMillisecondsSinceEpoch(dt * 1000);
          final dayKey = '${date.year}-${date.month}-${date.day}';

          if (!dailyGroups.containsKey(dayKey)) {
            dailyGroups[dayKey] = [];
          }
          dailyGroups[dayKey]!.add(hourly);
        }
      }
    }

    // Create daily forecasts
    final dailyForecasts = <DailyForecast>[];
    for (final entry in dailyGroups.entries.take(8)) {
      try {
        final dayData = entry.value;
        if (dayData.isEmpty) continue;

        final firstHour = dayData.first;
        final temps = <double>[];

        // Extract temperatures safely
        for (final h in dayData) {
          if (h['main'] is Map<String, dynamic> && h['main']['temp'] != null) {
            final temp = (h['main']['temp'] as num).toDouble();
            temps.add(temp);
          }
        }

        if (temps.isEmpty) continue;

        // Find min and max temperatures
        final minTemp = temps.reduce((a, b) => a < b ? a : b);
        final maxTemp = temps.reduce((a, b) => a > b ? a : b);

        // Extract weather data safely
        String description = 'Unknown';
        String icon = '01d';
        if (firstHour['weather'] is List && firstHour['weather'].isNotEmpty) {
          final weather = firstHour['weather'][0];
          if (weather is Map<String, dynamic>) {
            description = weather['description']?.toString() ?? 'Unknown';
            icon = weather['icon']?.toString() ?? '01d';
          }
        }

        // Extract main weather data safely
        int humidity = 0;
        double windSpeed = 0.0;
        int windDirection = 0;
        double precipitationProbability = 0.0;
        int cloudCoverage = 0;
        int pressure = 1013;
        int visibility = 10000;

        if (firstHour['main'] is Map<String, dynamic>) {
          final main = firstHour['main'] as Map<String, dynamic>;
          humidity = (main['humidity'] as num?)?.toInt() ?? 0;
          pressure = (main['pressure'] as num?)?.toInt() ?? 1013;
        }

        if (firstHour['wind'] is Map<String, dynamic>) {
          final wind = firstHour['wind'] as Map<String, dynamic>;
          windSpeed = (wind['speed'] as num?)?.toDouble() ?? 0.0;
          windDirection = (wind['deg'] as num?)?.toInt() ?? 0;
        }

        precipitationProbability = (firstHour['pop'] as num?)?.toDouble() ?? 0.0;
        cloudCoverage = (firstHour['clouds'] as num?)?.toInt() ?? 0;
        visibility = (firstHour['visibility'] as num?)?.toInt() ?? 10000;

        final dailyForecast = DailyForecast(
          dateTime: DateTime.fromMillisecondsSinceEpoch((firstHour['dt'] as int) * 1000),
          minTemperature: minTemp,
          maxTemperature: maxTemp,
          description: description,
          icon: icon,
          humidity: humidity,
          windSpeed: windSpeed,
          windDirection: windDirection,
          precipitationProbability: precipitationProbability * 100,
          cloudCoverage: cloudCoverage,
          uvIndex: 0.0, // Not available in free API
          dewPoint: minTemp, // Simplified dew point
          sunrise: DateTime.now(), // Not available in this API call
          sunset: DateTime.now(),  // Not available in this API call
          moonPhase: 0.0, // Not available in free API
          pressure: pressure,
          visibility: visibility,
        );

        dailyForecasts.add(dailyForecast);
      } catch (e) {
        // Skip any problematic entries
        continue;
      }
    }

    return dailyForecasts;
  }

  // Search by city name using direct city query
  Future<Weather> getWeatherByCity(String cityName) async {
    try {
      // Use direct city name query
      final currentWeatherUrl = Uri.parse(
        '$_currentWeatherUrl?q=$cityName&appid=$_apiKey&units=metric',
      );

      final currentResponse = await http.get(currentWeatherUrl);

      if (currentResponse.statusCode != 200) {
        throw Exception('Failed to load current weather: ${currentResponse.statusCode}');
      }

      final Map<String, dynamic> currentData = json.decode(currentResponse.body);

      // Get coordinates from the response for forecast
      final lat = currentData['coord']['lat'] as double;
      final lon = currentData['coord']['lon'] as double;

      // Get 5-day forecast using coordinates
      final forecastUrl = Uri.parse(
        '$_forecastUrl?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );

      List<WeatherForecast> hourlyForecasts = [];
      List<DailyForecast> dailyForecasts = [];

      final forecastResponse = await http.get(forecastUrl);
      if (forecastResponse.statusCode == 200) {
        final Map<String, dynamic> forecastData = json.decode(forecastResponse.body);
        final List<dynamic> forecastList = forecastData['list'];

        hourlyForecasts = forecastList.map((item) => WeatherForecast.fromLegacyApi(item)).toList();
        dailyForecasts = _createDailyForecastsFromHourly(forecastList);
      }

      // Get air pollution data (free)
      double? aqi;
      try {
        final airPollutionUrl = Uri.parse(
          '$_airPollutionUrl?lat=$lat&lon=$lon&appid=$_apiKey',
        );
        final airResponse = await http.get(airPollutionUrl);
        if (airResponse.statusCode == 200) {
          final Map<String, dynamic> airData = json.decode(airResponse.body);
          if (airData['list'] is List && airData['list'].isNotEmpty) {
            final firstAirData = airData['list'][0];
            if (firstAirData is Map<String, dynamic> &&
                firstAirData['main'] is Map<String, dynamic>) {
              final mainData = firstAirData['main'] as Map<String, dynamic>;
              aqi = (mainData['aqi'] as num?)?.toDouble();
            }
          }
        }
      } catch (e) {
        // Air pollution is optional, don't fail if it doesn't work
        print('Error fetching air pollution data: $e');
      }

      return Weather.fromLegacyApi(
        currentData,
        cityName,
        hourlyForecasts: hourlyForecasts,
        dailyForecasts: dailyForecasts,
        alerts: [], // No alerts in free API
        aqi: aqi,
      );

    } catch (e) {
      throw Exception('Error searching for city: $e');
    }
  }

  // Legacy methods for backward compatibility
  Future<Weather> getCurrentWeather(double lat, double lon) async {
    return await getWeatherDataForCoordinates(lat, lon, 'Unknown Location');
  }

  Future<Weather> getWeatherForecast(double lat, double lon) async {
    return await getWeatherDataForCoordinates(lat, lon, 'Unknown Location');
  }

  // Get weather icon URL
  String getWeatherIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@4x.png';
  }

  // Validate API key
  Future<bool> validateApiKey() async {
    final url = Uri.parse(
      '$_currentWeatherUrl?q=London&appid=$_apiKey&units=metric',
    );

    try {
      final response = await http.get(url);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
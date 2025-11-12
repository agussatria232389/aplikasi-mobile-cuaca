import 'package:flutter/foundation.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  Weather? _currentWeather;
  bool _isLoading = false;
  String? _error;

  Weather? get currentWeather => _currentWeather;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get weather for default location (Denpasar, Bali)
  Future<void> getWeather() async {
    await _performWeatherOperation(() async {
      _currentWeather = await _weatherService.getWeatherData();
    });
  }

  // Get weather by city name
  Future<void> getWeatherByCity(String cityName) async {
    await _performWeatherOperation(() async {
      _currentWeather = await _weatherService.getWeatherByCity(cityName);
    });
  }

  // Refresh current weather
  Future<void> refreshWeather() async {
    if (_currentWeather != null) {
      await getWeatherByCity(_currentWeather!.cityName);
    } else {
      await getWeather();
    }
  }

  // Private helper method to handle loading states
  Future<void> _performWeatherOperation(Future<void> Function() operation) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await operation();
    } catch (e) {
      _error = e.toString();
      _currentWeather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get weather icon URL
  String getWeatherIconUrl(String iconCode) {
    return _weatherService.getWeatherIconUrl(iconCode);
  }

  // Validate API key
  Future<bool> validateApiKey() async {
    return await _weatherService.validateApiKey();
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_card.dart';
import '../widgets/forecast_list.dart';
import '../widgets/weather_alerts_widget.dart';
import '../widgets/search_bar.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart' as custom;
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWeatherData();
    });
  }

  Future<void> _loadWeatherData() async {
    final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
    await weatherProvider.getWeather();
  }

  Future<void> _searchWeather(String cityName) async {
    if (cityName.isNotEmpty) {
      final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
      await weatherProvider.getWeatherByCity(cityName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade400,
              Colors.blue.shade600,
              Colors.indigo.shade700,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with settings button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Weather Denpasar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.settings,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Search bar
                WeatherSearchBar(
                  controller: _searchController,
                  onSearch: _searchWeather,
                ),

                const SizedBox(height: 20),

                // Weather content
                Expanded(
                  child: Consumer<WeatherProvider>(
                    builder: (context, weatherProvider, child) {
                      if (weatherProvider.isLoading) {
                        return const LoadingWidget();
                      }

                      if (weatherProvider.error != null) {
                        return custom.ErrorWidget(
                          message: weatherProvider.error!,
                          onRetry: _loadWeatherData,
                        );
                      }

                      if (weatherProvider.currentWeather == null) {
                        return const Center(
                          child: Text(
                            'No weather data available',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                        );
                      }

                      final weather = weatherProvider.currentWeather!;

                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Weather alerts banner
                            if (weather.hasActiveAlerts)
                              AlertBanner(alerts: weather.alerts),

                            // Current weather card
                            WeatherCard(weather: weather),

                            // Weather alerts section (if active alerts)
                            if (weather.hasActiveAlerts) ...[
                              const SizedBox(height: 30),
                              WeatherAlertsWidget(alerts: weather.alerts),
                            ],

                            const SizedBox(height: 30),

                            // Forecast section
                            Text(
                              '8-Day Forecast',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Forecast list
                            ForecastList(forecasts: weather.forecast),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          return FloatingActionButton(
            onPressed: weatherProvider.refreshWeather,
            child: weatherProvider.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
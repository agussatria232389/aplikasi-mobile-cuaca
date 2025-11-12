import 'package:flutter/material.dart';
import '../models/weather_forecast.dart';

class ForecastList extends StatelessWidget {
  final List<WeatherForecast> forecasts;

  const ForecastList({
    super.key,
    required this.forecasts,
  });

  @override
  Widget build(BuildContext context) {
    // Group forecasts by day and take the first one from each day
    final dailyForecasts = <WeatherForecast>[];
    final seenDays = <String>{};

    for (final forecast in forecasts) {
      final dayKey = '${forecast.dateTime.day}-${forecast.dateTime.month}';
      if (!seenDays.contains(dayKey)) {
        seenDays.add(dayKey);
        dailyForecasts.add(forecast);

        // Limit to 5 days
        if (dailyForecasts.length >= 5) break;
      }
    }

    return Container(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dailyForecasts.length,
        itemBuilder: (context, index) {
          final forecast = dailyForecasts[index];
          return Container(
            width: 100,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Day name
                Text(
                  _getDayName(forecast.dateTime),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),

                // Weather icon
                Image.network(
                  'https://openweathermap.org/img/wn/${forecast.icon}@2x.png',
                  width: 40,
                  height: 40,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.cloud,
                      size: 40,
                      color: Colors.white,
                    );
                  },
                ),
                const SizedBox(height: 8),

                // Temperature
                Text(
                  forecast.formattedMinMaxTemp,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                // Precipitation chance
                if (forecast.precipitationProbability > 20)
                  Text(
                    '${forecast.precipitationProbability.round()}%',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getDayName(DateTime dateTime) {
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
}
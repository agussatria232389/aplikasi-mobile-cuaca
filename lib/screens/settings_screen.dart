import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/weather_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

enum TemperatureUnit { celsius, fahrenheit }
enum ThemeMode { light, dark, system }

class _SettingsScreenState extends State<SettingsScreen> {
  TemperatureUnit _tempUnit = TemperatureUnit.celsius;
  ThemeMode _themeMode = ThemeMode.system;
  bool _enableNotifications = true;
  bool _enableLocation = true;
  int _refreshInterval = 30; // minutes
  String _apiKey = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _tempUnit = TemperatureUnit.values[prefs.getInt('temp_unit') ?? 0];
      _themeMode = ThemeMode.values[prefs.getInt('theme_mode') ?? 2];
      _enableNotifications = prefs.getBool('enable_notifications') ?? true;
      _enableLocation = prefs.getBool('enable_location') ?? true;
      _refreshInterval = prefs.getInt('refresh_interval') ?? 30;
      _apiKey = prefs.getString('api_key') ?? '';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('temp_unit', _tempUnit.index);
    await prefs.setInt('theme_mode', _themeMode.index);
    await prefs.setBool('enable_notifications', _enableNotifications);
    await prefs.setBool('enable_location', _enableLocation);
    await prefs.setInt('refresh_interval', _refreshInterval);
    await prefs.setString('api_key', _apiKey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // API Key Section
          _buildSection(
            'API Configuration',
            [
              ListTile(
                title: const Text('OpenWeatherMap API Key'),
                subtitle: Text(_apiKey.isEmpty ? 'Not set' : 'Configured'),
                trailing: Icon(
                  _apiKey.isEmpty ? Icons.warning : Icons.check_circle,
                  color: _apiKey.isEmpty ? Colors.orange : Colors.green,
                ),
                onTap: _showApiKeyDialog,
              ),
              if (_apiKey.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Get your free API key from openweathermap.org',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),

          // Units Section
          _buildSection(
            'Units',
            [
              RadioListTile<TemperatureUnit>(
                title: const Text('Celsius (°C)'),
                value: TemperatureUnit.celsius,
                groupValue: _tempUnit,
                onChanged: (value) {
                  setState(() {
                    _tempUnit = value!;
                  });
                  _saveSettings();
                },
              ),
              RadioListTile<TemperatureUnit>(
                title: const Text('Fahrenheit (°F)'),
                value: TemperatureUnit.fahrenheit,
                groupValue: _tempUnit,
                onChanged: (value) {
                  setState(() {
                    _tempUnit = value!;
                  });
                  _saveSettings();
                },
              ),
            ],
          ),

          // Appearance Section
          _buildSection(
            'Appearance',
            [
              RadioListTile<ThemeMode>(
                title: const Text('Light'),
                value: ThemeMode.light,
                groupValue: _themeMode,
                onChanged: (value) {
                  setState(() {
                    _themeMode = value!;
                  });
                  _saveSettings();
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Dark'),
                value: ThemeMode.dark,
                groupValue: _themeMode,
                onChanged: (value) {
                  setState(() {
                    _themeMode = value!;
                  });
                  _saveSettings();
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('System'),
                value: ThemeMode.system,
                groupValue: _themeMode,
                onChanged: (value) {
                  setState(() {
                    _themeMode = value!;
                  });
                  _saveSettings();
                },
              ),
            ],
          ),

          // Notifications Section
          _buildSection(
            'Notifications',
            [
              SwitchListTile(
                title: const Text('Weather Alerts'),
                subtitle: const Text('Get notified about extreme weather'),
                value: _enableNotifications,
                onChanged: (value) {
                  setState(() {
                    _enableNotifications = value;
                  });
                  _saveSettings();
                },
              ),
            ],
          ),

          // Location Section
          _buildSection(
            'Location',
            [
              SwitchListTile(
                title: const Text('Use Current Location'),
                subtitle: const Text('Auto-detect your location'),
                value: _enableLocation,
                onChanged: (value) {
                  setState(() {
                    _enableLocation = value;
                  });
                  _saveSettings();
                },
              ),
            ],
          ),

          // Widget Section (Placeholder)
          _buildSection(
            'Home Screen Widgets',
            [
              ListTile(
                title: const Text('Widget Support'),
                subtitle: const Text('Home screen widgets coming soon'),
                leading: const Icon(Icons.widgets),
                enabled: false,
              ),
              ListTile(
                title: const Text('Refresh Interval'),
                subtitle: Text('Data refreshes every $_refreshInterval minutes'),
                trailing: DropdownButton<int>(
                  value: _refreshInterval,
                  items: [15, 30, 60, 120].map((interval) {
                    return DropdownMenuItem(
                      value: interval,
                      child: Text('$interval min'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _refreshInterval = value!;
                    });
                    _saveSettings();
                  },
                ),
              ),
            ],
          ),

          // About Section
          _buildSection(
            'About',
            [
              ListTile(
                title: const Text('App Version'),
                subtitle: const Text('1.0.0'),
                leading: const Icon(Icons.info),
              ),
              ListTile(
                title: const Text('Data Source'),
                subtitle: const Text('OpenWeatherMap'),
                leading: const Icon(Icons.cloud),
                onTap: () {
                  _launchUrl('https://openweathermap.org');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        Card(
          elevation: 2,
          child: Column(children: children),
        ),
      ],
    );
  }

  void _showApiKeyDialog() {
    final controller = TextEditingController(text: _apiKey);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API Key Configuration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your OpenWeatherMap API key:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Your API key here...',
                border: OutlineInputBorder(),
              ),
              obscureText: false,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            const Text(
              'Get your free API key from:\nopenweathermap.org/api',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                _apiKey = controller.text.trim();
              });
              await _saveSettings();
              Navigator.pop(context);

              // Validate API key
              if (_apiKey.isNotEmpty) {
                final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
                final isValid = await weatherProvider.validateApiKey();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isValid ? 'API key is valid!' : 'Invalid API key'),
                      backgroundColor: isValid ? Colors.green : Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _launchUrl(String url) {
    // In a real app, use url_launcher package
    print('Launch URL: $url');
  }
}
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController(
    text: 'London',
  );
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _data;
  // Simplified UI: only current weather

  static const String _apiKey =
      'eb93d312b45c412f70326a79b0a272e5'; // TODO: replace with your key

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _fetchWeather() async {
    final String city = _cityController.text.trim();
    if (city.isEmpty) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final Uri url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q='
        '$city&appid=$_apiKey&units=metric',
      );
      final http.Response res = await http.get(url);
      if (res.statusCode == 200) {
        final Map<String, dynamic> json =
            jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _data = json;
        });
      } else {
        setState(() {
          _error = 'Error: ${res.statusCode} ${res.reasonPhrase}';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch weather';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Removed GPS and forecast to simplify UI

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Weather'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    hintText: 'Search city...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.95),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      onPressed: _fetchWeather,
                      icon: const Icon(Icons.search_rounded),
                    ),
                  ),
                  onSubmitted: (_) => _fetchWeather(),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child:
                      _isLoading
                          ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                          : _error != null
                          ? Center(
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          )
                          : _data == null
                          ? const Center(
                            child: Opacity(
                              opacity: 0.9,
                              child: Text(
                                'Search for a city to see weather',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                          : Center(
                              child: _WeatherCard(data: _data!),
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String city = data['name']?.toString() ?? '—';
    final double temp = (data['main']?['temp'] as num?)?.toDouble() ?? 0;
    final String condition =
        (data['weather'] is List && data['weather'].isNotEmpty)
            ? data['weather'][0]['main']?.toString() ?? '—'
            : '—';
    final String description =
        (data['weather'] is List && data['weather'].isNotEmpty)
            ? data['weather'][0]['description']?.toString() ?? ''
            : '';

    IconData icon = Icons.wb_sunny_rounded;
    if (condition.toLowerCase().contains('cloud')) {
      icon = Icons.cloud_rounded;
    } else if (condition.toLowerCase().contains('rain'))
      icon = Icons.umbrella_rounded;
    else if (condition.toLowerCase().contains('snow'))
      icon = Icons.ac_unit_rounded;
    else if (condition.toLowerCase().contains('storm') ||
        condition.toLowerCase().contains('thunder'))
      icon = Icons.flash_on_rounded;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withOpacity(0.15),
            Colors.white,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 56, color: scheme.primary),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    city,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${temp.toStringAsFixed(1)}°C',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: scheme.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              description.isNotEmpty ? description : condition,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _DetailsRow(data: data),
          ],
        ),
      ),
    );
  }
}

class _DetailsRow extends StatelessWidget {
  const _DetailsRow({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double feels = (data['main']?['feels_like'] as num?)?.toDouble() ?? 0;
    final int humidity = (data['main']?['humidity'] as num?)?.toInt() ?? 0;
    final double wind = (data['wind']?['speed'] as num?)?.toDouble() ?? 0;
    final int pressure = (data['main']?['pressure'] as num?)?.toInt() ?? 0;

    Widget chip(IconData icon, String label, String value) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        chip(Icons.thermostat, 'Feels like', '${feels.toStringAsFixed(1)}°C'),
        chip(Icons.water_drop, 'Humidity', '$humidity%'),
        chip(Icons.air, 'Wind', '${wind.toStringAsFixed(1)} m/s'),
        chip(Icons.speed, 'Pressure', '$pressure hPa'),
      ],
    );
  }
}

// Removed forecast strip for simplified UI

class _WeatherDetails extends StatelessWidget {
  const _WeatherDetails({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double feels = (data['main']?['feels_like'] as num?)?.toDouble() ?? 0;
    final int humidity = (data['main']?['humidity'] as num?)?.toInt() ?? 0;
    final double wind = (data['wind']?['speed'] as num?)?.toDouble() ?? 0;
    final int pressure = (data['main']?['pressure'] as num?)?.toInt() ?? 0;

    final List<_DetailItem> items = <_DetailItem>[
      _DetailItem(
        label: 'Feels like',
        value: '${feels.toStringAsFixed(1)}°C',
        icon: Icons.thermostat,
      ),
      _DetailItem(
        label: 'Humidity',
        value: '$humidity%',
        icon: Icons.water_drop,
      ),
      _DetailItem(
        label: 'Wind',
        value: '${wind.toStringAsFixed(1)} m/s',
        icon: Icons.air,
      ),
      _DetailItem(label: 'Pressure', value: '$pressure hPa', icon: Icons.speed),
    ];

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.6,
      ),
      itemCount: items.length,
      itemBuilder: (BuildContext context, int index) {
        final _DetailItem item = items[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Icon(item.icon, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item.value,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailItem {
  const _DetailItem({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
}

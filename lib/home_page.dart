import 'package:flutter/material.dart';

import 'gemini_service.dart';
import 'weather_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController cityController = TextEditingController();

  String? cityName;
  double? temperature;
  String? condition;
  String? humidity;
  String? windSpeed;
  String advice = '';

  bool isLoading = false;
  bool isAdviceLoading = false;

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  Future<void> fetchWeather() async {
    final query = cityController.text.trim();
    if (query.isEmpty) {
      _showMessage('Enter a city name first.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      isLoading = true;
      isAdviceLoading = false;
      advice = '';
    });

    try {
      final data = await WeatherService.getWeather(query);
      final current = data['current'] as Map<String, dynamic>;
      final location = data['location'] as Map<String, dynamic>;
      final city = location['name'] as String? ?? query;
      final temp = (current['temp_c'] as num?)?.toDouble() ?? 0;
      final weatherCondition =
          (current['condition'] as Map<String, dynamic>)['text'] as String? ??
              'Unknown';
      final hum = current['humidity'].toString();
      final wind = current['wind_kph'].toString();

      if (!mounted) {
        return;
      }

      setState(() {
        cityName = city;
        temperature = temp;
        condition = weatherCondition;
        humidity = '$hum %';
        windSpeed = '$wind kph';
        isLoading = false;
        isAdviceLoading = true;
      });

      final aiAdvice = await GeminiService.getWeatherAdvice(
        weatherCondition,
        temp,
        city,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        advice = aiAdvice;
        isAdviceLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        isAdviceLoading = false;
      });

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  IconData _resolveWeatherIcon(String? text) {
    final value = (text ?? '').toLowerCase();
    if (value.contains('sun') || value.contains('clear')) {
      return Icons.light_mode_rounded;
    }
    if (value.contains('rain') || value.contains('drizzle')) {
      return Icons.umbrella_rounded;
    }
    if (value.contains('storm') || value.contains('thunder')) {
      return Icons.bolt_rounded;
    }
    if (value.contains('snow') || value.contains('ice')) {
      return Icons.ac_unit_rounded;
    }
    if (value.contains('mist') || value.contains('fog')) {
      return Icons.blur_on_rounded;
    }

    return Icons.cloud_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasWeather = cityName != null && condition != null && temperature != null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF7EFE7),
              Color(0xFFF1D9BF),
              Color(0xFFEBC29E),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFB55A32),
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x331F0D05),
                      blurRadius: 30,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionTag(text: 'FIELD REPORT'),
                    const SizedBox(height: 16),
                    Text(
                      'Canyon\nWeather',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: const Color(0xFFFFF4EA),
                        fontWeight: FontWeight.w900,
                        height: 0.95,
                        letterSpacing: -1.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'A warmer split-layout weather app with rugged blocks, bold labels, and short AI notes.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFFF8DCCB),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF6EE),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFE1B08F)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionTag(text: 'SEARCH'),
                          const SizedBox(height: 14),
                          TextField(
                            controller: cityController,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => fetchWeather(),
                            decoration: InputDecoration(
                              hintText: 'Enter a city name',
                              prefixIcon: const Icon(Icons.explore_outlined),
                              filled: true,
                              fillColor: const Color(0xFFF5E7DA),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: isLoading ? null : fetchWeather,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF7A2F17),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              icon: const Icon(Icons.terrain_rounded),
                              label: const Text('Survey conditions'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7A2F17),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTag(
                            text: 'LAYOUT',
                            background: Color(0x26FFFFFF),
                            foreground: Color(0xFFFCEBDD),
                          ),
                          SizedBox(height: 14),
                          Text(
                            'Split blocks',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'This variant uses stacked panels and a more rugged information rhythm than the earlier apps.',
                            style: TextStyle(
                              color: Color(0xFFF0C7AF),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (isLoading)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6EE),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFE1B08F)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTag(text: 'STATUS'),
                      SizedBox(height: 14),
                      LinearProgressIndicator(
                        minHeight: 8,
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                      ),
                      SizedBox(height: 12),
                      Text('Collecting a fresh field reading...'),
                    ],
                  ),
                ),
              if (!isLoading && !hasWeather)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6EE),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFE1B08F)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTag(text: 'NOTES'),
                      SizedBox(height: 14),
                      Text(
                        'This interface leans into earth tones, split cards, and bold block labels so it reads more like a travel field report than a dashboard.',
                        style: TextStyle(
                          color: Color(0xFF6A432D),
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              if (hasWeather) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3D261C),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _SectionTag(
                              text: 'TODAY',
                              background: Color(0x26FFFFFF),
                              foreground: Color(0xFFFCEBDD),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              cityName!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x26FFFFFF),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    condition!,
                                    style: const TextStyle(
                                      color: Color(0xFFF8DCCB),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  _resolveWeatherIcon(condition),
                                  size: 34,
                                  color: const Color(0xFFFFCC8B),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            Text(
                              '${temperature!.round()}°C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 66,
                                height: 1,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          _StatCard(
                            label: 'Humidity',
                            value: humidity!,
                            icon: Icons.water_drop_rounded,
                            background: const Color(0xFFFFD9B9),
                            accent: const Color(0xFF8C3B20),
                          ),
                          const SizedBox(height: 14),
                          _StatCard(
                            label: 'Wind',
                            value: windSpeed!,
                            icon: Icons.air_rounded,
                            background: const Color(0xFFF0BE93),
                            accent: const Color(0xFF5E2A19),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6EE),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFE1B08F)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const _SectionTag(text: 'AI NOTE'),
                          const Spacer(),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Color(0xFFB55A32),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (isAdviceLoading)
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              minHeight: 8,
                              borderRadius: BorderRadius.all(Radius.circular(999)),
                            ),
                            SizedBox(height: 12),
                            Text('Gemini is drafting a short field note...'),
                          ],
                        )
                      else
                        Text(
                          advice,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF65412D),
                            height: 1.6,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTag extends StatelessWidget {
  const _SectionTag({
    required this.text,
    this.background = const Color(0xFFEDD3BE),
    this.foreground = const Color(0xFF7A2F17),
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.background,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color background;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent),
          const SizedBox(height: 14),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF3B241A),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

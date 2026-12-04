
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/weather_model.dart';
import '../services/database_service.dart';
import '../services/weather_service.dart';

class SavedWeatherScreen extends StatefulWidget {
  const SavedWeatherScreen({super.key});

  @override
  State<SavedWeatherScreen> createState() => _SavedWeatherScreenState();
}

class _SavedWeatherScreenState extends State<SavedWeatherScreen> {
  final DatabaseService _database = DatabaseService.instance;
  final WeatherService _weatherService = WeatherService();

  List<WeatherModel> savedWeather = [];
  bool isLoading = true;

  static const Color navy = Color(0xFF080D25);
  static const Color purple = Color(0xFF7055D9);
  static const Color muted = Color(0xFFADB5D5);

  @override
  void initState() {
    super.initState();
    _loadSavedWeather();
  }

  Future<void> _loadSavedWeather() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final result = await _database.getSavedWeather();

      if (!mounted) return;

      setState(() {
        savedWeather = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
    }
  }

  Future<void> _deleteWeather(WeatherModel weather) async {
    try {
      await _database.deleteWeather(
        weather.city,
        weather.country,
      );

      if (!mounted) return;

      setState(() {
        savedWeather.removeWhere(
              (item) =>
          item.city == weather.city &&
              item.country == weather.country,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${weather.city} removed successfully'),
          backgroundColor: purple,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete city.'),
        ),
      );
    }
  }

  Future<void> _refreshWeather(WeatherModel oldWeather) async {
    try {
      final updated = await _weatherService.getWeather(oldWeather.city);

      await _database.saveWeather(updated);

      if (!mounted) return;

      setState(() {
        final index = savedWeather.indexWhere(
              (item) =>
          item.city == oldWeather.city &&
              item.country == oldWeather.country,
        );

        if (index != -1) {
          savedWeather[index] = updated;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${updated.city} weather updated!'),
          backgroundColor: purple,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update weather.'),
        ),
      );
    }
  }

  String _formatDate(int timestamp) {
    if (timestamp == 0) return 'Date unavailable';

    final date = DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
    );

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.075),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.11),
        ),
      ),
      child: child,
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Material(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.pop(context),
            child: const SizedBox(
              height: 44,
              width: 44,
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saved Weather',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Your favorite places and their weather',
                style: GoogleFonts.poppins(
                  color: muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _loadSavedWeather,
            child: const SizedBox(
              height: 44,
              width: 44,
              child: Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF394B9A),
            Color(0xFF6549B7),
            Color(0xFF302D70),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.bookmark_rounded,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${savedWeather.length} Cities Saved',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Your personal weather collection',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.cloud_done_rounded,
            color: Colors.white70,
            size: 29,
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherItem(WeatherModel weather) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF171F40),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 65,
                width: 65,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF343F78),
                      Color(0xFF252E58),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Image.network(
                  'https://openweathermap.org/img/wn/${weather.icon}@2x.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.cloud_rounded,
                      color: Color(0xFFB5A5FF),
                      size: 34,
                    );
                  },
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      weather.country,
                      style: GoogleFonts.poppins(
                        color: muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatDate(weather.dateTime),
                      style: GoogleFonts.poppins(
                        color: muted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '${weather.temperature.round()}°',
                style: GoogleFonts.poppins(
                  color: const Color(0xFFB6A6FF),
                  fontSize: 31,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.09),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.wb_cloudy_rounded,
                color: Color(0xFFB6A6FF),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  weather.description,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ),
              _actionButton(
                icon: Icons.refresh_rounded,
                color: const Color(0xFF8FAEFF),
                tooltip: 'Refresh weather',
                onTap: () => _refreshWeather(weather),
              ),
              const SizedBox(width: 8),
              _actionButton(
                icon: Icons.delete_outline_rounded,
                color: const Color(0xFFFF8FAD),
                tooltip: 'Delete city',
                onTap: () => _deleteWeather(weather),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: 38,
            width: 38,
            child: Icon(icon, color: color, size: 19),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: _glassCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 35,
            horizontal: 15,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 105,
                width: 105,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF394B9A),
                      Color(0xFF6549B7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  color: Colors.white,
                  size: 57,
                ),
              ),
              const SizedBox(height: 23),
              Text(
                'No Saved Cities Yet',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Explore a city on the home screen\nand save its weather to see it here.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: muted,
                  fontSize: 11,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.search_rounded, size: 18),
                label: const Text('Explore Cities'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF080D25),
              Color(0xFF111735),
              Color(0xFF171334),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 17, 20, 18),
                child: _buildHeader(),
              ),
              Expanded(
                child: isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF9B8BEE),
                  ),
                )
                    : savedWeather.isEmpty
                    ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildEmptyState(),
                )
                    : RefreshIndicator(
                  color: purple,
                  backgroundColor: const Color(0xFF202849),
                  onRefresh: _loadSavedWeather,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      20, 5, 20, 30,
                    ),
                    children: [
                      _buildSummary(),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Your Locations',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'SAVED PLACES',
                            style: GoogleFonts.poppins(
                              color: muted,
                              fontSize: 8,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      ...savedWeather.map(
                            (weather) => _buildWeatherItem(weather),
                      ),
                      const SizedBox(height: 15),
                      Center(
                        child: Text(
                          'YOUR WEATHER COLLECTION',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF777FAD),
                            fontSize: 8,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

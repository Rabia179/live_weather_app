
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import '../models/city_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../services/database_service.dart';
import 'saved_weather_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final DatabaseService _databaseService = DatabaseService.instance;
  final TextEditingController _searchController = TextEditingController();

  WeatherModel? weather;
  List<CityModel> cities = [];
  List<ForecastModel> forecasts = [];

  bool isLoading = false;
  bool isSearching = false;
  bool forecastLoading = false;

  String? errorMessage;

  static const Color navy = Color(0xFF080D25);
  static const Color purple = Color(0xFF7055D9);
  static const Color blue = Color(0xFF536FEA);
  static const Color muted = Color(0xFFADB5D5);

  @override
  void initState() {
    super.initState();
    _loadWeather('Faisalabad');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWeather(String city) async {
    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      forecastLoading = true;
      errorMessage = null;
      cities = [];
      forecasts = [];
      isSearching = false;
    });

    try {
      final result = await _weatherService.getWeather(city);

      if (!mounted) return;

      setState(() {
        weather = result;
        isLoading = false;
      });

      try {
        final forecastResult =
        await _weatherService.getForecast(city);

        if (!mounted) return;

        setState(() {
          forecasts = forecastResult;
          forecastLoading = false;
        });
      } catch (e) {
        if (!mounted) return;

        setState(() {
          forecastLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        forecastLoading = false;
        errorMessage = 'City not found. Please try another city.';
      });
    }
  }

  Future<void> _searchCities(String query) async {
    if (query.trim().isEmpty) {
      setState(() => cities = []);
      return;
    }

    setState(() {
      isSearching = true;
      errorMessage = null;
    });

    try {
      final results = await _weatherService.searchCities(query);

      if (!mounted) return;

      setState(() {
        cities = results;
        isSearching = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cities = [];
        isSearching = false;
        errorMessage = 'Unable to search cities.';
      });
    }
  }

  Future<void> _selectCity(CityModel city) async {
    _searchController.text = city.name;

    FocusScope.of(context).unfocus();

    setState(() {
      cities = [];
      isLoading = true;
      forecastLoading = true;
      forecasts = [];
      errorMessage = null;
    });

    try {
      final result =
      await _weatherService.getWeatherByCoordinates(
        city.latitude,
        city.longitude,
      );

      if (!mounted) return;

      setState(() {
        weather = result;
        isLoading = false;
      });

      try {
        final forecastResult =
        await _weatherService.getForecastByCoordinates(
          city.latitude,
          city.longitude,
        );

        if (!mounted) return;

        setState(() {
          forecasts = forecastResult;
          forecastLoading = false;
        });
      } catch (e) {
        if (!mounted) return;

        setState(() {
          forecastLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        forecastLoading = false;
        errorMessage = 'Unable to load weather.';
      });
    }
  }

  Future<void> _saveWeather() async {
    if (weather == null) return;

    try {
      await _databaseService.saveWeather(weather!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${weather!.city} saved successfully!',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: purple,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save weather.'),
        ),
      );
    }
  }

  void _openSavedWeather() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SavedWeatherScreen(),
      ),
    );
  }

  Widget _glassBox({
    required Widget child,
    double radius = 22,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.075),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: child,
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [blue, purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: purple.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.cloud_rounded,
            color: Colors.white,
            size: 29,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weatherly',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              'WEATHER AT A GLANCE',
              style: GoogleFonts.poppins(
                color: muted,
                fontSize: 9,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const Spacer(),
        _headerButton(
          icon: Icons.bookmark_outline_rounded,
          onTap: _openSavedWeather,
        ),
        const SizedBox(width: 9),
        _headerButton(
          icon: Icons.refresh_rounded,
          onTap: () => _loadWeather(weather?.city ?? 'Faisalabad'),
        ),
      ],
    );
  }

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          width: 44,
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171E3D),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(
            Icons.search_rounded,
            color: Color(0xFF9B8BEE),
            size: 23,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: _searchCities,
              decoration: InputDecoration(
                hintText: 'Search city around the world...',
                hintStyle: GoogleFonts.poppins(
                  color: muted,
                  fontSize: 11,
                ),
                border: InputBorder.none,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 17),
              ),
            ),
          ),
          IconButton(
            onPressed: () => _searchCities(_searchController.text),
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCityResults() {
    if (isSearching) {
      return const Padding(
        padding: EdgeInsets.all(18),
        child: Center(
          child: CircularProgressIndicator(color: purple),
        ),
      );
    }

    if (cities.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF202849),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: cities.map((city) {
          return ListTile(
            leading: const Icon(
              Icons.location_on_rounded,
              color: Color(0xFFA99AFF),
            ),
            title: Text(
              city.name,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            subtitle: Text(
              city.country,
              style: GoogleFonts.poppins(
                color: muted,
                fontSize: 11,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: muted,
              size: 14,
            ),
            onTap: () => _selectCity(city),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWeatherHero() {
    if (weather == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF394B9A),
            Color(0xFF6549B7),
            Color(0xFF302D70),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.27),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -40,
            child: Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.055),
              ),
            ),
          ),
          Positioned(
            left: -45,
            bottom: -75,
            child: Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.045),
              ),
            ),
          ),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFFE0D9FF),
                    size: 17,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '${weather!.city}, ${weather!.country}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                DateFormat('EEEE, d MMMM').format(DateTime.now()),
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 145,
                child: Image.network(
                  'https://openweathermap.org/img/wn/${weather!.icon}@4x.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.cloud_rounded,
                      size: 105,
                      color: Colors.white,
                    );
                  },
                ),
              ),
              Text(
                '${weather!.temperature.round()}°',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 76,
                  height: 1.05,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                weather!.description.toUpperCase(),
                style: GoogleFonts.poppins(
                  color: const Color(0xFFE5E0FF),
                  fontSize: 12,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.17),
              ),
              const SizedBox(height: 17),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _heroInfo(
                    Icons.thermostat_rounded,
                    'Feels like',
                    '${weather!.feelsLike.round()}°C',
                  ),
                  Container(
                    height: 36,
                    width: 1,
                    color: Colors.white24,
                  ),
                  _heroInfo(
                    Icons.water_drop_rounded,
                    'Humidity',
                    '${weather!.humidity}%',
                  ),
                  Container(
                    height: 36,
                    width: 1,
                    color: Colors.white24,
                  ),
                  _heroInfo(
                    Icons.air_rounded,
                    'Wind',
                    '${weather!.windSpeed} m/s',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroInfo(IconData icon, String title, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFD7D0FF), size: 20),
        const SizedBox(height: 7),
        Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          subtitle,
          style: GoogleFonts.poppins(
            color: muted,
            fontSize: 8,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _detailTile(
      IconData icon,
      String title,
      String value,
      String subtitle,
      Color iconColor,
      ) {
    return _glassBox(
      radius: 21,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 39,
            width: 39,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 21),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: muted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: muted,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails() {
    if (weather == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('Weather Details', 'LIVE CONDITIONS'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _detailTile(
                Icons.water_drop_rounded,
                'Humidity',
                '${weather!.humidity}%',
                'Air moisture',
                const Color(0xFF69C8FF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _detailTile(
                Icons.air_rounded,
                'Wind Speed',
                '${weather!.windSpeed} m/s',
                'Wind movement',
                const Color(0xFFB19AFF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _detailTile(
                Icons.thermostat_rounded,
                'Feels Like',
                '${weather!.feelsLike.round()}°C',
                'Perceived temperature',
                const Color(0xFFFFB77B),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _detailTile(
                Icons.device_thermostat_rounded,
                'Temperature',
                '${weather!.temperature.round()}°C',
                'Current temperature',
                const Color(0xFFFF8FAE),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _detailTile(
                Icons.speed_rounded,
                'Pressure',
                '${weather!.pressure} hPa',
                'Atmospheric pressure',
                const Color(0xFFFFD166),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _detailTile(
                Icons.visibility_rounded,
                'Visibility',
                '${(weather!.visibility / 1000).toStringAsFixed(1)} km',
                'Viewing distance',
                const Color(0xFF7FE0C3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildForecast() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading('5-Day Forecast', 'UPCOMING WEATHER'),
        const SizedBox(height: 14),
        if (forecastLoading)
          _glassBox(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(15),
                child: CircularProgressIndicator(color: purple),
              ),
            ),
          )
        else if (forecasts.isEmpty)
          _glassBox(
            child: Row(
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Forecast is currently unavailable. Please refresh.',
                    style: GoogleFonts.poppins(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 178,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: forecasts.length,
              separatorBuilder: (_, __) =>
              const SizedBox(width: 11),
              itemBuilder: (context, index) {
                final item = forecasts[index];

                return Container(
                  width: 112,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF202849),
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.09),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        index == 0
                            ? 'Today'
                            : DateFormat('EEE').format(item.date),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Image.network(
                        'https://openweathermap.org/img/wn/${item.icon}@2x.png',
                        height: 48,
                        width: 48,
                        errorBuilder: (_, __, ___) {
                          return const Icon(
                            Icons.cloud_rounded,
                            color: Colors.white,
                            size: 38,
                          );
                        },
                      ),
                      Text(
                        '${item.temperature.round()}°C',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${item.minTemperature.round()}° / ${item.maxTemperature.round()}°',
                        style: GoogleFonts.poppins(
                          color: muted,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFFB7A7FF),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildWeatherTip() {
    if (weather == null) return const SizedBox.shrink();

    final description = weather!.description.toLowerCase();
    String tip;
    IconData tipIcon;

    if (description.contains('rain') ||
        description.contains('drizzle') ||
        description.contains('thunderstorm')) {
      tip = 'Rain is expected. Keep an umbrella with you when going outside.';
      tipIcon = Icons.umbrella_rounded;
    } else if (description.contains('snow')) {
      tip = 'Cold and snowy conditions. Wear warm clothes when going outside.';
      tipIcon = Icons.ac_unit_rounded;
    } else if (weather!.temperature >= 35) {
      tip = 'It is very hot. Stay hydrated and avoid prolonged sun exposure.';
      tipIcon = Icons.wb_sunny_rounded;
    } else if (weather!.temperature <= 10) {
      tip = 'It is quite cold. Wear warm clothes and stay comfortable.';
      tipIcon = Icons.ac_unit_rounded;
    } else if (weather!.windSpeed >= 10) {
      tip = 'Wind speeds are high. Take care when travelling outdoors.';
      tipIcon = Icons.air_rounded;
    } else {
      tip = 'Enjoy the day! Check the forecast before planning outdoor activities.';
      tipIcon = Icons.wb_sunny_rounded;
    }

    return _glassBox(
      radius: 22,
      padding: const EdgeInsets.all(17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: const Color(0xFF9B8BEE).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              tipIcon,
              color: const Color(0xFFC5B8FF),
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weather Tip',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tip,
                  style: GoogleFonts.poppins(
                    color: muted,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: weather == null || isLoading ? null : _saveWeather,
        icon: const Icon(Icons.bookmark_add_rounded, size: 20),
        label: Text(
          'Save This City',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF7055D9),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.white12,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return _glassBox(
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 48,
            color: Color(0xFFFF9BAF),
          ),
          const SizedBox(height: 12),
          Text(
            errorMessage ?? 'Something went wrong.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _loadWeather('Faisalabad'),
            child: const Text(
              'TRY AGAIN',
              style: TextStyle(color: Color(0xFFB7A7FF)),
            ),
          ),
        ],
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
          child: RefreshIndicator(
            color: purple,
            backgroundColor: const Color(0xFF202849),
            onRefresh: () => _loadWeather(
              weather?.city ?? 'Faisalabad',
            ),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 28),

                  Text(
                    'Explore Weather',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Find real-time weather around the world.',
                    style: GoogleFonts.poppins(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _buildSearchBar(),
                  _buildCityResults(),

                  const SizedBox(height: 27),

                  _sectionHeading(
                    'Today\'s Weather',
                    'CURRENT WEATHER',
                  ),
                  const SizedBox(height: 15),

                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 65),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF9B8BEE),
                        ),
                      ),
                    )
                  else if (errorMessage != null)
                    _buildError()
                  else if (weather != null)
                      _buildWeatherHero()
                    else
                      const SizedBox.shrink(),

                  if (weather != null &&
                      !isLoading &&
                      errorMessage == null) ...[
                    const SizedBox(height: 25),
                    _buildDetails(),
                    const SizedBox(height: 27),
                    _buildForecast(),
                    const SizedBox(height: 22),
                    _buildWeatherTip(),
                    const SizedBox(height: 22),
                    _buildSaveButton(),
                  ],

                  const SizedBox(height: 28),

                  Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cloud_done_rounded,
                          color: Color(0xFF8C83C8),
                          size: 20,
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Weather updates powered by OpenWeather',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: muted,
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'MADE WITH WEATHERLY',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF777FAD),
                            fontSize: 8,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

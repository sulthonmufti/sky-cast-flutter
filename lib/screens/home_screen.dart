import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/weather_provider.dart';
import 'search_screen.dart';
import 'package:lottie/lottie.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(context, listen: false).fetchWeatherData();
    });
  }

  //background sesuai cuaca
  List<Color> _getBackgroundColors(String iconCode, String description) {
    bool isNight = iconCode.endsWith('n');
    String desc = description.toLowerCase();

    if (isNight) {
      return const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)];
    } else if (desc.contains('hujan') ||
        desc.contains('rain') ||
        desc.contains('mendung') ||
        desc.contains('clouds')) {
      return const [Color(0xFF4CA1AF), Color(0xFF2C3E50)];
    } else {
      return const [Color(0xFF56CCF2), Color(0xFF2F80ED)];
    }
  }

  //ubah kode ikon jadi animasi Lottie
  String _getWeatherAnimation(String iconCode) {
    if (iconCode.contains('01')) {
      // Cerah
      return iconCode.endsWith('d')
          ? 'assets/lottie/clear_lm_phoneportrait.json'
          : 'assets/lottie/clearnight_phoneportrait.json';
    } else if (iconCode.contains('02') ||
        iconCode.contains('03') ||
        iconCode.contains('04')) {
      // Berawan
      return 'assets/lottie/cloudy_lm_phoneportrait.json';
    } else if (iconCode.contains('09') ||
        iconCode.contains('10') ||
        iconCode.contains('13')) {
      // Hujan atau Salju
      return 'assets/lottie/showers_phone.json';
    } else if (iconCode.contains('11')) {
      // Badai Petir
      return 'assets/lottie/thunderstorm_lm_phoneportrait.json';
    } else {
      // Default (Berawan)
      return 'assets/lottie/cloudy_lm_phoneportrait.json';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<WeatherProvider>(
        builder: (context, provider, child) {
          //state loading
          if (provider.isLoading) {
            return Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Mencari lokasi & cuaca...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          }

          //state error
          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_off, color: Colors.red, size: 60),
                    const SizedBox(height: 16),
                    Text(
                      'Oops!\n${provider.errorMessage}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 24),

                    ElevatedButton.icon(
                      onPressed: () => provider.fetchWeatherData(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi (GPS)'),
                    ),
                    const SizedBox(height: 12),

                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SearchScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Cari Kota Manual'),
                    ),
                  ],
                ),
              ),
            );
          }

          final weather = provider.weather;
          final forecastList = provider.forecastList;

          if (weather == null || forecastList == null) {
            return const SizedBox.shrink();
          }

          //variable panggil warna
          final gradientColors = _getBackgroundColors(
            weather.iconCode,
            weather.description,
          );

          //state success + nambahin AnimatedContainer
          return AnimatedContainer(
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                    Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 16.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Tombol GPS
                        IconButton(
                          icon: const Icon(
                            Icons.my_location,
                            color: Colors.white,
                          ),
                          onPressed: () => provider.fetchWeatherData(),
                        ),

                        // Baris kanan: toggle satuan + search
                        Row(
                          children: [
                            // --- Tombol Toggle °C / °F ---
                            GestureDetector(
                              onTap: () => provider.toggleTemperatureUnit(),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Label °C
                                    AnimatedDefaultTextStyle(
                                      duration: const Duration(milliseconds: 250),
                                      style: TextStyle(
                                        color: provider.isCelsius
                                            ? Colors.white
                                            : Colors.white38,
                                        fontSize: 13,
                                        fontWeight: provider.isCelsius
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                      child: const Text('°C'),
                                    ),
                                    const SizedBox(width: 4),
                                    // Divider
                                    Container(
                                      width: 1,
                                      height: 12,
                                      color: Colors.white54,
                                    ),
                                    const SizedBox(width: 4),
                                    // Label °F
                                    AnimatedDefaultTextStyle(
                                      duration: const Duration(milliseconds: 250),
                                      style: TextStyle(
                                        color: !provider.isCelsius
                                            ? Colors.white
                                            : Colors.white38,
                                        fontSize: 13,
                                        fontWeight: !provider.isCelsius
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                      child: const Text('°F'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Tombol Search
                            IconButton(
                              icon: const Icon(
                                Icons.search,
                                color: Colors.white,
                                size: 28,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SearchScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  Text(
                    weather.cityName,
                    style: const TextStyle(
                      fontSize: 32,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Animasi Lottie
                  Lottie.asset(
                    _getWeatherAnimation(weather.iconCode),
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                    // kalo animasi gagal dimuat (misal koneksi lambat), gunakan ikon statis sebagai cadangan
                    errorBuilder: (context, error, stackTrace) {
                      return Image.network(
                        'https://openweathermap.org/img/wn/${weather.iconCode}@4x.png',
                        width: 150,
                        height: 150,
                      );
                    },
                  ),

                  // Suhu utama (dikonversi sesuai satuan)
                  Text(
                    '${provider.displayTemperature?.round() ?? weather.temperature.round()}${provider.unitLabel}',
                    style: const TextStyle(
                      fontSize: 80,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),

                  Text(
                    toBeginningOfSentenceCase(weather.description) ??
                        weather.description,
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    runSpacing: 10,
                    children: [
                      Text(
                        '💧 Kelembapan: ${weather.humidity}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '💨 Angin: ${weather.windSpeed} m/s',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  Container(
                    height: 160,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: forecastList.length,
                      itemBuilder: (context, index) {
                        final forecast = forecastList[index];
                        final dateText = DateFormat(
                          'E, d MMM',
                          'id_ID',
                        ).format(forecast.date);

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              Text(
                                dateText,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Image.network(
                                'https://openweathermap.org/img/wn/${forecast.iconCode}@2x.png',
                                width: 50,
                                height: 50,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                      Icons.cloud,
                                      color: Colors.white,
                                    ),
                              ),

                              // Suhu forecast (dikonversi)
                              Text(
                                '${provider.convertTemp(forecast.minTemp).round()}° / ${provider.convertTemp(forecast.maxTemp).round()}°',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

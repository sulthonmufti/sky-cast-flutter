import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();

  // Variabel buat nyimpen data dan status (State)
  WeatherModel? _weather;
  List<ForecastModel>? _forecastList;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _fetchHardcodedData();
  }

  Future<void> _fetchHardcodedData() async {
    try {
      //dummy coordinate (buat sementara)
      const double lat = -6.2088;
      const double lon = 106.8456;

      final weather = await _weatherService.fetchWeatherByLocation(lat, lon);
      final forecast = await _weatherService.fetchForecastByLocation(lat, lon);

      setState(() {
        _weather = weather;
        _forecastList = forecast;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //State: Loading
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Mengambil data cuaca...'),
            ],
          ),
        ),
      );
    }

    //State: Error
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(
                  'Terjadi kesalahan:\n$_errorMessage',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _fetchHardcodedData(); // Coba lagi
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    //State: Success
    // (Tanda seru '!' maksudnya kita yakin data ini nggak kosong waktu diakses)
    final weather = _weather!;
    final forecastList = _forecastList!;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              Text(
                weather.cityName,
                style: const TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              Image.network(
                'https://openweathermap.org/img/wn/${weather.iconCode}@4x.png',
                width: 150,
                height: 150,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.cloud, size: 100, color: Colors.white),
              ),

              Text(
                '${weather.temperature.round()}°',
                style: const TextStyle(
                  fontSize: 80,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
              ),

              //apitalisasi huruf depan buat deskripsi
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

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '💧 Kelembapan: ${weather.humidity}%',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    '💨 Angin: ${weather.windSpeed} m/s',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),

              const Spacer(),

              Container(
                height: 160,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: forecastList.length,
                  itemBuilder: (context, index) {
                    final forecast = forecastList[index];
                    // Format tanggal menjadi tulisan seperti "Sel, 12 Ags"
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
                                const Icon(Icons.cloud, color: Colors.white),
                          ),

                          Text(
                            '${forecast.minTemp.round()}° / ${forecast.maxTemp.round()}°',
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
      ),
    );
  }
}

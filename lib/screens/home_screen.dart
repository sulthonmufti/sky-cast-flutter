import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ambil data dummy
    final weather = WeatherModel.dummy();
    final forecastList = ForecastModel.dummyList();

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)], // Gradasi Biru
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

              const Icon(
                Icons.wb_sunny_rounded,
                size: 100,
                color: Colors.yellowAccent,
              ),

              Text(
                '${weather.temperature.round()}°',
                style: const TextStyle(
                  fontSize: 80,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),

              Text(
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

              // Prakiraan 3 Hari (Horizontal List)
              Container(
                height: 140,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal, // List nyamping
                  itemCount: forecastList.length,
                  itemBuilder: (context, index) {
                    final forecast = forecastList[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(
                            'Hari +${index + 1}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Icon(
                            Icons.cloud,
                            color: Colors.white,
                          ), // Ikon dummy
                          const SizedBox(height: 12),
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

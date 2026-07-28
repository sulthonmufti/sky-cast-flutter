import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  // Variabel State
  WeatherModel? _weather;
  List<ForecastModel>? _forecastList;
  bool _isLoading = false;
  String? _errorMessage;

  // Getter
  WeatherModel? get weather => _weather;
  List<ForecastModel>? get forecastList => _forecastList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  //ambil data berdasarkan lokasi
  Future<void> fetchWeatherData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      Position position = await _locationService.getCurrentPosition();

      final weatherData = await _weatherService.fetchWeatherByLocation(
        position.latitude,
        position.longitude,
      );
      final forecastData = await _weatherService.fetchForecastByLocation(
        position.latitude,
        position.longitude,
      );

      final accurateCityName = await _locationService
          .getCityNameFromCoordinates(position.latitude, position.longitude);

      _weather = WeatherModel(
        cityName: accurateCityName,
        temperature: weatherData.temperature,
        feelsLike: weatherData.feelsLike,
        description: weatherData.description,
        iconCode: weatherData.iconCode,
        humidity: weatherData.humidity,
        windSpeed: weatherData.windSpeed,
        dateTime: weatherData.dateTime,
      );

      _forecastList = forecastData;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //cari cuaca dari inputan user
  Future<void> searchWeatherByCity(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final weatherData = await _weatherService.fetchWeatherByCity(cityName);
      final forecastData = await _weatherService.fetchForecastByCity(cityName);

      // update state pakai data kota baru
      _weather = weatherData;
      _forecastList = forecastData;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

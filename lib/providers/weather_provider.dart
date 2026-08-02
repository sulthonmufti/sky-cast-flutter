import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  WeatherModel? _weather;
  List<ForecastModel>? _forecastList;
  bool _isLoading = false;
  String? _errorMessage;

  // --- Satuan Suhu ---
  bool _isCelsius = true;
  bool get isCelsius => _isCelsius;

  //Riwayat Pencarian
  List<String> _searchHistory = [];
  List<String> get searchHistory => _searchHistory;

  WeatherModel? get weather => _weather;
  List<ForecastModel>? get forecastList => _forecastList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --- Getter suhu yang sudah dikonversi ---
  double? get displayTemperature {
    if (_weather == null) return null;
    return _isCelsius
        ? _weather!.temperature
        : (_weather!.temperature * 9 / 5) + 32;
  }

  // Konversi untuk forecast min/max
  double convertTemp(double celsius) {
    return _isCelsius ? celsius : (celsius * 9 / 5) + 32;
  }

  String get unitLabel => _isCelsius ? '°C' : '°F';

  //panggil data riwayat & preferensi satuan
  WeatherProvider() {
    _loadSearchHistory();
    _loadUnitPreference();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    _searchHistory = prefs.getStringList('search_history') ?? [];
    notifyListeners();
  }

  // --- Load preferensi satuan suhu dari storage ---
  Future<void> _loadUnitPreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isCelsius = prefs.getBool('is_celsius') ?? true;
    notifyListeners();
  }

  // --- Toggle satuan suhu C ↔ F ---
  Future<void> toggleTemperatureUnit() async {
    _isCelsius = !_isCelsius;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_celsius', _isCelsius);
    notifyListeners();
  }

  //tambah kota ke riwayat
  Future<void> _addCityToHistory(String cityName) async {
    final prefs = await SharedPreferences.getInstance();

    _searchHistory.removeWhere(
      (city) => city.toLowerCase() == cityName.toLowerCase(),
    );

    _searchHistory.insert(0, cityName);

    if (_searchHistory.length > 5) {
      _searchHistory = _searchHistory.sublist(0, 5);
    }

    await prefs.setStringList('search_history', _searchHistory);
    notifyListeners();
  }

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

  Future<void> searchWeatherByCity(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final weatherData = await _weatherService.fetchWeatherByCity(cityName);
      final forecastData = await _weatherService.fetchForecastByCity(cityName);

      _weather = weatherData;
      _forecastList = forecastData;

      _addCityToHistory(weatherData.cityName);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class WeatherService {
  final String _baseUrl =
      dotenv.env['WEATHER_BASE_URL'] ??
      'https://api.openweathermap.org/data/2.5';
  final String _apiKey = dotenv.env['WEATHER_API_KEY'] ?? '';

  // ambil cuac base on coordinate
  Future<WeatherModel> fetchWeatherByLocation(double lat, double lon) async {
    final url = Uri.parse(
      '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      //kalo 200OK parsing JSON ke WeatherModel
      return WeatherModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal mengambil data cuaca saat ini');
    }
  }

  //prakiraan cuaca (Forecast)
  Future<List<ForecastModel>> fetchForecastByLocation(
    double lat,
    double lon,
  ) async {
    final url = Uri.parse(
      '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> listData = data['list'];

      final List<ForecastModel> forecastList = [];

      //Grouping per-day
      for (var item in listData) {
        if (item['dt_txt'].contains('12:00:00')) {
          forecastList.add(ForecastModel.fromJson(item));
        }
      }
      return forecastList;
    } else {
      throw Exception('Gagal mengambil data prakiraan cuaca');
    }
  }

  //ambil cuaca kota tertentu
  Future<WeatherModel> fetchWeatherByCity(String cityName) async {
    final url = Uri.parse(
      '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(response.body));
    } else {
      throw Exception(
        'Kota "$cityName" tidak ditemukan. Coba periksa ejaan Anda.',
      );
    }
  }

  //ambil prakiraan kota tertentu
  Future<List<ForecastModel>> fetchForecastByCity(String cityName) async {
    final url = Uri.parse(
      '$_baseUrl/forecast?q=$cityName&appid=$_apiKey&units=metric',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> listData = data['list'];

      final List<ForecastModel> forecastList = [];
      for (var item in listData) {
        if (item['dt_txt'].contains('12:00:00')) {
          forecastList.add(ForecastModel.fromJson(item));
        }
      }
      return forecastList;
    } else {
      throw Exception('Gagal mengambil prakiraan untuk kota tersebut.');
    }
  }
}

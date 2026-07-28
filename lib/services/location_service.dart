import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LocationService {
  final String _apiKey = dotenv.env['WEATHER_API_KEY'] ?? '';

  //permission GPS (Geolocator)
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    //cEK GPS aktif
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'Layanan lokasi tidak aktif. Silakan nyalakan GPS/Lokasi Anda.',
      );
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception(
          'Izin lokasi ditolak. Kami tidak bisa mendeteksi cuaca Anda.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak permanen. Silakan izinkan melalui pengaturan browser Anda.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  //Reverse Geocoding OpenWeatherMap
  Future<String> getCityNameFromCoordinates(double lat, double lon) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/geo/1.0/reverse?lat=$lat&lon=$lon&limit=1&appid=$_apiKey',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      if (data.isNotEmpty) {
        return data[0]['name'];
      } else {
        return 'Lokasi Tidak Diketahui';
      }
    } else {
      throw Exception('Gagal mendapatkan nama kota dari koordinat ini.');
    }
  }
}

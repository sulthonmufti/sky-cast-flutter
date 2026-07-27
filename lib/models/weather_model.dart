class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final String description;
  final String iconCode;
  final int humidity;
  final double windSpeed;
  final DateTime dateTime;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
    required this.dateTime,
  });

  // Data dummy bisa UI bisa dibuat
  factory WeatherModel.dummy() {
    return WeatherModel(
      cityName: 'Magelang',
      temperature: 28.5,
      feelsLike: 31.0,
      description: 'Cerah Berawan',
      iconCode: '02d',
      humidity: 70,
      windSpeed: 4.5,
      dateTime: DateTime.now(),
    );
  }

  // Parsing JSON OpenWeatherMap ke objek WeatherModel
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'],
      temperature: json['main']['temp'].toDouble(),
      feelsLike: json['main']['feels_like'].toDouble(),
      description: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      dateTime: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
    );
  }
}

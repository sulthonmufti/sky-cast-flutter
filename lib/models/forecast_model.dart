class ForecastModel {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String iconCode;
  final String description;

  ForecastModel({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.iconCode,
    required this.description,
  });

  // Kumpulan data dummy prakiraan 3 hari ke depan untuk Fase 1
  static List<ForecastModel> dummyList() {
    return [
      ForecastModel(
        date: DateTime.now().add(const Duration(days: 1)),
        minTemp: 24.0,
        maxTemp: 30.0,
        iconCode: '01d',
        description: 'Cerah',
      ),
      ForecastModel(
        date: DateTime.now().add(const Duration(days: 2)),
        minTemp: 23.0,
        maxTemp: 29.0,
        iconCode: '10d',
        description: 'Hujan Ringan',
      ),
      ForecastModel(
        date: DateTime.now().add(const Duration(days: 3)),
        minTemp: 22.0,
        maxTemp: 28.0,
        iconCode: '11d',
        description: 'Badai Petir',
      ),
    ];
  }
}

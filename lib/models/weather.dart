class Weather {
  final String cityName;
  final double temperature;
  final String conditionText;
  final String iconUrl;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.conditionText,
    required this.iconUrl,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['location']['name'],
      temperature: json['current']['temp_c'].toDouble(),
      conditionText: json['current']['condition']['text'],
      iconUrl: 'https:${json['current']['condition']['icon']}',
    );
  }
}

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

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final String conditionText;
  final String iconUrl;
  final double chanceOfRain;
  final double windSpeed;
  final int humidity;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.conditionText,
    required this.iconUrl,
    required this.chanceOfRain,
    required this.windSpeed,
    required this.humidity,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      time: DateTime.parse(json['time']),
      temperature: json['temp_c'].toDouble(),
      conditionText: json['condition']['text'],
      iconUrl: 'https:${json['condition']['icon']}',
      chanceOfRain: json['chance_of_rain'].toDouble(),
      windSpeed: json['wind_kph'].toDouble(),
      humidity: json['humidity'],
    );
  }
}

class ForecastDay {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final double avgTemp;
  final String conditionText;
  final String iconUrl;
  final double chanceOfRain;
  final List<HourlyForecast> hourlyForecasts;

  ForecastDay({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.avgTemp,
    required this.conditionText,
    required this.iconUrl,
    required this.chanceOfRain,
    required this.hourlyForecasts,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    final day = json['day'];
    final hourList = json['hour'] as List;

    return ForecastDay(
      date: DateTime.parse(json['date']),
      maxTemp: day['maxtemp_c'].toDouble(),
      minTemp: day['mintemp_c'].toDouble(),
      avgTemp: day['avgtemp_c'].toDouble(),
      conditionText: day['condition']['text'],
      iconUrl: 'https:${day['condition']['icon']}',
      chanceOfRain: day['daily_chance_of_rain'].toDouble(),
      hourlyForecasts: hourList
          .map((hour) => HourlyForecast.fromJson(hour))
          .toList(),
    );
  }
}

class WeatherForecast {
  final String cityName;
  final Weather currentWeather;
  final List<ForecastDay> forecastDays;

  WeatherForecast({
    required this.cityName,
    required this.currentWeather,
    required this.forecastDays,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    final forecastList = json['forecast']['forecastday'] as List;

    return WeatherForecast(
      cityName: json['location']['name'],
      currentWeather: Weather.fromJson(json),
      forecastDays: forecastList
          .map((day) => ForecastDay.fromJson(day))
          .toList(),
    );
  }
}

import 'study_models.dart';

class CitySearchResponse {
  const CitySearchResponse(this.cities);
  final List<StudyCity> cities;

  factory CitySearchResponse.fromJson(Map<String, dynamic> json) {
    final results = json['results'] as List? ?? const [];
    return CitySearchResponse(
      results
          .map(
            (item) =>
                StudyCity.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }
}

class ForecastResponse {
  const ForecastResponse(this.utcOffsetSeconds, this.hours);
  final int utcOffsetSeconds;
  final List<StudyHour> hours;

  factory ForecastResponse.fromJson(Map<String, dynamic> json) {
    final hourly = Map<String, dynamic>.from(json['hourly'] as Map);
    final times = hourly['time'] as List;
    final temperatures = hourly['temperature_2m'] as List;
    final rain = hourly['precipitation_probability'] as List;
    final wind = hourly['wind_speed_10m'] as List;
    final codes = hourly['weather_code'] as List;
    if ([
      temperatures,
      rain,
      wind,
      codes,
    ].any((list) => list.length != times.length)) {
      throw const FormatException('Hourly arrays have different lengths');
    }
    final hours = <StudyHour>[];
    for (var i = 0; i < times.length; i++) {
      final temp = temperatures[i] as num?;
      final precipitation = rain[i] as num?;
      final speed = wind[i] as num?;
      final code = codes[i] as num?;
      if (temp == null ||
          precipitation == null ||
          speed == null ||
          code == null) {
        continue;
      }
      // UTC holds the city's wall-clock time, matching StudyHour.
      hours.add(
        StudyHour(
          DateTime.parse('${times[i]}Z'),
          temp.toDouble(),
          precipitation.toInt(),
          speed.toDouble(),
          code.toInt(),
        ),
      );
    }
    return ForecastResponse((json['utc_offset_seconds'] as num).toInt(), hours);
  }

  CityForecast forCity(StudyCity city, DateTime now) {
    final wallNow = now.toUtc().add(Duration(seconds: utcOffsetSeconds));
    final cutoff = DateTime.utc(
      wallNow.year,
      wallNow.month,
      wallNow.day,
      wallNow.hour,
    );
    return CityForecast(
      city,
      hours.where((hour) => !hour.time.isBefore(cutoff)).take(24).toList(),
    );
  }
}

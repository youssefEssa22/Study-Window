class StudyCity {
  const StudyCity(this.name, this.region, this.latitude, this.longitude);
  final String name;
  final String region;
  final double latitude;
  final double longitude;
  static const alexandria = StudyCity('Alexandria', 'Egypt', 31.2001, 29.9187);
  String get key =>
      '${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}';
  factory StudyCity.fromJson(Map<String, dynamic> json) => StudyCity(
    json['name'] as String,
    (json['country'] ?? json['region'] ?? '') as String,
    (json['latitude'] as num).toDouble(),
    (json['longitude'] as num).toDouble(),
  );
  Map<String, dynamic> toJson() => {
    'name': name,
    'region': region,
    'latitude': latitude,
    'longitude': longitude,
  };
}

class StudyHour {
  const StudyHour(this.time, this.temperature, this.rain, this.wind, this.code);
  // UTC is used as a container for the city's wall-clock time.
  final DateTime time;
  final double temperature;
  final int rain;
  final double wind;
  final int code;
  int get comfort {
    final thermal = (100 - (temperature - 23).abs() * 3).round();
    return (thermal - rain ~/ 3 - (wind / 2).round()).clamp(0, 100);
  }

  String get label => '${time.hour.toString().padLeft(2, '0')}:00';
  factory StudyHour.fromJson(Map<String, dynamic> json) => StudyHour(
    DateTime.parse(json['time'] as String),
    (json['temperature'] as num).toDouble(),
    json['rain'] as int,
    (json['wind'] as num).toDouble(),
    json['code'] as int,
  );
  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'temperature': temperature,
    'rain': rain,
    'wind': wind,
    'code': code,
  };
}

class CityForecast {
  const CityForecast(this.city, this.hours);
  final StudyCity city;
  final List<StudyHour> hours;
  StudyHour? get bestHour {
    final candidates = hours
        .where((h) => h.time.hour >= 8 && h.time.hour <= 19)
        .toList();
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => b.comfort.compareTo(a.comfort));
    return candidates.first;
  }
}

class StudyPlan {
  const StudyPlan(this.id, this.title, this.city, this.hour);
  final String id;
  final String title;
  final StudyCity city;
  final StudyHour hour;
  factory StudyPlan.fromJson(Map<String, dynamic> json) => StudyPlan(
    json['id'] as String,
    json['title'] as String,
    StudyCity.fromJson(Map<String, dynamic>.from(json['city'] as Map)),
    StudyHour.fromJson(Map<String, dynamic>.from(json['hour'] as Map)),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'city': city.toJson(),
    'hour': hour.toJson(),
  };
}

String dateLabel(DateTime date) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
}

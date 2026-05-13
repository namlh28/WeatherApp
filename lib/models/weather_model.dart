import 'package:flutter/material.dart';

class WeatherModel {
  final String city;
  final String country;
  final double temp;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;
  final int visibility;
  final String condition;
  final String description;
  final String icon;
  final DateTime timestamp;

  WeatherModel({
    required this.city,
    required this.country,
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.condition,
    required this.description,
    required this.icon,
    required this.timestamp,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      city: json['name'] ?? '',
      country: json['sys']['country'] ?? '',
      temp: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      visibility: json['visibility'] as int? ?? 10000,
      condition: json['weather'][0]['main'] ?? '',
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '',
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'city': city,
      'country': country,
      'temp': temp,
      'feelsLike': feelsLike,
      'tempMin': tempMin,
      'tempMax': tempMax,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'visibility': visibility,
      'condition': condition,
      'description': description,
      'icon': icon,
      'timestamp': timestamp.toIso8601String(),
      'date': '${timestamp.year}-${timestamp.month.toString().padLeft(2,'0')}-${timestamp.day.toString().padLeft(2,'0')}',
    };
  }

  // Màu gradient theo điều kiện thời tiết
  List<Color> get gradientColors {
    switch (condition.toLowerCase()) {
      case 'clear':
        return [const Color(0xFF378ADD), const Color(0xFF1D9E75)];
      case 'clouds':
        return [const Color(0xFF6B8CAE), const Color(0xFF4A6B8A)];
      case 'rain':
      case 'drizzle':
        return [const Color(0xFF4A6B8A), const Color(0xFF2C3E5A)];
      case 'thunderstorm':
        return [const Color(0xFF2C2F5A), const Color(0xFF4A3060)];
      case 'snow':
        return [const Color(0xFFB0C4DE), const Color(0xFF87CEEB)];
      case 'mist':
      case 'haze':
      case 'fog':
        return [const Color(0xFF8E9EAB), const Color(0xFF6B7B8A)];
      default:
        return [const Color(0xFF378ADD), const Color(0xFF1D9E75)];
    }
  }

  String get weatherEmoji {
    switch (condition.toLowerCase()) {
      case 'clear': return '☀️';
      case 'clouds': return '☁️';
      case 'rain': return '🌧️';
      case 'drizzle': return '🌦️';
      case 'thunderstorm': return '⛈️';
      case 'snow': return '❄️';
      case 'mist':
      case 'haze':
      case 'fog': return '🌫️';
      default: return '🌤️';
    }
  }
}
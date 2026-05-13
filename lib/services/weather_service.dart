import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';

class WeatherService {
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  String get _apiKey => dotenv.env['WEATHER_API_KEY'] ?? '';

  // Lấy vị trí GPS hiện tại
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Vui lòng bật GPS.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Quyền truy cập vị trí bị từ chối.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Quyền truy cập vị trí bị từ chối vĩnh viễn.');
    }
    return await Geolocator.getCurrentPosition();
  }

  // Thời tiết theo GPS
  Future<WeatherModel> getWeatherByLocation() async {
    final position = await getCurrentPosition();
    return _fetchWeather(
      'lat=${position.latitude}&lon=${position.longitude}',
    );
  }

  // Thời tiết theo tên thành phố
  Future<WeatherModel> getWeatherByCity(String city) async {
    return _fetchWeather('q=${Uri.encodeComponent(city)}');
  }

  Future<WeatherModel> _fetchWeather(String query) async {
    final url = Uri.parse(
      '$_baseUrl/weather?$query&appid=$_apiKey&units=metric&lang=vi',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return WeatherModel.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('Không tìm thấy thành phố.');
    } else {
      throw Exception('Lỗi kết nối API thời tiết.');
    }
  }

  // Dự báo 5 ngày
  Future<List<Map<String, dynamic>>> getForecast(String city) async {
    final url = Uri.parse(
      '$_baseUrl/forecast?q=${Uri.encodeComponent(city)}&appid=$_apiKey&units=metric&lang=vi&cnt=5',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['list']);
    }
    return [];
  }
}
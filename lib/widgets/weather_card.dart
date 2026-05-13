import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../config/app_config.dart';

// Card lớn - hiển thị đầy đủ thông tin thời tiết
class WeatherCard extends StatelessWidget {
  final WeatherModel weather;
  final VoidCallback? onTap;

  const WeatherCard({super.key, required this.weather, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: weather.gradientColors,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: weather.gradientColors.first.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: thành phố + icon thời tiết
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.city,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      weather.country,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
                _WeatherIcon(iconCode: weather.icon, size: 56),
              ],
            ),
            const SizedBox(height: 16),

            // Nhiệt độ lớn
            Text(
              '${weather.temp.round()}°C',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 64,
                fontWeight: FontWeight.w200,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              weather.description,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            Text(
              'Cảm giác ${weather.feelsLike.round()}°  •  ${weather.tempMin.round()}° / ${weather.tempMax.round()}°',
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 20),

            // Divider
            Divider(color: Colors.white.withValues(alpha: 0.25), height: 1),
            const SizedBox(height: 16),

            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                WeatherStat(
                  emoji: '💧',
                  value: '${weather.humidity}%',
                  label: 'Độ ẩm',
                ),
                WeatherStat(
                  emoji: '💨',
                  value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                  label: 'Gió',
                ),
                WeatherStat(
                  emoji: '👁️',
                  value: '${(weather.visibility / 1000).round()} km',
                  label: 'Tầm nhìn',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Card nhỏ - dùng cho danh sách lịch sử / dự báo
class WeatherMiniCard extends StatelessWidget {
  final String label;       // "T2", "Hôm qua", ngày tháng...
  final String emoji;
  final String tempStr;     // "32°C" hoặc "28° / 33°"
  final Color color;
  final VoidCallback? onTap;

  const WeatherMiniCard({
    super.key,
    required this.label,
    required this.emoji,
    required this.tempStr,
    this.color = const Color(0xFF378ADD),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 6),
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(
              tempStr,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Stat item tái sử dụng bên trong WeatherCard
class WeatherStat extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;

  const WeatherStat({
    super.key,
    required this.emoji,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

// Widget icon thời tiết từ OpenWeatherMap
class _WeatherIcon extends StatelessWidget {
  final String iconCode;
  final double size;

  const _WeatherIcon({required this.iconCode, this.size = 48});

  @override
  Widget build(BuildContext context) {
    if (iconCode.isEmpty) {
      return Text('🌤️', style: TextStyle(fontSize: size * 0.6));
    }
    return Image.network(
      '${AppConfig.weatherIconBaseUrl}/$iconCode@2x.png',
      width: size,
      height: size,
      errorBuilder: (_, __, ___) =>
          Text('🌤️', style: TextStyle(fontSize: size * 0.6)),
    );
  }
}

// Card lịch sử từ Firestore data
class WeatherHistoryCard extends StatelessWidget {
  final Map<String, dynamic> record;

  const WeatherHistoryCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final temp = (record['temp'] as num?)?.round() ?? '--';
    final city = record['city'] ?? '';
    final date = record['date'] ?? '';
    final condition = record['condition'] ?? '';
    final humidity = record['humidity'] ?? '--';

    // Lấy emoji từ condition
    final emoji = _conditionEmoji(condition);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                Text(
                  date,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$temp°C',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w300),
              ),
              Text(
                '💧 $humidity%',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _conditionEmoji(String condition) {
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
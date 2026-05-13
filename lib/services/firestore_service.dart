import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/weather_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Lưu dữ liệu thời tiết theo ngày
  Future<void> saveWeatherRecord(String uid, WeatherModel weather) async {
    final date =
        '${weather.timestamp.year}-${weather.timestamp.month.toString().padLeft(2, '0')}-${weather.timestamp.day.toString().padLeft(2, '0')}';
    await _db
        .collection('weather_history')
        .doc(uid)
        .collection('records')
        .doc('${date}_${weather.city}')
        .set(weather.toFirestore(), SetOptions(merge: true));
  }

  // Lấy lịch sử thời tiết của user
  Future<List<Map<String, dynamic>>> getWeatherHistory(String uid,
      {int limit = 30}) async {
    final snapshot = await _db
        .collection('weather_history')
        .doc(uid)
        .collection('records')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // [ADMIN] Lấy tất cả dữ liệu thời tiết của mọi user
  Future<List<Map<String, dynamic>>> getAllWeatherRecords({
    String? city,
    DateTime? from,
    DateTime? to,
  }) async {
    // Admin query qua collectionGroup
    Query query = _db.collectionGroup('records');
    if (city != null && city.isNotEmpty) {
      query = query.where('city', isEqualTo: city);
    }
    if (from != null) {
      query = query.where('timestamp',
          isGreaterThanOrEqualTo: from.toIso8601String());
    }
    if (to != null) {
      query =
          query.where('timestamp', isLessThanOrEqualTo: to.toIso8601String());
    }
    final snapshot =
        await query.orderBy('timestamp', descending: true).limit(200).get();
    return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  // [ADMIN] Lấy danh sách users
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final snapshot = await _db.collection('users').get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }
}
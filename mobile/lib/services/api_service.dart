import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;

  ApiService._internal()
      : _dio = Dio(BaseOptions(
          baseUrl: AppConstants.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        )) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            final token = await user.getIdToken();
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Content-Type'] = 'application/json';
          return handler.next(options);
        },
        onError: (e, handler) {
          // Log but don't crash — let callers handle
          print('[ApiService] Error: ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }

  // ─── Generic request ────────────────────────────────────────────────────────
  Future<Response<T>> request<T>(String path,
      {String method = 'GET', dynamic data}) async {
    return await _dio.request<T>(path,
        data: data, options: Options(method: method));
  }

  // ─── Agent pipeline ─────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> processAgentRequest(String userInput, {String? userLocation}) async {
    final res = await _dio.post('/agent/process', data: {
      'user_input': userInput,
      if (userLocation != null) 'user_location': userLocation,
    });
    return res.data as Map<String, dynamic>;
  }

  // ─── Bookings ────────────────────────────────────────────────────────────────
  Future<List<dynamic>> getRecentBookings({String userId = 'demo-user'}) async {
    try {
      final res = await _dio.get('/bookings', queryParameters: {'userId': userId});
      final data = res.data;
      if (data is List) return data;
      if (data is Map && data['bookings'] is List) return data['bookings'];
      return [];
    } catch (_) {
      return [];
    }
  }
}

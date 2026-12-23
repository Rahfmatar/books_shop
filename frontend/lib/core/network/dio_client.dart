import 'package:dio/dio.dart';

class DioClient {
  static Dio getInstance() {
    return Dio(
      BaseOptions(
        baseUrl: 'https://YOUR_BASE_URL',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }
}

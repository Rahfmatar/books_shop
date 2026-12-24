import 'package:dio/dio.dart';

class DioClient {
  static Dio getInstance() {
    return Dio(
      BaseOptions(
        baseUrl: 'https://unsaid-cattle-survival.ngrok-free.dev/api',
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

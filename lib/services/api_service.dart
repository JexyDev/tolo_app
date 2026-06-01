import 'package:dio/dio.dart';

class ApiService {
  // Pattern Singleton agar semua provider berbagi instance Dio yang sama
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  // Sesuaikan ip dengan ip address ( di cmd -> "ipconfig")
  // pastikan portnya sesuai dengan server node.js
  // IP Aktif Komputer Anda saat ini: 192.168.101.27
  // Port Backend Node.js Anda saat ini: 3000
  // Note: Jika menggunakan Emulator Android bawaan, Anda juga bisa memakai http://10.0.2.2:3000

  static const String baseUrl = "http://192.168.101.27:3000/api";
  // static const String uploadsUrl = "http://localhost:3000/uploads";
  static const String uploadsUrl = "http://192.168.101.27:3000/uploads";

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
}

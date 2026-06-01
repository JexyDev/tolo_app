import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

class AuthProviders with ChangeNotifier {
  final ApiService _apiService = ApiService();

  String? _token;
  String? _role;
  String? _namaLengkap;
  String? _email;
  int _saldo = 100000;
  bool _isLoading = false;
  String? _errorMessage;

  // getter biar UI bisa baca data auth
  String? get token => _token;
  String? get role => _role;
  String? get namaLengkap => _namaLengkap;
  String? get email => _email;
  int get saldo => _saldo;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // kirim data registrasi ke API backend
  Future<bool> register(
    String namaLengkap,
    String email,
    String password, {
    String role = 'konsumen',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // nyalain loading biar UI update

    try {
      final response = await _apiService.dio.post(
        '/auth/register',
        data: {
          'nama_lengkap': namaLengkap,
          'email': email,
          'password': password,
          'role': role,
        },
      );
      if (response.statusCode == 201) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _handleError(e);
      notifyListeners();
      return false;
    }
  }

  // kirim email & password buat login
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        // simpen token jwt dari response API
        _token = response.data['token'];

        // ambil role user biar tahu konsumen/merchant
        _role = response.data['user'] != null
            ? response.data['user']['role']
            : 'konsumen';

        _namaLengkap = response.data['user'] != null
            ? response.data['user']['nama']
            : null;

        _email = response.data['user'] != null
            ? response.data['user']['email']
            : null;

        _saldo = response.data['user'] != null && response.data['user']['saldo'] != null
            ? (response.data['user']['saldo'] as num).toInt()
            : 100000;

        // pasang token di dio biar request berikutnya auto terautentikasi
        _apiService.dio.options.headers['Authorization'] = 'Bearer $_token';

        _isLoading = false;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _isLoading = false;
      _handleError(e);
      notifyListeners();
      return false;
    }
  }

  // hapus token & data user pas logout
  void logout() {
    _token = null;
    _role = null;
    _namaLengkap = null;
    _email = null;
    _saldo = 0;
    _apiService.dio.options.headers.remove('Authorization');
    notifyListeners();
  }

  // Ambil profil lengkap & saldo terbaru dari database secara real-time
  Future<void> fetchUserProfile() async {
    try {
      final response = await _apiService.dio.get('/auth/profile');
      if (response.statusCode == 200) {
        final userData = response.data['user'];
        _namaLengkap = userData['nama_lengkap'];
        _email = userData['email'];
        _saldo = userData['saldo'] != null ? (userData['saldo'] as num).toInt() : 0;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Gagal mengambil profil user: ${e.toString()}");
    }
  }

  // Isi saldo / Top up riil ke database
  Future<bool> topUpSaldo(int nominal) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.post(
        '/auth/topup',
        data: {'nominal': nominal},
      );

      if (response.statusCode == 200) {
        _saldo = response.data['saldo'] != null ? (response.data['saldo'] as num).toInt() : _saldo;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _handleError(e);
      notifyListeners();
      return false;
    }
  }

  // rapihin pesan error dari response server
  void _handleError(dynamic error) {
    if (error is DioException && error.response != null) {
      _errorMessage =
          error.response?.data['message'] ?? 'Terjadi kesalahan sistem';
    } else {
      _errorMessage = ' Gagal terhubung ke server. pastikan server BE menyala!';
    }
  }
}

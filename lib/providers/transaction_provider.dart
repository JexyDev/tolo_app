import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

class TransactionProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // fungsi hit API transaksi aman ke backend
  Future<Map<String, dynamic>?> processPayment(int productId, int jumlahBeli) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      // hit endpoint POST /api/transaction/buy yang udah aman pakai Sequelize
      final response = await _apiService.dio.post('/transaction/buy', data: {
        'productId': productId,
        'jumlah': jumlahBeli,
      });

      if (response.statusCode == 201 || response.statusCode == 200) {
        _successMessage = response.data['message'] ?? "Transaksi Berhasil!";
        _isLoading = false;
        notifyListeners();
        return response.data; // Kembalikan objek respons lengkap
      }
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Transaksi gagal diproses';
      } else {
        _errorMessage = 'Gagal terhubung ke server TOLO.';
      }
      notifyListeners();
      return null;
    }
  }

  // reset status pesan pas dialog ditutup
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }
}
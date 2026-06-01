import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tolo_app/models/product_model.dart';
import 'package:tolo_app/models/review_model.dart';
import '../services/api_service.dart';
import '../models/store_model.dart';
import '../utils/pdf_downloader.dart';

class StoreProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<StoreModel> _stores = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<StoreModel> get stores => _stores;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // fungsi buat ambil semua toko dari backend Node.js
  Future<void> fetchAllStores() async {
    _isLoading = true;
    _errorMessage = null;
    // sengaja di-delay dikit biar efek loading bar-nya keliatan keren pas demo
    await Future.delayed(const Duration(seconds: 3));
    notifyListeners();

    try {
      final response = await _apiService.dio.get('/store');

      if (response.statusCode == 200) {
        final List data = response.data['data'];
        _stores = data.map((json) => StoreModel.fromJson(json)).toList();
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = "Gagal memuat toko. Pastikan server Node.js & Laragon menyala!";
      notifyListeners();
    }
  }

  // state baru untuk detail toko
  Map<String, dynamic>? _selectedStoreDetail;
  List<ProductModel> _products = [];
  List<ReviewModel> _reviews = [];
  bool _isDetailLoading = false;

  Map<String, dynamic>? get selectedStoreDetail => _selectedStoreDetail;
  List<ProductModel> get products => _products;
  List<ReviewModel> get reviews => _reviews;
  bool get isDetailLoading => _isDetailLoading;

  Future<void> fetchStoreDetail(int storeId) async {
    _isDetailLoading = true;
    _products = [];
    _reviews = [];
    notifyListeners();

    try {
      // hit request ke endpoint GET /api/store/:id 
      final response = await _apiService.dio.get('/store/$storeId');

      if (response.statusCode == 200) {
        final data = response.data['data'];
        _selectedStoreDetail = data;

        // ambil data produk dari hasil eager loading backend
        if (data['Products'] != null) {
          final List prodList = data['Products'];
          _products = prodList.map((json) => ProductModel.fromJson(json)).toList();
        }

        // ambil data ulasan dari hasil eager loading backend
        if (data['Reviews'] != null) {
          final List revList = data['Reviews'];
          _reviews = revList.map((json) => ReviewModel.fromJson(json)).toList();
        }
      }
      _isDetailLoading = false;
      notifyListeners();
    } catch (e) {
      _isDetailLoading = false;
      _errorMessage = "Gagal memuat detail toko.";
      notifyListeners();
    }
  }

  // fungsi buat daftarin toko baru ke backend
  Future<bool> registerStore({
    required String namaToko,
    required String alamat,
    required String kategori,
    required String jamOperasional,
    required Uint8List fotoBytes,
    required String filename,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final formData = FormData.fromMap({
        'nama_toko': namaToko,
        'alamat': alamat,
        'kategori': kategori,
        'jam_operasional': jamOperasional,
        'foto': MultipartFile.fromBytes(
          fotoBytes,
          filename: filename,
          contentType: MediaType('image', 'png'), // set tipe konten gambar eksponensial/eksplisit biar lolos middleware Multer
        ),
      });

      final response = await _apiService.dio.post(
        '/store/register-store',
        data: formData,
      );

      if (response.statusCode == 201) {
        _isLoading = false;
        // refresh list toko
        fetchAllStores();
        return true;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Terjadi kesalahan sistem';
      } else {
        _errorMessage = "Gagal mendaftarkan toko: ${e.toString()}";
      }
      notifyListeners();
      return false;
    }
  }

  // --- FITUR KELOLA PRODUK MERCHANT ---
  List<ProductModel> _merchantProducts = [];
  List<ProductModel> get merchantProducts => _merchantProducts;
  bool _isProductLoading = false;
  bool get isProductLoading => _isProductLoading;

  Future<void> fetchMerchantProducts() async {
    _isProductLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.get('/product/my-products');
      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];
        _merchantProducts = data.map((json) => ProductModel.fromJson(json)).toList();
      }
      _isProductLoading = false;
      notifyListeners();
    } catch (e) {
      _isProductLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Gagal mengambil produk merchant';
      } else {
        _errorMessage = "Gagal mengambil produk merchant: ${e.toString()}";
      }
      notifyListeners();
    }
  }

  Future<bool> addProduct({
    required String namaProduk,
    required int harga,
    required int stok,
  }) async {
    _isProductLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.post(
        '/product/add',
        data: {
          'nama_produk': namaProduk,
          'harga': harga,
          'stok': stok,
        },
      );

      if (response.statusCode == 201) {
        _isProductLoading = false;
        await fetchMerchantProducts(); // refresh produk
        return true;
      }
      _isProductLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isProductLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Gagal menambah produk';
      } else {
        _errorMessage = "Gagal menambah produk: ${e.toString()}";
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct({
    required int id,
    required String namaProduk,
    required int harga,
    required int stok,
  }) async {
    _isProductLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.put(
        '/product/update/$id',
        data: {
          'nama_produk': namaProduk,
          'harga': harga,
          'stok': stok,
        },
      );

      if (response.statusCode == 200) {
        _isProductLoading = false;
        await fetchMerchantProducts(); // refresh produk
        return true;
      }
      _isProductLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isProductLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Gagal memperbarui produk';
      } else {
        _errorMessage = "Gagal memperbarui produk: ${e.toString()}";
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    _isProductLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.delete('/product/delete/$id');

      if (response.statusCode == 200) {
        _isProductLoading = false;
        await fetchMerchantProducts(); // refresh produk
        return true;
      }
      _isProductLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isProductLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Gagal menghapus produk';
      } else {
        _errorMessage = "Gagal menghapus produk: ${e.toString()}";
      }
      notifyListeners();
      return false;
    }
  }

  // --- FITUR TAMBAH ULASAN/RATING DARI KONSUMEN ---
  Future<bool> addStoreReview({
    required int storeId,
    required int rating,
    required String komentar,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/review/add',
        data: {
          'StoreId': storeId,
          'rating': rating,
          'komentar': komentar,
        },
      );

      if (response.statusCode == 201) {
        // Refresh detail toko biar langsung masuk review terbarunya secara real-time!
        await fetchStoreDetail(storeId);
        fetchAllStores(); // refresh juga daftar toko di halaman utama secara background
        return true;
      }
      return false;
    } catch (e) {
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Gagal menambahkan ulasan';
      } else {
        _errorMessage = "Gagal menambahkan ulasan: ${e.toString()}";
      }
      notifyListeners();
      return false;
    }
  }

  // --- FITUR ANALISIS & LAPORAN PENJUALAN ---
  bool _isReportLoading = false;
  Map<String, dynamic>? _salesReport;

  bool get isReportLoading => _isReportLoading;
  Map<String, dynamic>? get salesReport => _salesReport;

  Future<void> fetchSalesReport() async {
    _isReportLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.get('/transaction/report');
      if (response.statusCode == 200) {
        _salesReport = response.data['data'];
      }
      _isReportLoading = false;
      notifyListeners();
    } catch (e) {
      _isReportLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Gagal mengambil laporan penjualan';
      } else {
        _errorMessage = 'Gagal mengambil laporan penjualan: ${e.toString()}';
      }
      notifyListeners();
    }
  }

  Future<String?> downloadSalesReportPDF(String storeName) async {
    _isReportLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (kIsWeb) {
        final authHeader = _apiService.dio.options.headers['Authorization'] as String?;
        final token = authHeader?.replaceAll('Bearer ', '') ?? '';
        final downloadUrl = '${ApiService.baseUrl}/transaction/report/pdf?token=$token';
        
        // Buka di tab baru (browser akan auto-download PDF)
        triggerPdfDownload(downloadUrl);
        
        _isReportLoading = false;
        notifyListeners();
        return "Web Browser (Tab Baru)";
      }

      String dirPath;
      if (Platform.isAndroid) {
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          dirPath = downloadDir.path;
        } else {
          final extDir = await getExternalStorageDirectory();
          dirPath = extDir?.path ?? (await getApplicationDocumentsDirectory()).path;
        }
      } else {
        String? docPath;
        try {
          final docDir = await getApplicationDocumentsDirectory();
          docPath = docDir.path;
        } catch (_) {
          docPath = Directory.current.path;
        }
        dirPath = docPath;
      }

      final fileName = 'Laporan_Penjualan_${storeName.replaceAll(RegExp(r'\s+'), '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final filePath = '$dirPath/$fileName';

      final response = await _apiService.dio.get(
        '/transaction/report/pdf',
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode == 200) {
        final File file = File(filePath);
        await file.writeAsBytes(response.data);
        _isReportLoading = false;
        notifyListeners();
        return filePath;
      } else {
        _isReportLoading = false;
        _errorMessage = 'Gagal mengunduh laporan PDF dari server.';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _isReportLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Gagal mengunduh PDF';
      } else {
        _errorMessage = 'Gagal mengunduh PDF: ${e.toString()}';
      }
      notifyListeners();
      return null;
    }
  }
}
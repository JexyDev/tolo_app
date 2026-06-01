class StoreModel {
  final int id;
  final String namaToko;
  final String alamat;
  final String foto;
  final String kategori;
  final String jamOperasional;
  final int ulasanCount;
  final double ratingAvg;

  StoreModel({
    required this.id,
    required this.namaToko,
    required this.alamat,
    required this.foto,
    required this.kategori,
    required this.jamOperasional,
    required this.ulasanCount,
    required this.ratingAvg,
  });

  // Fungsi untuk mengubah JSON dari Backend menjadi Objek Flutter
  factory StoreModel.fromJson(Map<String, dynamic> json) {
    int count = 0;
    double avg = 4.5; // Default rating jika belum ada ulasan
    if (json['Reviews'] != null) {
      final List revList = json['Reviews'];
      count = revList.length;
      if (count > 0) {
        double sum = 0;
        for (var r in revList) {
          sum += (r['rating'] as num).toDouble();
        }
        avg = sum / count;
      }
    }

    return StoreModel(
      id: json['id'],
      namaToko: json['nama_toko'],
      alamat: json['alamat'],
      foto: json['foto'],
      kategori: json['kategori'] ?? 'Kuliner',
      jamOperasional: json['jam_operasional'] ?? '08:00 - 20:00',
      ulasanCount: count,
      ratingAvg: avg,
    );
  }
}
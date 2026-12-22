import 'package:cloud_firestore/cloud_firestore.dart';

/// Satu kelas berat — isi dokumen `kelasBerat/{id}` (D29).
///
/// Kelas berat adalah **data acuan**, bukan aturan bisnis: daftarnya diisi
/// pengelola, lalu atlet boleh memakainya sebagai isian cepat pada halaman
/// Target Timbang.
///
/// Nilai `batasKg` **disalin** ke `targets/{uid}.batasBerat` saat atlet
/// memilihnya, bukan disimpan sebagai rujukan. Dengan begitu mengubah kelas
/// tidak diam-diam mengubah target atlet yang sudah menetapkannya — atlet tetap
/// pemilik targetnya sendiri.
class KelasBerat {
  const KelasBerat({
    required this.id,
    required this.nama,
    required this.batasKg,
    this.urutan = 0,
    this.diperbaruiPada,
  });

  /// Document id. Kosong berarti belum tersimpan.
  final String id;

  final String nama;

  /// Batas atas kelas, dalam kilogram.
  final double batasKg;

  /// Urutan tampil (kecil dulu). Sama dengan urutan resmi kelas, jadi
  /// pengelola tidak perlu mengurutkan ulang setiap kali menambah kelas.
  final int urutan;

  final DateTime? diperbaruiPada;

  bool get tersimpan => id.isNotEmpty;

  /// Dokumen rusak (tanpa nama atau batas bukan angka) diabaikan, bukan
  /// mematikan seluruh daftar.
  static KelasBerat? fromMap(String id, Map<String, dynamic>? data) {
    if (data == null) return null;
    final nama = (data['nama'] as String?)?.trim() ?? '';
    final batas = data['batasKg'];
    if (nama.isEmpty || batas is! num) return null;

    return KelasBerat(
      id: id,
      nama: nama,
      batasKg: batas.toDouble(),
      urutan: (data['urutan'] as num?)?.toInt() ?? 0,
      diperbaruiPada: switch (data['diperbaruiPada']) {
        final Timestamp t => t.toDate(),
        final DateTime d => d,
        _ => null,
      },
    );
  }

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'batasKg': batasKg,
        'urutan': urutan,
        'diperbaruiPada': FieldValue.serverTimestamp(),
      };

  KelasBerat copyWith({
    String? id,
    String? nama,
    double? batasKg,
    int? urutan,
  }) {
    return KelasBerat(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      batasKg: batasKg ?? this.batasKg,
      urutan: urutan ?? this.urutan,
      diperbaruiPada: diperbaruiPada,
    );
  }

  /// Urut menurut `urutan`, lalu nama — pengurutan di Dart (D24: tanpa
  /// `orderBy` supaya tidak menuntut indeks komposit).
  static int bandingkan(KelasBerat a, KelasBerat b) {
    final beda = a.urutan.compareTo(b.urutan);
    if (beda != 0) return beda;
    return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
  }
}

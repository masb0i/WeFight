import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/kelas_berat.dart';

/// Akses data kelas berat (`kelasBerat/{id}`).
///
/// Semua pengguna yang masuk boleh membaca; menulis hanya pengelola — aturan
/// itu ditegakkan di `firestore.rules`, bukan di sini.
abstract interface class KelasBeratRepository {
  /// Seluruh kelas, sudah terurut. Stream supaya perubahan dari pengelola
  /// langsung terlihat di perangkat atlet tanpa memuat ulang.
  Stream<List<KelasBerat>> pantau();

  /// Menambah kelas baru (id kosong) atau memperbarui yang sudah ada.
  Future<void> simpan(KelasBerat kelas);

  Future<void> hapus(String id);
}

class FirestoreKelasBeratRepository implements KelasBeratRepository {
  FirestoreKelasBeratRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _kelas =>
      _db.collection('kelasBerat');

  @override
  Stream<List<KelasBerat>> pantau() {
    return _kelas.snapshots().map((snap) {
      final daftar = <KelasBerat>[];
      for (final doc in snap.docs) {
        final kelas = KelasBerat.fromMap(doc.id, doc.data());
        if (kelas != null) daftar.add(kelas);
      }
      daftar.sort(KelasBerat.bandingkan);
      return daftar;
    });
  }

  @override
  Future<void> simpan(KelasBerat kelas) {
    if (kelas.tersimpan) {
      return _kelas.doc(kelas.id).set(kelas.toMap(), SetOptions(merge: true));
    }
    return _kelas.add(kelas.toMap());
  }

  @override
  Future<void> hapus(String id) => _kelas.doc(id).delete();
}

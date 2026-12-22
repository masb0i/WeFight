import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/kelas_berat_repository.dart';
import '../models/kelas_berat.dart';

/// Repository kelas berat. Di test di-override dengan implementasi palsu.
final kelasBeratRepositoryProvider = Provider<KelasBeratRepository>((ref) {
  return FirestoreKelasBeratRepository(FirebaseFirestore.instance);
});

/// Seluruh kelas berat, sudah terurut.
///
/// Selalu mengirim daftar (bukan null): belum ada kelas = daftar kosong.
/// Dipakai dua tempat — halaman pengelola dan isian cepat di Target Timbang.
final kelasBeratProvider = StreamProvider<List<KelasBerat>>((ref) {
  return ref.watch(kelasBeratRepositoryProvider).pantau();
});

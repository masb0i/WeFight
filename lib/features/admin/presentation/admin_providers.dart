import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_format.dart';
import '../../profile/models/user_profile.dart';
import '../../target/models/target.dart';
import '../../weight_log/models/weight_log.dart';
import '../models/admin_data.dart';

/// Data dasbor pengelola.
///
/// Sengaja `FutureProvider`, bukan stream: dasbor ini adalah laporan, bukan
/// layar kerja. Satu kali baca + tombol "Muat ulang" lebih murah dan lebih
/// mudah diuji daripada menggabungkan tiga stream sekaligus.
///
/// Tiga pembacaan koleksi penuh, tanpa `orderBy` — D24 tetap dipegang.
/// Pengurutan dilakukan di Dart oleh [AdminData].
final adminDataProvider = FutureProvider<AdminData>((ref) async {
  final db = FirebaseFirestore.instance;

  final usersSnap = await db.collection('users').get();
  final targetsSnap = await db.collection('targets').get();
  final logsSnap = await db.collection('weightLogs').get();

  final pengguna = <UserProfile>[];
  for (final doc in usersSnap.docs) {
    final profil = UserProfile.fromMap(doc.id, doc.data());
    // Dokumen tanpa nama (sisa uji manual) tidak ditampilkan.
    if (profil.nama.isEmpty && profil.email.isEmpty) continue;
    pengguna.add(profil);
  }

  final target = <String, ({double? batas, DateTime? tanggal})>{};
  for (final doc in targetsSnap.docs) {
    final t = Target.fromDoc(doc);
    if (t.kosong) continue;
    target[doc.id] = (batas: t.batasBerat, tanggal: t.tanggalTimbang);
  }

  final catatanPerUid = <String, List<WeightLog>>{};
  for (final doc in logsSnap.docs) {
    final data = doc.data();
    final uid = data['uid'];
    final log = WeightLog.fromMap(doc.id, data);
    if (log == null || uid is! String || uid.isEmpty) continue;
    catatanPerUid.putIfAbsent(uid, () => <WeightLog>[]).add(log);
  }

  return AdminData.dari(
    pengguna: pengguna,
    target: target,
    catatanPerUid: catatanPerUid,
    hariIni: AppDate.hariIni(),
  );
});

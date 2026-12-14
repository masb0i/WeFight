import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/user_repository.dart';
import '../models/user_profile.dart';

/// Repository profil (`users/{uid}`).
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirestoreUserRepository(FirebaseFirestore.instance);
});

/// Profil pengguna yang sedang masuk, termasuk peran.
///
/// Dibaca sebagai stream, bukan sekali: peran diubah lewat Firebase Console,
/// dan dengan stream perubahan itu langsung terlihat tanpa perlu keluar-masuk
/// aplikasi. Dokumen yang belum ada menghasilkan `null`, yang dibaca sebagai
/// atlet — bukan galat.
final profilProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream<UserProfile?>.value(null);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((snap) => snap.exists ? UserProfile.fromMap(uid, snap.data()) : null);
});

/// Peran pengguna aktif. Bawaannya atlet selama profil belum termuat.
final peranProvider = Provider<Peran>((ref) {
  return ref.watch(profilProvider).asData?.value?.peran ?? Peran.atlet;
});

/// `true` bila profil sudah termuat dan perannya admin.
///
/// Dipakai untuk menyembunyikan menu, bukan untuk menjaga akses — penjagaan
/// sebenarnya ada di `AdminGate` dan di `firestore.rules`.
final adalahAdminProvider = Provider<bool>((ref) {
  return ref.watch(profilProvider).asData?.value?.adalahAdmin ?? false;
});

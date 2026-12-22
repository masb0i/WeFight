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

/// Nama yang ditampilkan di sapaan Dashboard dan halaman Profil.
///
/// Diambil dari dokumen profil lebih dulu: nama bisa diubah dari halaman
/// Profil, dan perubahan itu harus langsung terlihat. `displayName` dari Auth
/// hanya cadangan bila profil belum termuat.
final namaPenggunaProvider = Provider<String>((ref) {
  final profil = ref.watch(profilProvider).asData?.value;
  final dariProfil = profil?.nama.trim() ?? '';
  if (dariProfil.isNotEmpty) return dariProfil;

  final user = ref.watch(authStateProvider).asData?.value;
  final dariAuth = user?.displayName?.trim() ?? '';
  if (dariAuth.isNotEmpty) return dariAuth;

  final email = user?.email;
  if (email != null && email.contains('@')) return email.split('@').first;
  return 'Fighter';
});

/// Inisial untuk avatar, diturunkan dari [namaPenggunaProvider].
final inisialPenggunaProvider = Provider<String>((ref) {
  final nama = ref.watch(namaPenggunaProvider);
  return nama.isEmpty ? 'F' : nama.substring(0, 1).toUpperCase();
});

/// `true` bila profil sudah termuat dan perannya admin.
///
/// Dipakai untuk menyembunyikan menu, bukan untuk menjaga akses — penjagaan
/// sebenarnya ada di `AdminGate` dan di `firestore.rules`.
final adalahAdminProvider = Provider<bool>((ref) {
  return ref.watch(profilProvider).asData?.value?.adalahAdmin ?? false;
});

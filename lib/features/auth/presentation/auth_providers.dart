import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';

/// Repository autentikasi.
///
/// Di lingkungan test, provider ini **tidak** boleh disentuh tanpa override
/// karena `FirebaseAuth.instance` menuntut Firebase sudah diinisialisasi.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(FirebaseAuth.instance);
});

/// Status sesi. Null berarti belum masuk.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// uid pengguna yang sedang masuk. Null saat belum masuk atau masih dimuat.
///
/// Semua query Firestore memakai uid ini — tidak pernah uid dari parameter
/// luar — sehingga data tidak mungkin tercampur antar akun.
final currentUidProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).asData?.value?.uid;
});

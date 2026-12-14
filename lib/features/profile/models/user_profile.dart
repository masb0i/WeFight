import 'package:cloud_firestore/cloud_firestore.dart';

/// Peran pengguna — field `peran` pada dokumen `users/{uid}`.
///
/// Disimpan sebagai teks, bukan angka: bisa dibaca langsung di Firebase
/// Console saat pemilik menaikkan satu akun menjadi pengelola, dan tetap
/// terbaca kalau skema ini dibuka orang lain.
///
/// Penetapan admin **tidak** bisa dilakukan dari aplikasi. Aturan Firestore
/// menolak permintaan yang mengubah `peran`, jadi satu-satunya jalan adalah
/// lewat Console — itu yang membuat klaim "anti privilege escalation" bisa
/// dibuktikan, bukan sekadar ditulis.
enum Peran {
  atlet('atlet'),
  admin('admin');

  const Peran(this.kode);

  /// Nilai yang disimpan di Firestore.
  final String kode;

  /// Dokumen lama (sebelum peran ada) tidak punya field ini. Apa pun selain
  /// `'admin'` dibaca sebagai atlet, jadi tidak perlu migrasi data.
  static Peran dariKode(Object? nilai) =>
      nilai == admin.kode ? Peran.admin : Peran.atlet;
}

/// Profil pengguna — isi dokumen `users/{uid}` (PLAN §1.3).
///
/// Nama untuk sapaan Dashboard tetap dibaca dari `displayName` Firebase Auth
/// (tanpa pembacaan Firestore tambahan). Dokumen ini ditulis sekali saat
/// Daftar supaya skema data sesuai worksheet dan aturan keamanan punya
/// contoh koleksi milik pengguna.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.nama,
    required this.email,
    this.peran = Peran.atlet,
    this.dibuatPada,
  });

  final String uid;
  final String nama;
  final String email;
  final Peran peran;
  final DateTime? dibuatPada;

  bool get adalahAdmin => peran == Peran.admin;

  factory UserProfile.fromMap(String uid, Map<String, dynamic>? data) {
    return UserProfile(
      uid: uid,
      nama: (data?['nama'] as String?)?.trim() ?? '',
      email: (data?['email'] as String?)?.trim() ?? '',
      peran: Peran.dariKode(data?['peran']),
      dibuatPada: switch (data?['dibuatPada']) {
        final Timestamp t => t.toDate(),
        final DateTime d => d,
        _ => null,
      },
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'nama': nama,
        'email': email,
        'peran': peran.kode,
        'dibuatPada': dibuatPada == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(dibuatPada!),
      };
}

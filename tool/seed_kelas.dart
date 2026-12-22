// Alat bantu (bukan bagian aplikasi): mengisi kelas berat standar ke Firestore.
//
//   dart run tool/seed_kelas.dart
//
// Menulis sebagai akun PENGELOLA (`pelatih@wefight.demo`) karena aturan
// Firestore hanya mengizinkan admin menulis koleksi `kelasBerat`.
// Akun itu harus sudah dinaikkan lewat Console — lihat README §Peran pengguna.
//
// Idempoten: document id tetap, jadi menjalankannya dua kali menimpa data yang
// sama, bukan membuat duplikat.

import 'dart:io';

import 'firebase_rest.dart';

const _emailAdmin = 'pelatih@wefight.demo';
const _password = 'wefight123';

/// Urutan resmi kelas di Muay Thai (ringan → berat).
const _kelas = <({String id, String nama, double batas, int urutan})>[
  (id: 'flyweight', nama: 'Flyweight', batas: 51, urutan: 0),
  (id: 'bantamweight', nama: 'Bantamweight', batas: 54, urutan: 1),
  (id: 'featherweight', nama: 'Featherweight', batas: 57, urutan: 2),
  (id: 'lightweight', nama: 'Lightweight', batas: 61, urutan: 3),
  (id: 'welterweight', nama: 'Welterweight', batas: 67, urutan: 4),
  (id: 'middleweight', nama: 'Middleweight', batas: 72, urutan: 5),
  (id: 'lightheavyweight', nama: 'Light Heavyweight', batas: 79, urutan: 6),
  (id: 'cruiserweight', nama: 'Cruiserweight', batas: 86, urutan: 7),
  (id: 'heavyweight', nama: 'Heavyweight', batas: 91, urutan: 8),
];

Future<void> main() async {
  final config = bacaKonfigurasi();
  final api = FirebaseRest(config);

  stdout.writeln('WeFight — isi kelas berat standar');
  stdout.writeln('  proyek : ${config.projectId}');
  stdout.writeln('  akun   : $_emailAdmin');
  stdout.writeln('');

  try {
    final sesi = await api.masuk(email: _emailAdmin, password: _password);
    final profil = await api.bacaDokumen(
      path: 'users/${sesi.uid}',
      idToken: sesi.idToken,
    );
    final peran = _nilaiTeks(profil, 'peran') ?? 'atlet';
    if (peran != 'admin') {
      stderr.writeln('  GAGAL  akun $_emailAdmin berperan "$peran", bukan admin.');
      stderr.writeln('  Naikkan dulu lewat Firebase Console -> users/${sesi.uid}');
      stderr.writeln('  -> ubah peran menjadi "admin", lalu jalankan lagi.');
      exitCode = 1;
      return;
    }

    final sekarang = DateTime.now();
    for (final k in _kelas) {
      await api.tulisDokumen(
        path: 'kelasBerat/${k.id}',
        idToken: sesi.idToken,
        fields: {
          'nama': fieldTeks(k.nama),
          'batasKg': fieldAngka(k.batas),
          'urutan': fieldAngka(k.urutan.toDouble()),
          'diperbaruiPada': fieldWaktu(sekarang),
        },
      );
      stdout.writeln('  ${k.nama.padRight(16)} <= ${k.batas.toStringAsFixed(0)} kg ... ok');
    }

    stdout.writeln('');
    stdout.writeln('Selesai: ${_kelas.length} kelas berat siap dipakai.');
  } on ApiException catch (e) {
    stderr.writeln('');
    stderr.writeln('GAGAL: ${e.pesan}');
    stderr.writeln('Pastikan akun $_emailAdmin sudah ada dan berperan admin.');
    exitCode = 1;
  }
}

String? _nilaiTeks(Map<String, dynamic> dokumen, String field) {
  final fields = dokumen['fields'];
  if (fields is! Map) return null;
  final isi = fields[field];
  if (isi is! Map) return null;
  final nilai = isi['stringValue'];
  return nilai is String ? nilai : null;
}

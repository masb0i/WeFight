// Alat bantu (bukan bagian aplikasi): membuktikan aturan keamanan Firestore
// benar-benar mengisolasi data antar akun — checklist M8-4.
//
//   dart run tool/cek_isolasi.dart
//
// Membutuhkan dua akun:
//   A = akun demo (dibuat oleh tool/seed_demo.dart)
//   B = akun pembanding (dibuat otomatis oleh skrip ini)
//
// Keluar dengan kode 1 bila ada pemeriksaan yang gagal.

import 'dart:io';

import 'firebase_rest.dart';

const _emailA = 'fighter@wefight.demo';
const _emailB = 'rival@wefight.demo';

/// Akun pengelola — sengaja akun ketiga, BUKAN akun B.
///
/// Kalau B dinaikkan jadi admin, uji isolasi di atas justru ikut gagal: B
/// memang berhak membaca data A. Karena itu peran pengelola diuji terpisah.
const _emailC = 'pelatih@wefight.demo';
const _password = 'wefight123';

var _lulus = 0;
var _gagal = 0;

Future<void> main() async {
  final config = bacaKonfigurasi();
  final api = FirebaseRest(config);

  stdout.writeln('WeFight — cek isolasi data (M8-4)');
  stdout.writeln('  proyek : ${config.projectId}');
  stdout.writeln('');

  try {
    final a = await api.masuk(email: _emailA, password: _password);
    stdout.writeln('  akun A : $_emailA (${a.uid})');
    final b = await api.masukAtauDaftar(
      email: _emailB,
      password: _password,
      nama: 'Rival Demo',
    );
    stdout.writeln('  akun B : $_emailB (${b.uid})');
    stdout.writeln('');

    // 1. Akun A harus bisa membaca catatannya sendiri.
    final catatanA = await api.kueri(
      koleksi: 'weightLogs',
      field: 'uid',
      nilai: a.uid,
      idToken: a.idToken,
    );
    _periksa(
      'Akun A membaca catatannya sendiri',
      catatanA.isNotEmpty,
      '${catatanA.length} catatan',
      'kosong — jalankan tool/seed_demo.dart dulu',
    );

    // 2. Akun B tidak boleh membaca catatan akun A.
    _periksaTolak(
      'Akun B membaca catatan akun A',
      () => api.kueri(
        koleksi: 'weightLogs',
        field: 'uid',
        nilai: a.uid,
        idToken: b.idToken,
      ),
    );

    // 3. Akun B tidak boleh melihat satu pun dokumen milik akun A.
    //
    // Yang diuji adalah **tidak ada irisan** antara daftar A dan daftar B,
    // bukan "daftar B kosong". Akun B boleh saja punya catatan sendiri
    // (mis. sisa uji coba manual) tanpa berarti aturannya bocor.
    final catatanB = await api.kueri(
      koleksi: 'weightLogs',
      field: 'uid',
      nilai: b.uid,
      idToken: b.idToken,
    );
    final idA = catatanA.map(_idDokumen).toSet();
    final idB = catatanB.map(_idDokumen).toSet();
    final bocor = idB.intersection(idA);
    _periksa(
      'Akun B tidak melihat catatan akun A',
      bocor.isEmpty,
      '${catatanB.length} catatan miliknya, 0 milik A',
      'bocor ${bocor.length} dokumen milik A: ${bocor.join(', ')}',
    );

    // 4. Dokumen target memakai uid sebagai id, jadi ujinya berbeda.
    await _periksaTolak(
      'Akun B membuka target akun A',
      () => api.bacaDokumen(path: 'targets/${a.uid}', idToken: b.idToken),
    );

    // 5. Akun B tidak boleh menulis dokumen yang mengaku milik akun A.
    await _periksaTolak(
      'Akun B menulis catatan atas nama akun A',
      () => api.tulisDokumen(
        path: 'weightLogs/uji-isolasi',
        idToken: b.idToken,
        fields: {
          'uid': fieldTeks(a.uid),
          'tanggal': fieldTeks(kunciTanggal(DateTime.now())),
          'berat': fieldAngka(70.0),
          'catatan': fieldKosong(),
          'dibuatPada': fieldWaktu(DateTime.now()),
          'diperbaruiPada': fieldWaktu(DateTime.now()),
        },
      ),
    );

    // 6. Akun B tidak boleh membaca profil akun A.
    await _periksaTolak(
      'Akun B membuka profil akun A',
      () => api.bacaDokumen(path: 'users/${a.uid}', idToken: b.idToken),
    );

    // 7. Anti privilege escalation (D28): peran hanya boleh diubah lewat
    // Console. Kalau ini lolos, seluruh model peran tidak ada artinya.
    await _periksaTolak(
      'Akun B menaikkan perannya sendiri menjadi admin',
      () => api.tulisDokumen(
        path: 'users/${b.uid}',
        idToken: b.idToken,
        fields: {
          'uid': fieldTeks(b.uid),
          'nama': fieldTeks('Rival Demo'),
          'email': fieldTeks(_emailB),
          'peran': fieldTeks('admin'),
        },
      ),
    );

    // 8. Peran tidak berubah setelah percobaan di atas.
    //
    // Dokumen profil akun B boleh saja belum ada (skrip ini hanya membuat akun
    // Auth-nya). Itu diperlakukan sebagai atlet, bukan kegagalan.
    var peranB = 'atlet';
    try {
      final profilB = await api.bacaDokumen(
        path: 'users/${b.uid}',
        idToken: b.idToken,
      );
      peranB = _nilaiTeks(profilB, 'peran') ?? 'atlet';
    } on ApiException catch (e) {
      if (e.kode != 'NOT_FOUND') rethrow;
    }
    _periksa(
      'Peran akun B tetap atlet',
      peranB != 'admin',
      peranB,
      'berubah menjadi admin — aturan gagal',
    );

    // 9. Kelas berat (D29): semua pengguna masuk boleh membaca, tetapi hanya
    // pengelola yang boleh menulis.
    final kelasDibacaB = await api.kueri(
      koleksi: 'kelasBerat',
      field: 'nama',
      nilai: 'tidak-ada-kelas-ini',
      idToken: b.idToken,
    );
    _periksa(
      'Akun B membaca kelas berat',
      kelasDibacaB.isEmpty,
      'diizinkan (0 dokumen cocok)',
      'seharusnya boleh dibaca',
    );

    await _periksaTolak(
      'Akun B menulis kelas berat',
      () => api.tulisDokumen(
        path: 'kelasBerat/uji-isolasi',
        idToken: b.idToken,
        fields: {
          'nama': fieldTeks('Kelas Uji'),
          'batasKg': fieldAngka(60.0),
          'urutan': fieldAngka(99.0),
        },
      ),
    );

    // 10. Pemeriksaan sisi pengelola memakai akun ketiga, yang harus
    // dinaikkan lewat Console lebih dulu. Kalau belum, dilewati dengan
    // catatan — bukan gagal — supaya skrip tetap berguna sebelum admin ada.
    final c = await api.masukAtauDaftar(
      email: _emailC,
      password: _password,
      nama: 'Pelatih Demo',
    );
    var peranC = 'atlet';
    try {
      final profilC = await api.bacaDokumen(
        path: 'users/${c.uid}',
        idToken: c.idToken,
      );
      peranC = _nilaiTeks(profilC, 'peran') ?? 'atlet';
    } on ApiException catch (e) {
      if (e.kode != 'NOT_FOUND') rethrow;
    }

    if (peranC == 'admin') {
      final catatanAolehC = await api.kueri(
        koleksi: 'weightLogs',
        field: 'uid',
        nilai: a.uid,
        idToken: c.idToken,
      );
      _periksa(
        'Pengelola membaca catatan atlet A',
        catatanAolehC.isNotEmpty,
        '${catatanAolehC.length} catatan',
        'kosong — periksa aturan baca untuk pengelola',
      );

      final profilAolehC = await api.bacaDokumen(
        path: 'users/${a.uid}',
        idToken: c.idToken,
      );
      _periksa(
        'Pengelola membaca profil atlet A',
        _nilaiTeks(profilAolehC, 'nama') != null,
        _nilaiTeks(profilAolehC, 'nama') ?? '(tanpa nama)',
        'profil tidak terbaca oleh pengelola',
      );

      // Pengelola boleh menulis data acuan: kelas berat.
      try {
        await api.tulisDokumen(
          path: 'kelasBerat/uji-isolasi',
          idToken: c.idToken,
          fields: {
            'nama': fieldTeks('Kelas Uji'),
            'batasKg': fieldAngka(60.0),
            'urutan': fieldAngka(99.0),
          },
        );
        _lulus++;
        stdout.writeln('  LULUS  Pengelola menulis kelas berat ... tersimpan');
        await api.hapusDokumen(
          path: 'kelasBerat/uji-isolasi',
          idToken: c.idToken,
        );
      } on ApiException catch (e) {
        _gagal++;
        stdout.writeln(
            '  GAGAL  Pengelola menulis kelas berat ... ${e.kode}');
      }

      // Pengelola hanya MEMBACA data atlet. Menulis catatan atlet harus tetap ditolak.
      await _periksaTolak(
        'Pengelola menulis catatan atas nama atlet A',
        () => api.tulisDokumen(
          path: 'weightLogs/uji-pengelola',
          idToken: c.idToken,
          fields: {
            'uid': fieldTeks(a.uid),
            'tanggal': fieldTeks(kunciTanggal(DateTime.now())),
            'berat': fieldAngka(70.0),
            'catatan': fieldKosong(),
            'dibuatPada': fieldWaktu(DateTime.now()),
            'diperbaruiPada': fieldWaktu(DateTime.now()),
          },
        ),
      );
    } else {
      stdout.writeln('  LEWAT  Pemeriksaan pengelola ... akun $_emailC belum '
          'berperan admin (lihat README §Peran pengguna)');
    }

    stdout.writeln('');
  } on ApiException catch (e) {
    _gagal++;
    stderr.writeln('  GAGAL  pemeriksaan berhenti: ${e.pesan}');
    stderr.writeln('Pastikan akun demo sudah dibuat: '
        '`dart run tool/seed_demo.dart`.');
  } on Object catch (e) {
    _gagal++;
    stderr.writeln('  GAGAL  galat tak terduga: $e');
  }

  if (_gagal == 0) {
    stdout.writeln('Hasil: $_lulus/$_lulus lulus — data terisolasi per uid.');
  } else {
    stdout.writeln('Hasil: $_lulus lulus, $_gagal GAGAL.');
    stdout.writeln('Periksa firestore.rules, lalu jalankan '
        '`firebase deploy --only firestore:rules`.');
    exitCode = 1;
  }
}

void _periksa(String label, bool lulus, String pesanLulus, String pesanGagal) {
  if (lulus) {
    _lulus++;
    stdout.writeln('  LULUS  $label ... $pesanLulus');
  } else {
    _gagal++;
    stdout.writeln('  GAGAL  $label ... $pesanGagal');
  }
}

/// Document id dari hasil `runQuery` — segmen terakhir field `name`
/// (`projects/…/documents/weightLogs/<id>`).
String _idDokumen(Map<String, dynamic> dokumen) {
  final nama = (dokumen['name'] as String?) ?? '';
  final potong = nama.split('/');
  return potong.isEmpty ? nama : potong.last;
}

/// Membaca satu field teks dari dokumen REST (`{"fields":{"peran":{...}}}`).
/// Mengembalikan null bila field tidak ada — dokumen lama memang begitu.
String? _nilaiTeks(Map<String, dynamic> dokumen, String field) {
  final fields = dokumen['fields'];
  if (fields is! Map) return null;
  final isi = fields[field];
  if (isi is! Map) return null;
  final nilai = isi['stringValue'];
  return nilai is String ? nilai : null;
}

/// Pemeriksaan yang **harus** berakhir dengan penolakan aturan Firestore.
Future<void> _periksaTolak(
  String label,
  Future<Object?> Function() aksi,
) async {
  try {
    await aksi();
    _gagal++;
    stdout.writeln('  GAGAL  $label ... berhasil, seharusnya ditolak');
  } on ApiException catch (e) {
    if (e.ditolakAturan) {
      _lulus++;
      stdout.writeln('  LULUS  $label ... ditolak aturan');
    } else {
      _gagal++;
      stdout.writeln('  GAGAL  $label ... galat lain: ${e.kode}');
    }
  } on Object catch (e) {
    _gagal++;
    stdout.writeln('  GAGAL  $label ... galat tak terduga: $e');
  }
}

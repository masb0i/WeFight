import '../../../core/utils/weight_math.dart';
import '../../profile/models/user_profile.dart';
import '../../weight_log/models/weight_log.dart';

/// Ringkasan satu atlet untuk dasbor pengelola.
///
/// Semua angka diturunkan dari data mentah (`users`, `targets`, `weightLogs`)
/// memakai `WeightMath` yang sama dengan Dashboard atlet — supaya "2,6 kg di
/// atas batas" di dasbor pengelola dan di layar atlet tidak pernah berbeda.
class AtletRingkas {
  const AtletRingkas({
    required this.profil,
    required this.acuan,
    required this.jumlahCatatan,
    this.beratTerakhir,
    this.tanggalTerakhir,
    this.batasBerat,
    this.tanggalTimbang,
  });

  final UserProfile profil;

  /// Tanggal acuan untuk hitung mundur dan "berapa hari sejak mencatat".
  ///
  /// Diberikan, bukan diambil dari `DateTime.now()` di dalam: dengan begitu
  /// seluruh ringkasan dihitung terhadap hari yang sama (satu kali baca jam)
  /// dan hasilnya bisa diuji tanpa bergantung kapan test dijalankan.
  final DateTime acuan;

  final int jumlahCatatan;

  final double? beratTerakhir;
  final DateTime? tanggalTerakhir;
  final double? batasBerat;
  final DateTime? tanggalTimbang;

  bool get punyaTarget => batasBerat != null || tanggalTimbang != null;

  bool get punyaCatatan => beratTerakhir != null;

  /// Selisih berat terakhir terhadap batas. Null bila salah satunya kosong.
  double? get selisih {
    final berat = beratTerakhir;
    final batas = batasBerat;
    if (berat == null || batas == null) return null;
    return WeightMath.hitungSelisih(beratTerakhir: berat, batasBerat: batas);
  }

  bool get diAtasBatas => (selisih ?? 0) > 0;

  /// Sisa hari menuju timbang. Null bila tanggal timbang belum diisi.
  int? get sisaHari {
    final tanggal = tanggalTimbang;
    if (tanggal == null) return null;
    return WeightMath.hitungSisaHari(tanggal, hariIni: acuan);
  }

  /// Berapa hari sejak catatan terakhir. Null bila belum pernah mencatat.
  int? get hariSejakCatatan {
    final tanggal = tanggalTerakhir;
    if (tanggal == null) return null;
    return WeightMath.hitungSisaHari(tanggal, hariIni: acuan).abs();
  }

  /// Alasan atlet ini muncul di daftar "perlu perhatian".
  ///
  /// Urutannya sengaja: yang paling bisa ditindaklanjuti lebih dulu. Tidak ada
  /// kata penilaian ("gemuk", "buruk") — hanya keadaan data.
  String? get catatanMasalah {
    if (!punyaTarget) return 'Belum ada target';
    if (!punyaCatatan) return 'Belum ada catatan';
    final sisa = sisaHari;
    if (sisa != null && sisa < 0) return 'Timbang sudah lewat';
    if (diAtasBatas) return 'Masih di atas batas';
    final jeda = hariSejakCatatan;
    if (jeda != null && jeda >= 7) return 'Tidak mencatat $jeda hari';
    return null;
  }

  /// 0 = paling mendesak. Dipakai untuk mengurutkan tanpa mengubah daftar asli.
  int get bobotMendesak {
    if (!punyaTarget) return 0;
    if (!punyaCatatan) return 1;
    final sisa = sisaHari;
    if (sisa != null && sisa < 0) return 2;
    if (diAtasBatas) return 3;
    final jeda = hariSejakCatatan;
    if (jeda != null && jeda >= 7) return 4;
    return 5;
  }
}

/// Satu baris "aktivitas terbaru" di dasbor pengelola: catatan berat siapa,
/// berapa, kapan.
class Aktivitas {
  const Aktivitas({
    required this.uid,
    required this.namaAtlet,
    required this.berat,
    required this.tanggal,
  });

  final String uid;
  final String namaAtlet;
  final double berat;
  final DateTime tanggal;
}

/// Seluruh data yang dibaca dasbor pengelola.
class AdminData {
  const AdminData({
    required this.atlet,
    required this.catatanTujuhHari,
    this.aktivitas = const <Aktivitas>[],
  });

  final List<AtletRingkas> atlet;

  /// Jumlah catatan berat dari semua atlet dalam 7 hari terakhir.
  final int catatanTujuhHari;

  /// Lima catatan terbaru lintas atlet, terbaru lebih dulu.
  final List<Aktivitas> aktivitas;

  int get totalAtlet => atlet.length;

  int get jumlahPunyaTarget => atlet.where((a) => a.punyaTarget).length;

  int get jumlahDiAtasBatas => atlet.where((a) => a.diAtasBatas).length;

  int get jumlahTanpaCatatan => atlet.where((a) => !a.punyaCatatan).length;

  // Empat keranjang keadaan atlet — jumlahnya selalu sama dengan totalAtlet.
  int get jumlahBelumTarget => atlet.where((a) => !a.punyaTarget).length;

  int get jumlahBelumCatatan =>
      atlet.where((a) => a.punyaTarget && !a.punyaCatatan).length;

  int get jumlahSesuai => atlet
      .where((a) => a.punyaTarget && a.punyaCatatan && !a.diAtasBatas)
      .length;

  /// Atlet yang punya satu alasan untuk ditindaklanjuti, paling mendesak dulu.
  List<AtletRingkas> get perluPerhatian {
    final hasil = atlet.where((a) => a.catatanMasalah != null).toList()
      ..sort((a, b) {
        final beda = a.bobotMendesak.compareTo(b.bobotMendesak);
        if (beda != 0) return beda;
        return a.profil.nama.toLowerCase().compareTo(b.profil.nama.toLowerCase());
      });
    return hasil;
  }

  /// Semua atlet, diurutkan menurut nama supaya posisinya tidak berpindah saat
  /// angkanya berubah.
  List<AtletRingkas> get semuaTerurut {
    return [...atlet]..sort(
        (a, b) =>
            a.profil.nama.toLowerCase().compareTo(b.profil.nama.toLowerCase()),
      );
  }

  /// Membentuk ringkasan dari tiga koleksi mentah.
  ///
  /// Catatan sudah dikelompokkan per uid oleh pemanggil, karena `WeightLog`
  /// sengaja tidak menyimpan `uid` (di query biasa nilainya sudah pasti).
  /// Mengelompokkan di satu tempat jauh lebih murah daripada N query per
  /// atlet, dan aturan Firestore mengizinkannya untuk pengelola.
  factory AdminData.dari({
    required List<UserProfile> pengguna,
    required Map<String, ({double? batas, DateTime? tanggal})> target,
    required Map<String, List<WeightLog>> catatanPerUid,
    required DateTime hariIni,
  }) {
    // Hanya catatan milik atlet yang benar-benar terdaftar. Dokumen yatim
    // (uid tanpa profil — sisa uji manual) tidak ikut dihitung dan tidak
    // muncul sebagai "Atlet" tanpa nama di aktivitas terbaru.
    final uidTerdaftar = {for (final p in pengguna) p.uid};

    final batasTujuhHari = hariIni.subtract(const Duration(days: 6));
    var catatanTujuhHari = 0;
    catatanPerUid.forEach((uid, daftar) {
      if (!uidTerdaftar.contains(uid)) return;
      for (final log in daftar) {
        if (!log.tanggal.isBefore(batasTujuhHari)) catatanTujuhHari++;
      }
    });

    final atlet = <AtletRingkas>[];
    for (final profil in pengguna) {
      if (profil.adalahAdmin) continue;

      final miliknya = catatanPerUid[profil.uid] ?? const <WeightLog>[];
      WeightLog? terbaru;
      for (final log in miliknya) {
        if (terbaru == null || log.tanggal.isAfter(terbaru.tanggal)) {
          terbaru = log;
        }
      }

      final t = target[profil.uid];
      atlet.add(
        AtletRingkas(
          profil: profil,
          acuan: hariIni,
          jumlahCatatan: miliknya.length,
          beratTerakhir: terbaru?.berat,
          tanggalTerakhir: terbaru?.tanggal,
          batasBerat: t?.batas,
          tanggalTimbang: t?.tanggal,
        ),
      );
    }

    // Aktivitas terbaru lintas atlet. Nama diambil dari daftar pengguna yang
    // sudah dibaca — tidak ada pembacaan tambahan.
    final namaPerUid = {for (final p in pengguna) p.uid: p.nama};
    final semuaAktivitas = <Aktivitas>[];
    catatanPerUid.forEach((uid, daftar) {
      final nama = namaPerUid[uid];
      if (nama == null) return;
      for (final log in daftar) {
        semuaAktivitas.add(
          Aktivitas(uid: uid, namaAtlet: nama, berat: log.berat, tanggal: log.tanggal),
        );
      }
    });
    semuaAktivitas.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return AdminData(
      atlet: atlet,
      catatanTujuhHari: catatanTujuhHari,
      aktivitas: semuaAktivitas.take(5).toList(),
    );
  }
}

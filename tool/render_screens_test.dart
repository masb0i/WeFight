// Alat bantu (bukan bagian test suite): merender layar jadi PNG.
//
// Jalankan dari akar proyek:
//   flutter test --update-goldens tool/render_screens_test.dart
//
// Hasil masuk ke docs/screenshots/. File ini sengaja diletakkan di luar folder
// test/ supaya `flutter test` biasa tidak ikut membandingkan golden (rapuh
// antar mesin/font), tetapi tetap bisa dipanggil manual saat UI berubah.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:wefight/app/router.dart';
import 'package:wefight/app/theme.dart';
import 'package:wefight/core/constants/app_routes.dart';
import 'package:wefight/core/utils/date_format.dart';
import 'package:wefight/features/admin/models/admin_data.dart';
import 'package:wefight/features/admin/presentation/admin_providers.dart';
import 'package:wefight/features/auth/presentation/auth_providers.dart';
import 'package:wefight/features/kelas_berat/models/kelas_berat.dart';
import 'package:wefight/features/kelas_berat/presentation/kelas_berat_providers.dart';
import 'package:wefight/features/profile/models/user_profile.dart';
import 'package:wefight/features/profile/presentation/profile_providers.dart';
import 'package:wefight/features/target/models/target.dart';
import 'package:wefight/features/target/presentation/target_providers.dart';
import 'package:wefight/features/weight_log/data/weight_log_repository.dart';
import 'package:wefight/features/weight_log/models/weight_log.dart';
import 'package:wefight/features/weight_log/presentation/weight_log_providers.dart';

/// Catatan contoh untuk halaman detail atlet.
final _logsAtletContoh = <WeightLog>[
  WeightLog(
    id: 'a1',
    tanggal: AppDate.hariIni().subtract(const Duration(days: 3)),
    berat: 73.6,
    catatan: 'Timbang pagi',
  ),
  WeightLog(
    id: 'a2',
    tanggal: AppDate.hariIni().subtract(const Duration(days: 7)),
    berat: 74.3,
  ),
  WeightLog(
    id: 'a3',
    tanggal: AppDate.hariIni().subtract(const Duration(days: 14)),
    berat: 75.1,
    catatan: 'Latihan pagi',
  ),
];

/// Kelas berat contoh untuk tangkapan layar (D29).
const _kelasContoh = <KelasBerat>[
  KelasBerat(id: 'k1', nama: 'Flyweight', batasKg: 51, urutan: 0),
  KelasBerat(id: 'k2', nama: 'Bantamweight', batasKg: 54, urutan: 1),
  KelasBerat(id: 'k3', nama: 'Featherweight', batasKg: 57, urutan: 2),
  KelasBerat(id: 'k4', nama: 'Lightweight', batasKg: 61, urutan: 3),
  KelasBerat(id: 'k5', nama: 'Welterweight', batasKg: 67, urutan: 4),
  KelasBerat(id: 'k6', nama: 'Middleweight', batasKg: 72, urutan: 5),
];

/// Profil contoh untuk tangkapan layar halaman Login/Daftar/Profil.
const _profilAtlet = UserProfile(
  uid: 'uid-demo',
  nama: 'Fighter Demo',
  email: 'fighter@wefight.demo',
);

/// Profil pengelola — dipakai tangkapan layar panel admin (D28).
const _profilAdmin = UserProfile(
  uid: 'uid-admin',
  nama: 'Pelatih Demo',
  email: 'admin@wefight.demo',
  peran: Peran.admin,
);

/// Data dasbor pengelola: tiga atlet dengan keadaan berbeda supaya KPI,
/// daftar "perlu perhatian", dan tabel tidak tampak kosong.
AdminData _adminContoh() {
  final hariIni = AppDate.hariIni();
  return AdminData.dari(
    pengguna: const [
      UserProfile(
        uid: 'uid-demo',
        nama: 'Fighter Demo',
        email: 'fighter@wefight.demo',
      ),
      UserProfile(
        uid: 'uid-rival',
        nama: 'Rival Demo',
        email: 'rival@wefight.demo',
      ),
      UserProfile(
        uid: 'uid-sparring',
        nama: 'Sparring Partner',
        email: 'sparring@wefight.demo',
      ),
    ],
    target: {
      'uid-demo': (batas: 71.0, tanggal: hariIni.add(const Duration(days: 14))),
      'uid-sparring': (batas: 68.0, tanggal: hariIni.add(const Duration(days: 3))),
    },
    catatanPerUid: {
      'uid-demo': [
        WeightLog(tanggal: hariIni.subtract(const Duration(days: 3)), berat: 73.6),
        WeightLog(tanggal: hariIni.subtract(const Duration(days: 7)), berat: 74.3),
      ],
      'uid-sparring': [
        WeightLog(tanggal: hariIni, berat: 70.5),
        WeightLog(tanggal: hariIni.subtract(const Duration(days: 9)), berat: 70.9),
      ],
    },
    hariIni: hariIni,
  );
}

/// Target contoh supaya form terlihat terisi, bukan kosong.
final _targetContoh = Target(
  batasBerat: 71,
  // Relatif terhadap hari render, sama seperti `tool/seed_demo.dart`. Tanggal
  // tetap membuat hitung mundur basi setiap hari, dan tangkapan layar akan
  // bertabrakan dengan rekaman demo yang memakai data sungguhan.
  tanggalTimbang: AppDate.hariIni().add(const Duration(days: 14)),
);

/// Catatan contoh untuk layar Catat Berat mode ubah.
final _logContoh = WeightLog(
  id: 'demo-01',
  tanggal: DateTime(2026, 10, 29),
  berat: 73.6,
  catatan: 'Latihan pagi, badan terasa ringan.',
);

/// Lima catatan contoh — persis data demo sebelum rekaman menambah catatan
/// hari ini (tren turun 76,4 → 73,6 kg) supaya tangkapan layar Riwayat tidak
/// kosong dan angkanya sama dengan yang tampil di video.
///
/// Urutannya **terbaru lebih dulu**, meniru `orderBy('tanggal', descending)`.
List<WeightLog> _catatanContoh() {
  const pola = <({int mundur, double berat, String? catatan})>[
    (mundur: 3, berat: 73.6, catatan: 'Hampir di batas'),
    (mundur: 7, berat: 74.3, catatan: null),
    (mundur: 14, berat: 75.1, catatan: 'Latihan pagi'),
    (mundur: 21, berat: 75.8, catatan: null),
    (mundur: 28, berat: 76.4, catatan: 'Awal program'),
  ];
  final hariIni = AppDate.hariIni();

  return [
    for (var i = 0; i < pola.length; i++)
      WeightLog(
        id: 'demo-0$i',
        tanggal: hariIni.subtract(Duration(days: pola[i].mundur)),
        berat: pola[i].berat,
        catatan: pola[i].catatan,
      ),
  ];
}

/// Repository catatan palsu — alat render tidak boleh menyentuh Firestore.
class _LogPalsu implements WeightLogRepository {
  const _LogPalsu();

  @override
  Stream<List<WeightLog>> watchAll(String uid) =>
      Stream<List<WeightLog>>.value(const []);

  @override
  Future<WeightLog?> ambil(String id) async =>
      id == _logContoh.id ? _logContoh : null;

  @override
  Future<WeightLog?> cariTanggal(String uid, DateTime tanggal) async => null;

  @override
  Future<String> tambah(String uid, WeightLog log) async => 'baru';

  @override
  Future<void> ubah(String uid, WeightLog log) async {}

  @override
  Future<void> hapus(String id) async {}
}

Future<void> _loadFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    final loader = FontLoader('Plus Jakarta Sans');
    for (final name in const [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      loader.addFont(
        rootBundle.load('assets/fonts/PlusJakartaSans-$name.ttf'),
      );
    }
    await loader.load();

    // Ikon Material tidak tersedia di lingkungan test — muat dari SDK.
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root == null) return;
    final icons = File(
      '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    );
    if (!icons.existsSync()) return;

    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(ByteData.sublistView(icons.readAsBytesSync())),
      );
    await iconLoader.load();
  });
}

Future<void> _shoot(
  WidgetTester tester, {
  required Size size,
  required String route,
  required String file,
  Target? target,
  List<WeightLog>? logs,
  UserProfile? profil,
  AdminData? adminData,
  List<KelasBerat>? kelas,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;

  final router = buildAppRouter();
  await tester.pumpWidget(
    ProviderScope(
      // Key unik per layar: tanpa ini ProviderScope dipakai ulang antar
      // pengambilan gambar, sehingga data dari layar sebelumnya terbawa.
      key: ValueKey(file),
      overrides: [
        // Tanpa override, provider akan memanggil FirebaseAuth.instance.
        authStateProvider.overrideWith((ref) => Stream<User?>.value(null)),
        // Jumlah override harus tetap sama di setiap pemanggilan: ProviderScope
        // menolak daftar override yang panjangnya berubah antar rebuild.
        currentUidProvider.overrideWithValue('uid-demo'),
        targetProvider.overrideWith(
          (ref) => Stream<Target>.value(target ?? const Target()),
        ),
        weightLogRepositoryProvider.overrideWithValue(const _LogPalsu()),
        // Daftar Riwayat dibaca dari stream ini; tanpa override ia akan
        // memanggil Firestore.
        weightLogsProvider.overrideWith(
          (ref) => Stream<List<WeightLog>>.value(logs ?? const <WeightLog>[]),
        ),
        // Peran (D28). Tanpa override, provider membaca `users/{uid}` dari
        // Firestore yang tidak ada di lingkungan uji.
        profilProvider.overrideWith(
          (ref) => Stream<UserProfile?>.value(profil ?? _profilAtlet),
        ),
        adminDataProvider.overrideWith(
          (ref) async => adminData ?? _adminContoh(),
        ),
        kelasBeratProvider.overrideWith(
          (ref) => Stream<List<KelasBerat>>.value(kelas ?? _kelasContoh),
        ),
        // Halaman detail atlet membaca catatan milik atlet lain.
        weightLogsProviderFor.overrideWith(
          (ref, uid) => Stream<List<WeightLog>>.value(_logsAtletContoh),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        routerConfig: router,
      ),
    ),
  );
  router.go(route);
  await tester.pumpAndSettle();

  // Foto latar Login didekode secara asinkron. Di zona fake-async milik
  // flutter_test, golden terekam sebelum gambarnya siap — hasilnya tangkapan
  // layar yang hanya berisi gradasi, berbeda dari aplikasi sebenarnya.
  // Precaching di runAsync memaksa dekode selesai lebih dulu.
  if (route == AppRoutes.login) {
    final aset = size.width < 700
        ? 'assets/images/login_hero_mobile.webp'
        : 'assets/images/login_hero_desktop.webp';
    await tester.runAsync(() async {
      await precacheImage(AssetImage(aset), tester.element(find.byType(MaterialApp)));
    });
    await tester.pumpAndSettle();
  }

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../docs/screenshots/$file'),
  );
}

void main() {
  testWidgets('render layar', (tester) async {
    await _loadFonts(tester);

    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.splash,
      file: '01_splash_mobile.png',
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.login,
      file: '02_login_mobile.png',
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.register,
      file: '03_daftar_mobile.png',
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.dashboard,
      file: '04_dashboard_mobile.png',
      target: _targetContoh,
      logs: _catatanContoh(),
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.riwayat,
      file: '05_riwayat_mobile.png',
      logs: _catatanContoh(),
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.profil,
      file: '06_profil_mobile.png',
    );
    await _shoot(
      tester,
      size: const Size(820, 1000),
      route: AppRoutes.dashboard,
      file: '07_dashboard_tablet.png',
      target: _targetContoh,
      logs: _catatanContoh(),
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.dashboard,
      file: '08_dashboard_web.png',
      target: _targetContoh,
      logs: _catatanContoh(),
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.riwayat,
      file: '09_riwayat_web.png',
      logs: _catatanContoh(),
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.target,
      file: '10_target_mobile.png',
      target: _targetContoh,
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.target,
      file: '11_target_web.png',
      target: _targetContoh,
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.catatBerat,
      file: '12_catat_berat_mobile.png',
      target: _targetContoh,
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.editBeratPath(_logContoh.id),
      file: '13_catat_berat_web.png',
      target: _targetContoh,
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.riwayat,
      file: '14_riwayat_kosong_mobile.png',
      target: _targetContoh,
    );
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.dashboard,
      file: '15_dashboard_kosong_mobile.png',
    );
    // Login versi lebar: dua kolom, branding di kiri. Tidak ada di daftar
    // sebelumnya karena halaman ini dulu hanya satu kolom di semua ukuran.
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.login,
      file: '16_login_web.png',
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.register,
      file: '17_daftar_web.png',
    );

    // Panel pengelola (D28). Memakai profil admin, bukan atlet — kalau tidak,
    // AdminGate akan merender halaman "Akses ditolak".
    await _shoot(
      tester,
      size: const Size(390, 844),
      route: AppRoutes.admin,
      file: '18_admin_ringkasan_mobile.png',
      profil: _profilAdmin,
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.admin,
      file: '19_admin_ringkasan_web.png',
      profil: _profilAdmin,
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.adminAtlet,
      file: '20_admin_atlet_web.png',
      profil: _profilAdmin,
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.adminKelas,
      file: '21_admin_kelas_web.png',
      profil: _profilAdmin,
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.adminAtletDetailPath('uid-demo'),
      file: '22_admin_atlet_detail_web.png',
      profil: _profilAdmin,
    );
    await _shoot(
      tester,
      size: const Size(1440, 900),
      route: AppRoutes.profil,
      file: '23_profil_pengelola_web.png',
      profil: _profilAdmin,
    );
  });
}

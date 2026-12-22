/// Seluruh teks yang tampil ke pengguna.
///
/// Aturan: jangan menulis teks Indonesia langsung di widget — ambil dari sini
/// supaya konsisten dengan nama halaman di `docs/PLAN.md` §1.1.
abstract final class AppStrings {
  static const appName = 'WeFight';
  static const appTagline = 'Weight for Fight Tracker';

  // Navigasi utama — urutan dan nama tidak boleh berubah.
  static const navDashboard = 'Dashboard';
  static const navRiwayat = 'Riwayat Berat';
  static const navProfil = 'Profil';

  // Judul halaman (harus sama dengan nama halaman final).
  static const halamanLogin = 'Login';
  static const halamanDaftar = 'Daftar';
  static const halamanDashboard = 'Dashboard';
  static const halamanTarget = 'Target Timbang';
  static const halamanCatatBerat = 'Catat Berat';
  static const halamanRiwayat = 'Riwayat Berat';
  static const halamanProfil = 'Profil';

  // Aksi umum.
  static const simpan = 'Simpan';
  static const batal = 'Batal';
  static const hapus = 'Hapus';
  static const ubah = 'Ubah';
  static const kembali = 'Kembali';
  static const keluar = 'Keluar';
  static const lihatSemua = 'Lihat Semua';
  static const catatBerat = 'Catat Berat';

  // Autentikasi.
  static const masuk = 'Masuk';
  static const namaLengkap = 'Nama Lengkap';
  static const email = 'Email';
  static const kataSandi = 'Kata Sandi';
  static const ulangiKataSandi = 'Ulangi Kata Sandi';
  static const loginSubtitle = 'Masuk ke akun WeFight kamu.';

  // Halaman Login (H1) — teks khusus tata letak baru.
  static const selamatDatang = 'Selamat Datang';

  // Halaman Daftar (H2) — judul kartu. Tombol simpannya tetap "Daftar".
  static const buatAkun = 'Buat Akun';
  static const loginTagline =
      'Pantau berat badanmu, menuju hari timbang pertandingan Muay Thai.';
  static const lihatSandi = 'Lihat kata sandi';
  static const sembunyikanSandi = 'Sembunyikan kata sandi';
  static const fiturLacak = 'Lacak Berat';
  static const fiturTarget = 'Pantau Target';
  static const fiturTren = 'Lihat Tren';
  static const registerSubtitle =
      'Satu akun untuk mencatat berat dan target timbangmu.';
  static const belumPunyaAkun = 'Belum punya akun?';
  static const sudahPunyaAkun = 'Sudah punya akun?';
  static const lupaKataSandi = 'Lupa kata sandi?';

  // Lupa kata sandi (K8 — Should).
  static const resetJudul = 'Atur ulang kata sandi';
  static const resetKirim = 'Kirim tautan';
  static const resetMengirim = 'Mengirim…';
  static const resetTerkirim = 'Tautan atur ulang terkirim. Periksa emailmu.';
  static const resetEmailBelumTerdaftar = 'Email belum terdaftar.';
  static String resetPesan(String email) =>
      'Tautan untuk mengatur ulang kata sandi akan dikirim ke $email. '
      'Periksa kotak masuk dan folder spam.';

  // Validasi form.
  static const validasiNamaKosong = 'Nama wajib diisi.';
  static const validasiEmailKosong = 'Email wajib diisi.';
  static const validasiEmailFormat = 'Format email tidak valid.';
  static const validasiSandiKosong = 'Kata sandi wajib diisi.';
  static const validasiSandiPendek = 'Kata sandi minimal 6 karakter.';
  static const validasiSandiBeda = 'Kata sandi tidak sama.';
  static const validasiBeratKosong = 'Berat wajib diisi.';
  static const validasiBeratAngka = 'Berat harus berupa angka.';
  static const validasiBeratRentang = 'Berat harus antara 30 dan 200 kg.';

  // Pesan status (SnackBar) setelah tombol Kirim — modul Minggu 7.
  static const periksaIsian = 'Periksa kembali isian yang ditandai merah.';
  static const loginBerhasil = 'Berhasil masuk.';
  static const daftarBerhasil = 'Akun berhasil dibuat.';

  // Pesan galat autentikasi.
  static const authEmailSalah = 'Email atau kata sandi salah.';
  static const authEmailTerdaftar = 'Email sudah terdaftar. Silakan masuk.';
  static const authSandiLemah = 'Kata sandi terlalu lemah (minimal 6 karakter).';
  static const authJaringan = 'Tidak ada koneksi internet. Coba lagi.';
  static const authTerlaluBanyak = 'Terlalu banyak percobaan. Tunggu sebentar.';
  static const authUmum = 'Terjadi kesalahan. Coba lagi.';
  static const authResetTerkirim = 'Tautan atur ulang dikirim ke emailmu.';

  // Profil.
  static const keluarJudul = 'Keluar dari akun?';
  static const keluarPesan =
      'Kamu perlu masuk lagi untuk melihat catatan beratmu.';
  static const profilFighter = 'Fighter in Progress';
  static const pengaturanTarget = 'Pengaturan Target';
  static const riwayatMenu = 'Riwayat Berat';

  // Peran pengguna (D28).
  static const peranAtlet = 'Atlet';
  static const peranAdmin = 'Pengelola';
  static const profilPengelola = 'Pengelola WeFight';
  static const panelPengelola = 'Panel Pengelola';
  static const ubahNama = 'Ubah Nama';
  static const namaDiperbarui = 'Nama diperbarui.';
  static const namaGagal =
      'Gagal mengubah nama. Periksa koneksi lalu coba lagi.';
  static const panelPengelolaPesan =
      'Melihat seluruh atlet dan memantau kesiapan hari timbang.';

  // Panel Pengelola (H8).
  static const navRingkasan = 'Ringkasan';
  static const navAtlet = 'Atlet';
  static const adminRingkasanJudul = 'Ringkasan';
  static const adminAtletJudul = 'Data Atlet';
  static const adminRingkasanSubjudul =
      'Keadaan seluruh atlet, dihitung dari catatan yang mereka tulis sendiri.';
  static const adminKpiTotalAtlet = 'Total Atlet';
  static const adminKpiPunyaTarget = 'Punya Target';
  static const adminKpiDiAtasBatas = 'Di Atas Batas';
  static const adminKpiCatatanPekan = 'Catatan 7 Hari';
  static const adminPerluPerhatian = 'Perlu Perhatian';
  static const adminDistribusiJudul = 'Sebaran Status Atlet';
  static const adminStatusDiAtasBatas = 'Di atas batas';
  static const adminStatusSesuai = 'Sesuai target';
  static const adminStatusBelumCatatan = 'Belum ada catatan';
  static const adminStatusBelumTarget = 'Belum ada target';
  static const adminAktivitasJudul = 'Aktivitas Terbaru';
  static const adminBelumAdaAktivitas = 'Belum ada catatan berat dari atlet mana pun.';
  static const adminSemuaAman =
      'Semua atlet sudah punya target dan catatan terbaru.';
  static const adminBelumAdaAtlet =
      'Belum ada atlet yang mendaftar. Ajak atlet membuat akun lebih dulu.';
  static const adminMuatUlang = 'Muat ulang';
  static const adminDimuatPada = 'Dimuat';
  static const adminTidakAdaData = 'Belum ada data';
  static const adminBeratTerakhir = 'Berat terakhir';
  static const adminSelisih = 'Selisih ke batas';
  static const adminSisaHari = 'Sisa hari';
  static const adminJumlahCatatan = 'Catatan';
  static const adminAksesDitolakJudul = 'Akses ditolak';
  static const adminAksesDitolakPesan =
      'Halaman ini hanya untuk pengelola. Akun kamu berperan atlet.';
  static const adminKeDashboard = 'Ke Dashboard';

  // Data Atlet: pencarian, filter, detail.
  static const adminCariAtlet = 'Cari nama atau email';
  static const adminFilterSemua = 'Semua';
  static const adminFilterDiAtasBatas = 'Di atas batas';
  static const adminFilterSesuai = 'Sesuai target';
  static const adminFilterBelumTarget = 'Belum ada target';
  static const adminFilterKosong =
      'Tidak ada atlet yang cocok dengan pencarian atau filter ini.';
  static const adminDetailJudul = 'Detail Atlet';
  static const adminTargetAtlet = 'Target Timbang';
  static const adminBelumAdaTargetAtlet =
      'Atlet ini belum menetapkan target timbang.';
  static const adminRiwayatCatatan = 'Riwayat Catatan';
  static const adminBelumAdaCatatan = 'Atlet ini belum pernah mencatat berat.';
  static const adminAtletTidakDitemukan = 'Atlet tidak ditemukan.';

  // Panel Pengelola — Kelas Berat (D29).
  static const navKelas = 'Kelas';
  static const adminKelasJudul = 'Kelas Berat';
  static const adminKelasSubjudul =
      'Daftar kelas berat yang bisa dipakai atlet sebagai isian cepat di halaman Target Timbang.';
  static const adminKelasTambah = 'Tambah kelas';
  static const ubahKelas = 'Ubah Kelas';
  static const adminKelasKosongJudul = 'Belum ada kelas berat';
  static const adminKelasKosongPesan =
      'Tambahkan kelas berat supaya atlet bisa mengisi batas berat tanpa mengetik ulang.';
  static const adminKelasHapusJudul = 'Hapus kelas ini?';
  static const adminKelasHapusPesan =
      'Atlet yang sudah memakai kelas ini tetap memakai batas berat yang tersimpan di targetnya.';
  static const adminKelasTersimpan = 'Kelas berat tersimpan.';
  static const adminKelasTerhapus = 'Kelas berat dihapus.';
  static const adminKelasGagal = 'Gagal menyimpan kelas berat. Periksa koneksi lalu coba lagi.';
  static const labelNamaKelas = 'Nama Kelas';
  static const labelBatasKelas = 'Batas Berat (kg)';
  static const hintNamaKelas = 'Contoh: Flyweight';
  static const validasiNamaKelasKosong = 'Nama kelas wajib diisi.';
  static const validasiNamaKelasPanjang = 'Nama kelas maksimal 30 huruf.';
  static const validasiNamaKelasGanda = 'Nama kelas itu sudah ada.';
  static const adminKelasBelumDipakai = 'belum dipakai atlet';
  static String adminKelasDipakai(int n) => '$n atlet memakai kelas ini';
  static const validasiBatasKelasKosong = 'Batas berat wajib diisi.';
  static const targetKelasLabel = 'Kelas Berat (opsional)';
  static const targetKelasHelper =
      'Pilih kelas untuk mengisi batas berat di bawah. Kolomnya tetap bisa diubah.';
  static const targetKelasKosong = '— tanpa kelas —';

  // Splash.
  static const splashQuote = 'Latih diri, capai berat ideal.';

  // Target Timbang.
  static const targetSubtitle =
      'Atur batas berat dan hari timbang. Keduanya boleh dikosongkan.';
  static const labelBatasBerat = 'Batas Berat (kg)';
  static const labelTanggalTimbang = 'Tanggal Timbang';
  static const targetBantuanBatas = 'Boleh dikosongkan. Contoh: 71 atau 71,5';
  static const targetBantuanTanggal = 'Boleh dikosongkan.';
  static const pilihTanggal = 'Pilih tanggal';
  static const hapusTanggal = 'Hapus tanggal';
  static const targetInfoKosong =
      'Tanpa target, Dashboard hanya menampilkan berat terakhir tanpa selisih '
      'dan hitung mundur.';
  static const targetTersimpan = 'Target timbang tersimpan.';
  static const simpanGagal = 'Gagal menyimpan. Periksa koneksi lalu coba lagi.';

  // Catat Berat.
  static const catatSubtitleTambah =
      'Satu catatan per tanggal. Kalau tanggal itu sudah ada, kamu bisa '
      'mengubah catatannya.';
  static const catatSubtitleEdit = 'Mengubah catatan yang sudah tersimpan.';
  static const labelBeratBadan = 'Berat Badan (kg)';
  static const bantuanBerat = 'Antara 30 dan 200 kg. Contoh: 73,6';
  static const labelCatatan = 'Catatan (opsional)';
  static const hintCatatan = 'Misalnya: timbang pagi sebelum latihan';
  static const duplikatJudul = 'Tanggal ini sudah ada catatannya';
  static const ubahCatatan = 'Ubah Catatan';
  static const catatanTersimpan = 'Catatan berat tersimpan.';
  static const catatanDiperbarui = 'Catatan berat diperbarui.';
  static const catatanTidakDitemukan = 'Catatan tidak ditemukan.';
  static const tanggalDipakaiLain =
      'Sudah ada catatan lain pada tanggal itu. Pilih tanggal lain.';

  /// Pesan dialog saat tanggal yang dipilih sudah punya catatan.
  static String duplikatPesan(String berat, String tanggal) =>
      'Sudah ada catatan $berat kg pada $tanggal. '
      'Ubah catatan itu, atau pilih tanggal lain.';

  // Dashboard.
  static const sapaan = 'Halo, Fighter!';
  static const sapaanSub = 'Ayo catat progresmu hari ini.';

  /// Sapaan dengan nama depan. Jatuh ke [sapaan] bila nama kosong supaya
  /// tidak pernah muncul "Halo, !".
  static String sapaanNama(String nama) {
    final depan = nama.trim().split(' ').first;
    return depan.isEmpty ? sapaan : 'Halo, $depan!';
  }
  static const labelBeratSaatIni = 'Berat Badan Saat Ini';
  static const labelTargetBerat = 'Target Berat';
  static const satuanKg = 'kg';
  static const nilaiKosong = '—';
  static const heroBelumAdaCatatan = 'Belum ada catatan';
  static const heroBelumAdaTarget = 'Batas berat belum diatur';

  static const dashboardKosongJudul = 'Belum ada catatan berat';
  static const dashboardKosongPesan =
      'Catatan pertamamu akan muncul di sini setelah kamu menimbang.';
  static const aturTarget = 'Atur Target Timbang';

  /// Dashboard saat data gagal diambil (D25).
  ///
  /// Dibedakan dari keadaan kosong: "Belum ada catatan" berarti benar-benar
  /// tidak ada data, sedangkan ini berarti datanya tidak berhasil diambil.
  static const dashboardGagal = 'Gagal memuat data.';
  static const dashboardGagalPesan =
      'Data Dashboard tidak bisa diambil. Periksa koneksi internet lalu coba '
      'lagi.';
  static const heroGagalMuat = 'Data belum bisa dimuat';

  // Dashboard — selisih & hitung mundur (PLAN §3 poin 4–5).
  static const selisihTepat = 'Tepat di batas';
  static String selisihAtas(String nilai) => '$nilai kg di atas batas';
  static String selisihBawah(String nilai) => '$nilai kg di bawah batas';

  static const hitungMundurHariIni = 'Hari ini hari timbang';
  static String hitungMundurLewat(int hari) =>
      'Hari timbang terlewat $hari hari';
  static String hitungMundurLagi(int hari) => '$hari hari lagi';

  static const labelHariTimbang = 'Hari Timbang';
  static const belumAdaTargetJudul = 'Belum ada target berat';
  static const belumAdaTargetPesan =
      'Atur batas berat dan hari timbang supaya selisih serta hitung mundur '
      'bisa ditampilkan di sini.';

  // Perubahan antar catatan (kolom "Perubahan" di Riwayat, UI_SPEC §7).
  static const perubahanTetap = 'Tetap';
  static String perubahanNaik(String nilai) => '+$nilai kg';
  static String perubahanTurun(String nilai) => '-$nilai kg';

  // Grafik tren (M13).
  static const grafikJudul = 'Grafik Berat Badan';
  static const grafikSubtitle = 'Dari catatan terlama sampai yang terbaru.';
  static const grafikBelumCukup = 'Data belum cukup';
  static const grafikBelumCukupPesan =
      'Grafik muncul setelah ada minimal 2 catatan berat.';
  static String grafikJumlah(int jumlah) => '$jumlah titik';
  static String grafikGarisTarget(String nilai) => 'Batas $nilai kg';
  static const grafikTanpaTarget =
      'Atur batas berat untuk menampilkan garis target.';

  // Riwayat.
  static const riwayatKosongJudul = 'Belum ada catatan berat';
  static const riwayatKosongPesan =
      'Catatan pertamamu akan muncul di sini setelah kamu menimbang.';
  static const riwayatSubtitle = 'Semua catatan beratmu, yang terbaru di atas.';
  static const riwayatTapHint = 'Ketuk catatan untuk mengubahnya.';

  /// Jumlah catatan, misalnya "6 catatan".
  static String riwayatJumlah(int jumlah) =>
      jumlah == 1 ? '1 catatan' : '$jumlah catatan';

  static const hapusCatatanJudul = 'Hapus catatan ini?';
  static const hapusCatatanTooltip = 'Hapus catatan';
  static const catatanDihapus = 'Catatan berat dihapus.';
  static const hapusGagal = 'Gagal menghapus. Periksa koneksi lalu coba lagi.';
  static const muatGagal = 'Gagal memuat catatan. Periksa koneksi.';
  static const muatGagalPesan =
      'Daftar catatan tidak bisa diambil. Periksa koneksi internet lalu coba '
      'lagi.';
  static const coba = 'Coba lagi';

  /// Pesan dialog konfirmasi hapus.
  static String hapusCatatanPesan(String berat, String tanggal) =>
      'Catatan $berat kg pada $tanggal akan dihapus permanen. '
      'Tindakan ini tidak bisa dibatalkan.';

  // Profil.
  static const profilBelumAda = 'Info akun dan pengaturan akan tampil di sini.';

  // Placeholder saat pengembangan.
  static const placeholderBelumDibangun = 'Halaman ini belum dibangun.';
}

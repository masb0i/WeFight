# WeFight — Weight for Fight Tracker

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase_Auth_%2B_Firestore-FFCA28?logo=firebase&logoColor=black)
![Tests](https://img.shields.io/badge/tests-151_lulus-2E7D32)
![Status](https://img.shields.io/badge/status-selesai-59171B)

Aplikasi mobile dan web untuk memantau berat badan menuju hari timbang pertandingan
Muay Thai. Pengguna mencatat berat harian, mengatur batas berat kelas dan tanggal
timbang, lalu melihat selisih berat serta hitung mundur ke hari timbang dalam satu
layar.

**[Buka aplikasi →](https://wefight-38409.web.app)** · **[Tonton video presentasi (6 menit) →](https://youtu.be/NtJpNHbeBxg)**

Akun demo: `fighter@wefight.demo` / `wefight123`

Proyek individu mata kuliah **Mobile and Web Application Development**
(Sistem Informasi, semester ganjil 2026/2027).

---

## Daftar isi

- [Tentang proyek](#tentang-proyek)
- [Fitur](#fitur)
- [Peran pengguna](#peran-pengguna)
- [Tangkapan layar](#tangkapan-layar)
- [Cara menjalankan](#cara-menjalankan)
- [Arsitektur](#arsitektur)
- [Pengujian](#pengujian)
- [Keamanan data](#keamanan-data)
- [Teknologi](#teknologi)
- [Dokumen](#dokumen)
- [Catatan](#catatan)

---

## Tentang proyek

Berat badan biasanya dicatat di aplikasi catatan biasa: tidak ada hitung mundur ke
hari timbang dan tidak ada selisih ke batas berat. Akibatnya pengguna baru sadar
beratnya masih jauh dari batas ketika waktu sudah mepet. WeFight menampilkan tiga
angka itu sekaligus — berat terakhir, selisih ke batas, dan sisa hari.

| | |
|---|---|
| Nama | Rasyiditya Inoriboeing Santosa |
| NIM | 23.01.55.0013 |
| Kelas | A1 / A2DLC |
| Nama project Flutter | `wefight` |
| Aplikasi online | https://wefight-38409.web.app |
| Cadangan | https://wefight-38409.firebaseapp.com |
| Repository | https://github.com/masb0i/WeFight |
| Video presentasi (UTS) | https://youtu.be/NtJpNHbeBxg |
| Desain Figma (wireframe Minggu 4) | https://www.figma.com/design/je3J8Dtm45YIgMLQylv0CP/ |

## Fitur

Disusun menurut prioritas MoSCoW yang ditetapkan pada Minggu 2.

| Prioritas | Fitur |
|---|---|
| **Must** | Login · Dashboard (berat terakhir, selisih, hitung mundur, grafik tren) · Target Timbang · Catat Berat · Riwayat Berat |
| **Should** | Daftar akun · Profil + Keluar · lupa kata sandi · filter riwayat |
| **Won't now** | multi-target/pertandingan · notifikasi · ekspor data · lebih dari satu catatan per hari · saran kesehatan apa pun |

Aplikasi **hanya menampilkan data** — tidak memberi saran diet, rehidrasi, atau
*water cut*.

**Status:** seluruh fitur Must dan Should selesai, kecuali **filter riwayat**
(satu-satunya butir yang belum dikerjakan). Lupa kata sandi sudah berfungsi dan
diverifikasi dengan email sungguhan.

## Peran pengguna

Ada dua peran, disimpan pada `users/{uid}.peran`. Dokumen lama yang belum punya
field ini dibaca sebagai `atlet` — tidak perlu migrasi data.

| Peran | Antarmuka | Yang bisa dilakukan |
|---|---|---|
| **Atlet** (`atlet`) | Menu Dashboard · Riwayat · Profil | Mencatat berat, mengatur target timbang, melihat tren dan riwayatnya sendiri |
| **Pengelola** (`admin`) | Menu Ringkasan · Atlet · Kelas · Profil — langsung terbuka setelah masuk, atau lewat Profil → Panel Pengelola | Ringkasan (4 KPI, sebaran status, perlu perhatian, aktivitas terbaru) · Data Atlet (cari, saring, detail read-only dengan grafik) · Kelas Berat (CRUD) · Profil (ubah nama, keluar) |

Pengelola **hanya membaca** data atlet. Menulis catatan atau target tetap milik
atlet masing-masing — dasbor pengelola adalah laporan, bukan alat pengawasan
yang bisa mengubah data orang.

Setelah masuk, **pengelola langsung mendarat di panel** — bukan di Dashboard atlet
yang kosong. Atlet tetap mendarat di Dashboard. Penentunya ada di `BerandaGate`
(`lib/app/beranda_gate.dart`), bukan di `redirect` router, karena peran baru
diketahui setelah dokumen `users/{uid}` dibaca.

### Detail atlet

Dari Data Atlet, mengetuk satu baris membuka `/admin/atlet/{uid}`: identitas,
target, grafik tren berat, dan riwayat catatan — semuanya **read-only**.
Pengelola tidak punya tombol ubah atau hapus di sana.

### Kelas berat

Satu-satunya data yang boleh ditulis pengelola adalah **kelas berat**
(`kelasBerat/{id}`: nama, batas kg, urutan). Fungsinya isian cepat: di halaman
Target Timbang atlet memilih kelas, lalu kolom batas berat terisi otomatis —
dan tetap bisa diubah manual.

Nilainya **disalin** ke `targets/{uid}.batasBerat`, bukan dirujuk. Jadi
mengubah atau menghapus kelas tidak diam-diam mengubah target atlet yang sudah
menetapkannya.

Isi kelas standar (9 kelas, Flyweight–Heavyweight) dengan:

```bash
dart run tool/seed_kelas.dart    # menulis sebagai pelatih@wefight.demo (harus admin)
```

### Mengaktifkan akun pengelola

Aplikasi **tidak bisa** menaikkan peran siapa pun, dan itu disengaja: aturan
Firestore menolak setiap penulisan yang mengubah `peran`. Satu-satunya jalan
adalah lewat Firebase Console:

1. Daftar akun baru lewat halaman **Daftar** (perannya selalu `atlet`), atau
   pakai `pelatih@wefight.demo` yang dibuat otomatis oleh `tool/cek_isolasi.dart`.
2. Firebase Console → **Cloud Firestore** → koleksi `users` → dokumen `{uid}`
   akun itu → ubah `peran` dari `atlet` menjadi `admin`.
3. Masuk ulang di aplikasi. Menu **Panel Pengelola** muncul di halaman Profil,
   dan membuka `/admin` menampilkan dasbor pengelola.

Kalau akun atlet membuka `/admin` langsung, yang muncul adalah halaman
**Akses ditolak** — bukan dasbor kosong.

## Tangkapan layar

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/02_login_mobile.png" width="200" alt="Login"><br><sub><b>Login</b></sub></td>
    <td align="center"><img src="docs/screenshots/04_dashboard_mobile.png" width="200" alt="Dashboard"><br><sub><b>Dashboard</b></sub></td>
    <td align="center"><img src="docs/screenshots/05_riwayat_mobile.png" width="200" alt="Riwayat Berat"><br><sub><b>Riwayat Berat</b></sub></td>
    <td align="center"><img src="docs/screenshots/06_profil_mobile.png" width="200" alt="Profil"><br><sub><b>Profil</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/12_catat_berat_mobile.png" width="200" alt="Catat Berat"><br><sub><b>Catat Berat</b></sub></td>
    <td align="center"><img src="docs/screenshots/10_target_mobile.png" width="200" alt="Target Timbang"><br><sub><b>Target Timbang</b></sub></td>
    <td align="center"><img src="docs/screenshots/15_dashboard_kosong_mobile.png" width="200" alt="Dashboard kosong"><br><sub><b>Dashboard — belum ada data</b></sub></td>
    <td align="center"><img src="docs/screenshots/14_riwayat_kosong_mobile.png" width="200" alt="Riwayat kosong"><br><sub><b>Riwayat — kosong</b></sub></td>
  </tr>
</table>

Dashboard menghitung sendiri dari data yang ada: berat terakhir dari catatan
terbaru, selisih terhadap batas berat (`2,6 kg di atas batas` / `Tepat di batas` /
`1 kg di bawah batas`), dan hitung mundur hari timbang (`14 hari lagi` /
`Hari ini hari timbang` / `Hari timbang terlewat 3 hari`). Saat belum ada data,
angka tampil `—` dan tidak ada angka yang dikarang.

Grafik tren (`fl_chart`) hanya muncul setelah ada 2 catatan; dengan 0 atau 1
catatan, kartunya menampilkan "Data belum cukup". Garis putus-putus adalah batas
berat. Setiap halaman punya keadaan kosong yang menjelaskan dan mengarahkan,
bukan layar kosong.

Form Catat Berat: tanggal terisi hari ini, berat 30–200 kg, catatan opsional.
Kalau tanggal itu sudah punya catatan, aplikasi menawarkan **mengubah** catatan
lama — tidak pernah membuat duplikat. Form Target Timbang boleh disimpan kosong:
itu berarti menghapus target, bukan menghasilkan galat.

### Versi web

Halaman Login dan Daftar memakai dua kolom: branding di kiri, kartu form di kanan.

![Login versi web](docs/screenshots/16_login_web.png)

![Daftar versi web](docs/screenshots/17_daftar_web.png)

![Dashboard versi web](docs/screenshots/08_dashboard_web.png)

Panel pengelola — ringkasan dan daftar atlet:

![Panel pengelola versi web](docs/screenshots/19_admin_ringkasan_web.png)

![Data atlet versi web](docs/screenshots/20_admin_atlet_web.png)

![Kelas berat versi web](docs/screenshots/21_admin_kelas_web.png)

![Detail atlet versi web](docs/screenshots/22_admin_atlet_detail_web.png)

![Profil pengelola versi web](docs/screenshots/23_profil_pengelola_web.png)

| Lebar | Navigasi | Dashboard | Aksi "Catat Berat" |
|---|---|---|---|
| < 600 px | Bottom nav 3 destinasi | Satu kolom | FAB melayang di tengah, di atas bar + tombol di konten |
| 600–1023 px | Sidebar ringkas (ikon) | Satu kolom, maks 720 px | Tombol di konten |
| ≥ 1024 px | Sidebar 240 px + label | **Dua kolom** (3 : 2) | Tombol di konten (Dashboard), kanan atas header (Riwayat) |

Isi menu, urutan, label aksi, palet, dan pesan kosong tidak berubah antar
breakpoint. Diuji otomatis pada 360 / 768 / 1440 px (`test/widget_test.dart`, grup
`Responsif`).

Tangkapan layar dibuat otomatis dari pohon widget aplikasi (bukan hasil foto
layar), sehingga selalu sesuai kode terakhir:

```bash
flutter test --update-goldens tool/render_screens_test.dart
```

Hasilnya tersimpan di `docs/screenshots/` (15 gambar: mobile, tablet, web). Foto
layar manual — bukan hasil render — disimpan terpisah di `docs/bukti/`, mis.
[`p6-flutter-run-chrome.png`](docs/bukti/p6-flutter-run-chrome.png) sebagai bukti
aplikasi berjalan lewat `flutter run -d chrome`.

## Cara menjalankan

Versi online tidak perlu instalasi apa pun: buka
**https://wefight-38409.web.app** lalu masuk dengan akun demo.

Menjalankan sendiri:

```bash
git clone https://github.com/masb0i/WeFight.git
cd WeFight
flutter pub get
flutter run -d chrome        # versi web
flutter run                  # emulator/perangkat Android
```

Pemeriksaan kualitas:

```bash
flutter analyze
flutter test                     # 151 test
flutter build web                # build produksi
firebase deploy --only hosting   # unggah build/web ke Hosting
```

Tidak ada langkah Firebase tambahan yang wajib: aturan keamanan sudah terpasang
dan query aplikasi tidak memerlukan indeks komposit. Kalau Dashboard atau Riwayat
menampilkan **"Gagal memuat data"**, itu berarti datanya tidak berhasil diambil
(bukan berarti catatannya kosong) — tekan **"Coba lagi"**, lalu pastikan perangkat
terhubung internet serta `firestore.rules` sudah ter-deploy.

### Akun demo

Data simulasi diisi dengan skrip, bukan diketik manual:

```bash
dart run tool/seed_demo.dart              # tulis/perbarui data demo
dart run tool/seed_demo.dart --bersihkan  # + hapus catatan di luar data demo
dart run tool/cek_isolasi.dart            # buktikan data terisolasi per akun
```

| Akun | Email | Kata sandi | Isi |
|---|---|---|---|
| Demo | `fighter@wefight.demo` | `wefight123` | Target 71 kg, hari timbang 14 hari ke depan, 6 catatan 76,4 → 73,6 kg |
| Pembanding | `rival@wefight.demo` | `wefight123` | Kosong — untuk membuktikan data terisolasi |

Skrip ini idempoten — menjalankannya dua kali menimpa data yang sama, bukan
menduplikasi. Jalankan `--bersihkan` sebelum demo kalau sebelumnya sudah mencoba
menambah catatan lewat aplikasi: catatan uji coba bisa bertanggal sama dengan data
demo sehingga Riwayat tampak dobel dan Dashboard memilih angka lain.

## Arsitektur

```mermaid
flowchart LR
  subgraph TAMPILAN["Lapisan tampilan"]
    PAGES["lib/pages<br/>7 halaman + splash"]
    WIDGET["core/widgets<br/>AppCard · PrimaryButton<br/>EmptyState · AppScaffold"]
  end
  subgraph STATE["State"]
    PROV["Riverpod providers<br/>lib/features/*/presentation"]
  end
  subgraph DATA["Lapisan data"]
    REPO["repository<br/>lib/features/*/data"]
    MODEL["model<br/>lib/features/*/models"]
  end
  PAGES --> PROV
  WIDGET --> PAGES
  PROV --> REPO
  REPO --> MODEL
  REPO --> FIRESTORE[("Cloud Firestore")]
  REPO --> AUTH[("Firebase Auth")]
  RULES["firestore.rules<br/>hanya dokumen milik uid sendiri"] -.- FIRESTORE
```

Halaman **tidak berisi query Firestore**; seluruh akses data melewati repository.
Lapisan data dipisah per fitur (`models/`, `data/`, `presentation/`) supaya kode
database tidak tercampur dengan kode tampilan.

```
lib/
  main.dart                 # bootstrap Firebase + ProviderScope
  app/                      # MaterialApp.router, router (guard login), tema
  core/
    constants/              # warna, gradient, jarak, teks, route, nama menu
    utils/                  # date_format, angka, weight_math, validators
    widgets/                # AppScaffold, AppCard, PrimaryButton, EmptyState, ...
  pages/                    # SATU FILE PER HALAMAN (H1–H7)
    splash_page.dart        #   Splash
    login_page.dart         #   H1 Login
    daftar_page.dart        #   H2 Daftar
    dashboard_page.dart     #   H3 Dashboard
    target_timbang_page.dart#   H4 Target Timbang
    catat_berat_page.dart   #   H5 Catat Berat
    riwayat_berat_page.dart #   H6 Riwayat Berat
    profil_page.dart        #   H7 Profil
  features/                 # data, model, dan provider per fitur
    auth/  target/  weight_log/  dashboard/  profile/
tool/
  render_screens_test.dart  # render layar jadi PNG
  seed_demo.dart            # isi data simulasi (REST)
  cek_isolasi.dart          # buktikan data terisolasi per akun
docs/                       # rencana, spesifikasi UI, panduan, screenshot
```

## Pengujian

**151 test**, semuanya lulus tanpa Firebase (Auth dan Firestore diganti fake):

| Berkas | Isi |
|---|---|
| `test/widget_test.dart` | 83 widget test: kerangka & guard login, validasi form autentikasi, lupa kata sandi (K8), Target Timbang, Catat Berat (termasuk aturan satu catatan per tanggal dan mode ubah), Riwayat Berat, ringkasan Dashboard, grafik tren, keadaan galat, geometri navigasi bawah, responsif 360/768/1440 px |
| `test/validators_test.dart` | 21 unit test `Validators` — batas 30 dan 200 kg diuji **inklusif**, koma desimal, dan target yang boleh kosong |
| `test/weight_math_test.dart` | 19 unit test `WeightMath` — selisih 0/positif/negatif, pembulatan satu desimal, sisa hari 0 dan negatif |
| `test/weight_log_test.dart` | 8 unit test `urutkanTerbaruDulu` — urutan tanggal terbaru dulu, tanggal sama, daftar masukan tidak berubah, hasil tidak bisa diubah pemanggil |
| `test/models_test.dart` | 20 unit test model `Target`/`WeightLog`/`UserProfile` — pembacaan peta Firestore, data rusak menjadi null, dan penulisan `uid` |

Logika yang bisa salah tanpa terlihat di layar (aritmetika selisih, hitung mundur,
validasi rentang) diuji sebagai fungsi murni lebih dulu, baru ditempel ke widget.
Tampilan yang tidak bisa dijamin test — label terpotong, tombol melebar, teks
bertumpuk — ditangkap lewat render golden.

Selain test otomatis, [`docs/UJI_FORM.md`](docs/UJI_FORM.md) mencatat **32 kasus uji
form** beserta hasil yang diharapkan dan hasil nyatanya: 24 dibuktikan test, 8
dicoba manual (login/daftar sungguhan, kalender, menghapus tanggal, membuka id yang
sudah dihapus). Seluruhnya berstatus sesuai. Ditambah **7 kasus otomatis lupa kata
sandi (K8)** di §7, yang juga sudah diverifikasi manual dengan email sungguhan —
tautannya benar-benar sampai ke kotak masuk.

## Keamanan data

Setiap pengguna hanya bisa membaca dan menulis dokumennya sendiri, dengan satu
pengecualian yang disengaja: **pengelola boleh membaca** seluruh data atlet untuk
dasbornya, tetapi tidak boleh menulis ke data itu. Aturannya ada di
[`firestore.rules`](firestore.rules) dan dipasang dengan:

```bash
firebase deploy --only firestore:rules
```

Isolasi antar akun diuji otomatis, bukan hanya diperiksa manual:

```bash
dart run tool/cek_isolasi.dart    # 10 pemeriksaan + 4 opsional untuk pengelola
```

Yang diuji skrip itu: akun B ditolak membaca catatan dan profil akun A, ditolak
menulis atas nama akun A, dan **ditolak menaikkan perannya sendiri menjadi
`admin`**. Empat pemeriksaan sisi pengelola (baca catatan atlet, baca profil atlet, menulis
kelas berat, dan **tidak boleh menulis** catatan atlet) berjalan otomatis begitu
akun `pelatih@wefight.demo` sudah dinaikkan lewat Console; sebelum itu dilewati
dengan catatan. Akun pengelola sengaja akun ketiga, bukan akun pembanding —
kalau akun pembanding yang dinaikkan, uji isolasinya sendiri jadi tidak berlaku.

**Catatan tentang API key Firebase.** `lib/firebase_options.dart` dan
`android/app/google-services.json` memang berisi API key, dan file itu ikut
di-commit. API key Firebase bukan rahasia — nilainya sudah terkirim di setiap
permintaan dari aplikasi web mana pun, dan yang menjaga data adalah aturan keamanan
Firestore di atas, bukan kerahasiaan key. Yang tidak pernah masuk repository: kata
sandi akun, service account key, dan token pribadi.

## Teknologi

| Bagian | Pilihan | Alasan |
|---|---|---|
| Framework | Flutter 3.47 / Dart 3.13 | Satu kode untuk Android dan web |
| State | Riverpod 3 | Tanpa `BuildContext`, mudah diuji |
| Navigasi | GoRouter 18 | Guard login di satu tempat, mendukung URL web |
| Database | Cloud Firestore | Real-time, cocok untuk dashboard yang langsung terbarui |
| Autentikasi | Firebase Auth (email/password) | Tidak perlu backend sendiri |
| Grafik | fl_chart 1.3 | Satu garis tren, ringan |
| Hosting | Firebase Hosting | Satu proyek dengan database |

## Dokumen

| Berkas | Isi |
|---|---|
| [`docs/ARTEFAK_UTS.md`](docs/ARTEFAK_UTS.md) | Artefak Discover & Design (problem statement, persona, user story, MoSCoW, use case, user flow, sitemap, navigasi) + tabel ketertelusuran ke kode dan kasus uji |
| [`docs/PLAN.md`](docs/PLAN.md) | Spesifikasi, aturan bisnis, arsitektur, milestone M5–M16, checklist tugas |
| [`docs/PROGRESS.md`](docs/PROGRESS.md) | Log progres per tugas (append-only) |
| [`docs/UI_SPEC.md`](docs/UI_SPEC.md) | Token warna, tipografi, komponen, tata letak web & mobile |
| [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md) | Panduan setup Firebase dari nol |
| [`docs/UJI_FORM.md`](docs/UJI_FORM.md) | Tabel uji form (kasus, hasil yang diharapkan, hasil nyata) |
| [`docs/CATATAN_MODUL.md`](docs/CATATAN_MODUL.md) | Bagian yang sengaja berbeda dari modul praktik, beserta alasannya |

## Catatan

Proyek ini dikerjakan sendiri sebagai tugas mata kuliah. Kode tersedia untuk
dibaca dan dipelajari; bukan untuk disalin sebagai tugas orang lain. Tidak ada
lisensi terbuka yang diberikan — hak cipta tetap pada penulis.

Panduan singkat bila ada yang tidak berjalan: `flutter pub get` dulu setelah
menarik perubahan, pastikan `flutter --version` menunjukkan 3.47 atau lebih baru,
dan kalau grafik tampak kosong itu memang perilaku yang benar untuk 0–1 catatan.

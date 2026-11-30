/// Bentuk URL aplikasi di web.
///
/// Bawaannya Flutter web memakai *hash strategy*: rute hidup di belakang `#`,
/// jadi alamatnya `wefight-38409.web.app/#/login`. Bagian setelah `#` tidak
/// pernah dikirim ke server, jadi cara itu bekerja di hosting apa pun tanpa
/// konfigurasi — tetapi alamatnya terlihat seperti jangkar halaman, bukan
/// alamat halaman.
///
/// Berkas ini memilih *path strategy* (`/login`) lewat `export` bersyarat.
/// Saat dikompilasi ke web, `url_strategy_web.dart` yang dipakai; di Android
/// versi `url_strategy_stub.dart` yang dipakai, sehingga tidak ada impor
/// khusus web yang ikut terbawa ke build seluler.
///
/// Konsekuensi di web: server **wajib** mengalihkan semua path ke
/// `index.html` — kalau tidak, membuka `/login` langsung atau menekan refresh
/// di sana akan menghasilkan 404. Aturan itu sudah ada di `firebase.json`
/// (`rewrites: ** -> /index.html`).
library;

export 'url_strategy_stub.dart'
    if (dart.library.js_interop) 'url_strategy_web.dart';

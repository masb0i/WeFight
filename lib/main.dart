import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/url_strategy.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Harus sebelum `runApp` dan sebelum router dibuat: setelah itu alamat
  // sudah terlanjur dibaca dengan strategi hash.
  pakaiUrlBersih();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    // Tanpa Firebase aplikasi tidak bisa dipakai — tampilkan penyebabnya
    // daripada membiarkan layar putih.
    runApp(BootstrapErrorApp(error: error));
    return;
  }

  runApp(const ProviderScope(child: WeFightApp()));
}

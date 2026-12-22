import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_routes.dart';
import '../features/profile/presentation/profile_providers.dart';
import '../pages/dashboard_page.dart';

/// Beranda yang tahu peran (D30).
///
/// Sebelum ini `/` selalu merender Dashboard atlet, jadi pengelola yang baru
/// masuk mendarat di dasbor yang bukan miliknya — kosong, karena akun pengelola
/// tidak punya catatan berat. Router tidak bisa memilih sendiri: `redirect`
/// hanya tahu status masuk, sedangkan peran baru diketahui setelah
/// `users/{uid}` dibaca.
///
/// Karena itu pemilihan dilakukan di sini, setelah profil termuat:
/// * atlet → [DashboardPage];
/// * pengelola → dialihkan ke `/admin`, satu-satunya alamat dasbor pengelola.
///
/// Selama menunggu, yang tampil indikator memuat — bukan dasbor yang salah.
class BerandaGate extends ConsumerWidget {
  const BerandaGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(profilProvider);

    if (profil.isLoading && !profil.hasValue) {
      return const _Memuat();
    }

    final adalahAdmin = profil.asData?.value?.adalahAdmin ?? false;
    if (!adalahAdmin) return const DashboardPage();

    // `context.go` tidak boleh dipanggil di dalam build; tunda sampai frame
    // selesai. Halaman pengelola lalu menggantikan gerbang ini.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go(AppRoutes.admin);
    });
    return const _Memuat();
  }
}

class _Memuat extends StatelessWidget {
  const _Memuat();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.cream100,
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

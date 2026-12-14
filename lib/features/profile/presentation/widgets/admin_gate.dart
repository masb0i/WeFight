import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../profile_providers.dart';

/// Penjaga halaman pengelola (D28).
///
/// Tiga keadaan, semuanya terlihat oleh pengguna — tidak ada yang diam-diam
/// dialihkan:
///
/// * profil belum termuat → indikator memuat;
/// * profil termuat dan perannya `admin` → halaman dibuka;
/// * selain itu → "Akses ditolak" dengan tombol kembali.
///
/// Ini lapis kedua. Lapis pertama adalah menu yang tidak muncul untuk atlet;
/// lapis ketiga adalah `firestore.rules`, yang menolak pembacaan lintas
/// pengguna walaupun halamannya dipaksa terbuka.
class AdminGate extends ConsumerWidget {
  const AdminGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(profilProvider);

    if (profil.isLoading && !profil.hasValue) {
      return const Scaffold(
        backgroundColor: AppColors.cream100,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Galat membaca profil (mis. offline) tidak boleh membuka halaman.
    final pengguna = profil.asData?.value;
    if (pengguna != null && pengguna.adalahAdmin) return child;

    return const _AksesDitolak();
  }
}

class _AksesDitolak extends StatelessWidget {
  const _AksesDitolak();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream100,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.peach200.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    size: 32,
                    color: AppColors.burgundy700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppStrings.adminAksesDitolakJudul,
                  style: AppTextStyles.h2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.adminAksesDitolakPesan,
                  style: AppTextStyles.body.copyWith(color: AppColors.ink500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: () => context.go(AppRoutes.dashboard),
                  child: const Text(AppStrings.adminKeDashboard),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

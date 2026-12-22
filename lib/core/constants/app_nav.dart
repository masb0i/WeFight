import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_routes.dart';
import 'app_strings.dart';

/// Satu tujuan di menu utama.
typedef NavDestination = ({
  IconData icon,
  IconData activeIcon,
  String label,
  String route,
});

/// Tiga tujuan menu utama — urutan tidak boleh berubah.
///
/// Sumber: `docs/PLAN.md` §13. FAB "Catat Berat" adalah aksi, bukan tujuan menu.
const List<NavDestination> appDestinations = [
  (
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard,
    label: AppStrings.navDashboard,
    route: AppRoutes.dashboard,
  ),
  (
    icon: Icons.history_outlined,
    activeIcon: Icons.history,
    label: AppStrings.navRiwayat,
    route: AppRoutes.riwayat,
  ),
  (
    icon: Icons.person_outline,
    activeIcon: Icons.person,
    label: AppStrings.navProfil,
    route: AppRoutes.profil,
  ),
];

/// Dua tujuan menu pengelola (D28). Dipisah dari menu atlet supaya
/// `AppScaffold` bisa dipakai kedua peran tanpa menduplikasi sidebar.
const List<NavDestination> adminDestinations = [
  (
    icon: Icons.space_dashboard_outlined,
    activeIcon: Icons.space_dashboard,
    label: AppStrings.navRingkasan,
    route: AppRoutes.admin,
  ),
  (
    icon: Icons.groups_outlined,
    activeIcon: Icons.groups,
    label: AppStrings.navAtlet,
    route: AppRoutes.adminAtlet,
  ),
  (
    icon: Icons.fitness_center_outlined,
    activeIcon: Icons.fitness_center,
    label: AppStrings.navKelas,
    route: AppRoutes.adminKelas,
  ),
  (
    icon: Icons.person_outline,
    activeIcon: Icons.person,
    label: AppStrings.navProfil,
    route: AppRoutes.profil,
  ),
];

/// Warna teks menu saat aktif/tidak aktif.
abstract final class NavColors {
  static const active = AppColors.burgundy700;
  static const inactive = AppColors.ink300;
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_nav.dart';
import '../core/constants/app_routes.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/validators.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/app_scaffold.dart';
import '../core/widgets/app_snackbar.dart';
import '../core/widgets/app_text_field.dart';
import '../features/auth/presentation/auth_providers.dart';
import '../features/profile/presentation/profile_providers.dart';

/// H7 Profil — prioritas Should.
///
/// Dipakai kedua peran. Untuk atlet memakai menu utama aplikasi (Dashboard ·
/// Riwayat · Profil); untuk pengelola memakai menu panel (Ringkasan · Atlet ·
/// Kelas · Profil). Sebelumnya halaman ini selalu memakai menu atlet, sehingga
/// pengelola yang sudah di dalam panel tidak punya jalan ke Profil — dan tidak
/// bisa keluar.
class ProfilPage extends ConsumerWidget {
  const ProfilPage({super.key});

  Future<void> _konfirmasiKeluar(BuildContext context, WidgetRef ref) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cream200,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        title: const Text(AppStrings.keluarJudul),
        content: const Text(AppStrings.keluarPesan),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.batal),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.keluar),
          ),
        ],
      ),
    );

    if (keluar != true) return;
    // Redirect router yang memindahkan pengguna ke Login.
    await ref.read(authRepositoryProvider).signOut();
  }

  Future<void> _ubahNama(
    BuildContext context,
    WidgetRef ref,
    String namaSekarang,
  ) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    final namaBaru = await showDialog<String>(
      context: context,
      builder: (_) => _DialogNama(awal: namaSekarang),
    );
    if (namaBaru == null || !context.mounted) return;

    try {
      await ref.read(userRepositoryProvider).ubahNama(uid, namaBaru);
      if (context.mounted) {
        AppSnackBar.sukses(context, AppStrings.namaDiperbarui);
      }
    } catch (_) {
      if (context.mounted) AppSnackBar.galat(context, AppStrings.namaGagal);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.mobile;
    final padding = isWide ? AppSpacing.pageWeb : AppSpacing.pageMobile;

    final user = ref.watch(authStateProvider).asData?.value;
    final name = ref.watch(namaPenggunaProvider);
    final initial = ref.watch(inisialPenggunaProvider);
    final adalahAdmin = ref.watch(adalahAdminProvider);

    return AppScaffold(
      // Indeks menu mengikuti peran: menu panel punya 4 tujuan (Profil = 3),
      // menu atlet 3 tujuan (Profil = 2).
      index: adalahAdmin ? 3 : 2,
      destinations: adalahAdmin ? adminDestinations : appDestinations,
      title: AppStrings.halamanProfil,
      showFab: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(padding, padding, padding,
              AppSpacing.bottomFor(MediaQuery.sizeOf(context).width)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.burgundy700,
                        child: Text(
                          initial,
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.peach100,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: AppTextStyles.h2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              adalahAdmin
                                  ? AppStrings.profilPengelola
                                  : AppStrings.profilFighter,
                              style: AppTextStyles.caption,
                            ),
                            if (user?.email != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                user!.email!,
                                style: AppTextStyles.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gap),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _MenuTile(
                        icon: Icons.edit_outlined,
                        label: AppStrings.ubahNama,
                        onTap: () => _ubahNama(context, ref, name),
                      ),
                      // Menu atlet tidak ditawarkan ke pengelola: halaman Target
                      // dan Riwayat membaca catatan milik sendiri, dan akun
                      // pengelola tidak punya catatan.
                      if (!adalahAdmin) ...[
                        const Divider(height: 1, color: AppColors.border),
                        _MenuTile(
                          icon: Icons.flag_outlined,
                          label: AppStrings.pengaturanTarget,
                          onTap: () => context.push(AppRoutes.target),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        _MenuTile(
                          icon: Icons.history,
                          label: AppStrings.riwayatMenu,
                          onTap: () => context.go(AppRoutes.riwayat),
                        ),
                      ],
                      // Pintasan kembali ke dasbor pengelola. Menu panel juga
                      // sudah memuat Ringkasan, tetapi pintasan ini menjaga
                      // halaman Profil tetap sama bentuknya untuk keduanya.
                      if (adalahAdmin) ...[
                        const Divider(height: 1, color: AppColors.border),
                        _MenuTile(
                          icon: Icons.shield_outlined,
                          label: AppStrings.panelPengelola,
                          subtitle: AppStrings.panelPengelolaPesan,
                          onTap: () => context.go(AppRoutes.admin),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gap),
                OutlinedButton.icon(
                  onPressed: () => _konfirmasiKeluar(context, ref),
                  icon: const Icon(Icons.logout, size: 18),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  label: const Text(AppStrings.keluar),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog ubah nama. Mengembalikan nama baru lewat `Navigator.pop`, atau null
/// bila dibatalkan.
class _DialogNama extends StatefulWidget {
  const _DialogNama({required this.awal});

  final String awal;

  @override
  State<_DialogNama> createState() => _DialogNamaState();
}

class _DialogNamaState extends State<_DialogNama> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.awal);
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_nama.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cream200,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      title: const Text(AppStrings.ubahNama),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: AppTextField(
            controller: _nama,
            label: AppStrings.namaLengkap,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            validator: Validators.nama,
            onFieldSubmitted: (_) => _simpan(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.batal),
        ),
        FilledButton(
          onPressed: _simpan,
          child: const Text(AppStrings.simpan),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xs,
      ),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.peach200.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        child: Icon(icon, size: 18, color: AppColors.burgundy700),
      ),
      title: Text(label, style: AppTextStyles.h3),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: const Icon(
        Icons.chevron_right,
        size: 20,
        color: AppColors.ink300,
      ),
    );
  }
}

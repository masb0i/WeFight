import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_routes.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/validators.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/app_snackbar.dart';
import '../core/widgets/error_text.dart';
import '../core/widgets/primary_button.dart';
import '../features/profile/models/user_profile.dart';
import '../features/profile/presentation/profile_providers.dart';
import '../features/auth/data/auth_error.dart';
import '../features/auth/presentation/auth_providers.dart';
import '../features/auth/presentation/widgets/auth_layout.dart';

/// H2 Daftar — prioritas Should.
///
/// Tata letak, latar, dan kartu memakai `AuthScaffold`/`AuthCard` bersama
/// dengan halaman Login — lihat `widgets/auth_layout.dart`.
class DaftarPage extends ConsumerStatefulWidget {
  const DaftarPage({super.key});

  @override
  ConsumerState<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends ConsumerState<DaftarPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _ulangi = TextEditingController();

  bool _loading = false;
  bool _lihatSandi = false;
  bool _lihatUlangi = false;
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    _ulangi.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppSnackBar.galat(context, AppStrings.periksaIsian);
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      await auth.signUp(
        nama: _nama.text,
        email: _email.text,
        password: _password.text,
      );
      await _simpanProfil(auth.currentUid);
      // Navigasi ditangani redirect router.
      if (mounted) AppSnackBar.sukses(context, AppStrings.daftarBerhasil);
    } catch (e) {
      if (!mounted) return;
      final pesan = authErrorMessage(e);
      setState(() => _error = pesan);
      AppSnackBar.galat(context, pesan);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Menulis dokumen `users/{uid}` sesuai skema PLAN §1.3.
  ///
  /// Kegagalan di sini **tidak** menggagalkan pendaftaran: akun Auth sudah
  /// dibuat dan nama masih terbaca dari `displayName`.
  Future<void> _simpanProfil(String? uid) async {
    if (uid == null) return;
    try {
      await ref.read(userRepositoryProvider).simpanProfil(
            UserProfile(
              uid: uid,
              nama: _nama.text.trim(),
              email: _email.text.trim(),
            ),
          );
    } catch (error) {
      debugPrint('Gagal menyimpan profil users/$uid: $error');
    }
  }

  /// Tombol mata untuk kolom sandi — dipakai dua kali di halaman ini.
  Widget _mataSandi({required bool terlihat, required VoidCallback ubah}) {
    return IconButton(
      tooltip: terlihat ? AppStrings.sembunyikanSandi : AppStrings.lihatSandi,
      icon: Icon(
        terlihat ? Icons.visibility_off : Icons.visibility,
        size: 20,
        color: AppColors.ink300,
      ),
      onPressed: _loading ? null : ubah,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      kartu: AuthCard(
        judul: AppStrings.buatAkun,
        subjudul: AppStrings.registerSubtitle,
        child: Form(
          key: _formKey,
          // Pesan kesalahan ikut diperbarui begitu kolom diubah (modul Minggu 7).
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _nama,
                label: AppStrings.namaLengkap,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                validator: Validators.nama,
                enabled: !_loading,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _email,
                label: AppStrings.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                enabled: !_loading,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _password,
                label: AppStrings.kataSandi,
                obscure: !_lihatSandi,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.kataSandi,
                enabled: !_loading,
                suffixIcon: _mataSandi(
                  terlihat: _lihatSandi,
                  ubah: () => setState(() => _lihatSandi = !_lihatSandi),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _ulangi,
                label: AppStrings.ulangiKataSandi,
                obscure: !_lihatUlangi,
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    Validators.konfirmasiKataSandi(v, _password.text),
                onFieldSubmitted: (_) => _submit(),
                enabled: !_loading,
                suffixIcon: _mataSandi(
                  terlihat: _lihatUlangi,
                  ubah: () => setState(() => _lihatUlangi = !_lihatUlangi),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                ErrorText(_error!),
              ],
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                label: AppStrings.halamanDaftar,
                icon: Icons.arrow_forward,
                iconDiBelakang: true,
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    AppStrings.sudahPunyaAkun,
                    style:
                        AppTextStyles.caption.copyWith(color: AppColors.ink500),
                  ),
                  TextButton(
                    onPressed:
                        _loading ? null : () => context.go(AppRoutes.login),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      AppStrings.masuk,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.burgundy700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

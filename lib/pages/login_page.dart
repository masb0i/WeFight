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
import '../features/auth/data/auth_error.dart';
import '../features/auth/presentation/auth_providers.dart';

/// H1 Login.
///
/// Setelah masuk berhasil, router sendiri yang memindahkan pengguna ke
/// Dashboard lewat `redirect` (lihat `app/router.dart`).
///
/// Tata letak: mulai 1024 px dipakai dua kolom — branding di kiri, kartu form
/// di kanan. Di bawah itu satu kolom yang bisa digulir, karena papan ketik
/// akan menutupi tombol Masuk kalau halaman dikunci setinggi layar.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;
  bool _resetLoading = false;
  bool _lihatSandi = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// K8 — kirim tautan atur ulang kata sandi ke email yang sudah diisi.
  ///
  /// Email diambil dari kolom yang ada, bukan dari dialog terpisah, supaya
  /// pengguna tidak mengetik alamat yang sama dua kali. Kalau kolomnya masih
  /// kosong atau formatnya salah, alur dihentikan sebelum dialog dibuka —
  /// tidak ada gunanya mengonfirmasi pengiriman ke alamat yang belum sah.
  Future<void> _lupaSandi() async {
    final email = _email.text.trim();
    final pesanEmail = Validators.email(email);
    if (pesanEmail != null) {
      AppSnackBar.galat(context, pesanEmail);
      return;
    }

    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.resetJudul),
        content: Text(
          AppStrings.resetPesan(email),
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.batal),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.resetKirim),
          ),
        ],
      ),
    );

    // Dialog bisa ditutup dengan tombol kembali atau tap di luar — perlakukan
    // sama seperti "Batal".
    if (setuju != true || !mounted) return;

    setState(() => _resetLoading = true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (!mounted) return;
      AppSnackBar.sukses(context, AppStrings.resetTerkirim);
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.galat(context, passwordResetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _resetLoading = false);
    }
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    // Validasi dulu; kalau gagal, beri tahu lewat pesan status di bawah layar
    // supaya pengguna tahu mengapa belum terkirim (modul Minggu 7).
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppSnackBar.galat(context, AppStrings.periksaIsian);
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signIn(
            email: _email.text,
            password: _password.text,
          );
      // Navigasi ditangani redirect router; pesan tetap tampil karena
      // ScaffoldMessenger berada di atas Navigator.
      if (mounted) AppSnackBar.sukses(context, AppStrings.loginBerhasil);
    } catch (e) {
      if (!mounted) return;
      final pesan = authErrorMessage(e);
      setState(() => _error = pesan);
      AppSnackBar.galat(context, pesan);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _kartu() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Container(
        padding: const EdgeInsets.fromLTRB(34, 34, 34, 30),
        decoration: BoxDecoration(
          color: AppColors.cream200.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.peach100.withValues(alpha: 0.45)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 48,
              offset: Offset(0, 24),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          // Pesan kesalahan ikut diperbarui begitu kolom diubah, jadi pesan
          // lama tidak tertinggal setelah diperbaiki (modul Minggu 7).
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.selamatDatang,
                style: AppTextStyles.h2.copyWith(
                  color: AppColors.burgundy700,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.loginSubtitle,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
              const SizedBox(height: AppSpacing.xxl),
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
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: Validators.kataSandi,
                onFieldSubmitted: (_) => _submit(),
                enabled: !_loading,
                suffixIcon: IconButton(
                  tooltip: _lihatSandi
                      ? AppStrings.sembunyikanSandi
                      : AppStrings.lihatSandi,
                  icon: Icon(
                    _lihatSandi ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: AppColors.ink300,
                  ),
                  onPressed: _loading
                      ? null
                      : () => setState(() => _lihatSandi = !_lihatSandi),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: (_loading || _resetLoading) ? null : _lupaSandi,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    _resetLoading
                        ? AppStrings.resetMengirim
                        : AppStrings.lupaKataSandi,
                    style: AppTextStyles.caption.copyWith(
                      // Warna burgundy, bukan peach: tombol ini berada di atas
                      // kartu krem (#FBECE1), dan peach di atas krem hampir
                      // tidak terbaca. Saat menunggu, warnanya diredupkan.
                      color: (_loading || _resetLoading)
                          ? AppColors.ink300
                          : AppColors.burgundy700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                ErrorText(_error!),
              ],
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                label: AppStrings.masuk,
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
                    AppStrings.belumPunyaAkun,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.ink500),
                  ),
                  TextButton(
                    onPressed:
                        _loading ? null : () => context.go(AppRoutes.register),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      AppStrings.halamanDaftar,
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

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;
    final duaKolom = lebar >= 1024;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LatarLogin(),
          SafeArea(
            child: duaKolom
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(56, 40, 56, 40),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 52,
                          child: BrandingLogin(lebar: lebar),
                        ),
                        Expanded(
                          flex: 48,
                          child: Center(
                            child: SingleChildScrollView(child: _kartu()),
                          ),
                        ),
                      ],
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, batas) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                      child: ConstrainedBox(
                        // Menengahkan isi kalau ruangnya cukup, tapi tetap bisa
                        // digulir begitu tingginya kurang — misalnya saat papan
                        // ketik muncul atau di layar pendek.
                        constraints: BoxConstraints(
                          minHeight: batas.maxHeight - 50,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            BrandingLogin(lebar: lebar, ringkas: true),
                            const SizedBox(height: 20),
                            _kartu(),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Latar berlapis: gradasi dari kode, foto menyusul dengan fade.
///
/// Gradasi tampil seketika sehingga halaman tidak pernah kosong, dan foto
/// tidak pernah menjadi syarat halaman bisa dipakai. Foto dipilih menurut
/// lebar layar supaya hanya satu versi yang diunduh.
class LatarLogin extends StatelessWidget {
  const LatarLogin({super.key});

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;
    final tegak = lebar < 700;
    final aset = tegak
        ? 'assets/images/login_hero_mobile.webp'
        : 'assets/images/login_hero_desktop.webp';

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.burgundy900, AppColors.burgundy800],
            ),
          ),
        ),
        RepaintBoundary(
          child: Image.asset(
            aset,
            fit: BoxFit.cover,
            alignment: tegak ? Alignment.topCenter : Alignment.center,
            excludeFromSemantics: true,
            gaplessPlayback: true,
            // `frameBuilder` dipakai, bukan AnimatedOpacity luar: foto baru
            // boleh memudar setelah bingkainya benar-benar siap. Kalau tidak,
            // fade selesai saat gambar masih didekode dan tidak terlihat.
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded) return child;
              return AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                child: child,
              );
            },
          ),
        ),
        // Selubung: di layar lebar menggelap ke kanan (tempat kartu berdiri),
        // di layar tegak menggelap ke bawah (tempat kartu menumpuk).
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: tegak
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.burgundy900.withValues(alpha: 0.35),
                        AppColors.burgundy900.withValues(alpha: 0.30),
                        AppColors.burgundy900.withValues(alpha: 0.80),
                      ],
                      stops: const [0, 0.45, 1],
                    )
                  : LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        AppColors.burgundy900.withValues(alpha: 0.55),
                        Colors.transparent,
                        AppColors.burgundy900.withValues(alpha: 0.55),
                      ],
                      stops: const [0, 0.42, 1],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bagian branding: logo, wordmark, tagline, dan tiga kartu fitur.
class BrandingLogin extends StatelessWidget {
  const BrandingLogin({super.key, required this.lebar, this.ringkas = false});

  final double lebar;
  final bool ringkas;

  @override
  Widget build(BuildContext context) {
    final nama = AppStrings.appName;
    final besar = ringkas ? 52.0 : 76.0;
    final rata = ringkas ? CrossAxisAlignment.center : CrossAxisAlignment.start;

    return Column(
      mainAxisAlignment:
          ringkas ? MainAxisAlignment.start : MainAxisAlignment.center,
      crossAxisAlignment: rata,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.sports_mma,
              color: AppColors.peach100,
              size: besar * 1.22,
            ),
            SizedBox(width: besar * 0.11),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: ringkas
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  // FittedBox: kalau lebar tidak cukup, wordmark menyusut —
                  // tidak pernah meluber keluar layar. Di uji tanpa font asli,
                  // tiap huruf menjadi kotak selebar font-size.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment:
                        ringkas ? Alignment.center : Alignment.centerLeft,
                    child: RichText(
                      textAlign: ringkas ? TextAlign.center : TextAlign.left,
                      text: TextSpan(
                        style: TextStyle(
                          fontFamily: AppTextStyles.h1.fontFamily,
                          fontSize: besar,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                          height: 1,
                        ),
                        children: [
                          TextSpan(
                            text: nama.substring(0, 2),
                            style: const TextStyle(color: AppColors.cream200),
                          ),
                          TextSpan(
                            text: nama.substring(2),
                            style: const TextStyle(color: AppColors.peach100),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.appTagline,
                    textAlign: ringkas ? TextAlign.center : TextAlign.left,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.cream200.withValues(alpha: 0.92),
                      fontSize: ringkas ? 17 : 21,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: ringkas ? 22 : 26),
        Container(
          width: 64,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.peach100,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(height: ringkas ? 20 : 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            AppStrings.loginTagline,
            textAlign: ringkas ? TextAlign.center : TextAlign.left,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.peach200.withValues(alpha: 0.86),
              height: 1.55,
              fontSize: ringkas ? 14 : 16,
            ),
          ),
        ),
        SizedBox(height: ringkas ? 16 : 30),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Row(
            children: const [
              Expanded(
                child: _Fitur(ikon: Icons.insights, label: AppStrings.fiturLacak),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _Fitur(
                  ikon: Icons.event_available,
                  label: AppStrings.fiturTarget,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _Fitur(
                  ikon: Icons.show_chart,
                  label: AppStrings.fiturTren,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Fitur extends StatelessWidget {
  const _Fitur({required this.ikon, required this.label});

  final IconData ikon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Icon(ikon, size: 20, color: AppColors.peach100),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.cream200,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

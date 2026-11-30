import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Kerangka bersama halaman Login (H1) dan Daftar (H2).
///
/// Ketiga bagian di bawah dipakai kedua halaman supaya keduanya tidak bisa
/// menyimpang satu sama lain: latar berlapis, blok branding, dan kartu form.
/// Sebelum ini Daftar memakai `AuthShell` sendiri dan terlihat seperti aplikasi
/// yang berbeda begitu Login didesain ulang.

/// Latar berlapis: gradasi dari kode, foto menyusul dengan fade.
///
/// Gradasi tampil seketika sehingga halaman tidak pernah kosong, dan foto tidak
/// pernah menjadi syarat halaman bisa dipakai. Foto dipilih menurut lebar layar
/// supaya hanya satu versi yang diunduh.
class LatarAuth extends StatelessWidget {
  const LatarAuth({super.key});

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

/// Bagian branding: satu ikon sarung tinju, wordmark, tagline, dan tiga kartu
/// fitur. Ukurannya mengikuti tinggi wordmark, bukan angka tetap, supaya
/// proporsinya tetap sama di ponsel dan di layar lebar.
class BrandingAuth extends StatelessWidget {
  const BrandingAuth({super.key, required this.lebar, this.ringkas = false});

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

/// Kartu form: permukaan krem di atas latar gelap.
///
/// Judul dan subjudul ikut di sini supaya kedua halaman memakai jarak dan
/// ukuran huruf yang sama.
class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.judul,
    required this.subjudul,
    required this.child,
  });

  final String judul;
  final String subjudul;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              judul,
              style: AppTextStyles.h2.copyWith(
                color: AppColors.burgundy700,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subjudul,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: AppSpacing.xxl),
            child,
          ],
        ),
      ),
    );
  }
}

/// Kerangka halaman: latar berlapis + susunan responsif.
///
/// Mulai 1024 px dipakai dua kolom — branding di kiri, kartu form di kanan.
/// Di bawah itu satu kolom yang bisa digulir, karena papan ketik akan menutupi
/// tombol utama kalau halaman dikunci setinggi layar.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.kartu});

  final Widget kartu;

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;
    final duaKolom = lebar >= 1024;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LatarAuth(),
          SafeArea(
            child: duaKolom
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(56, 40, 56, 40),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 52,
                          child: BrandingAuth(lebar: lebar),
                        ),
                        Expanded(
                          flex: 48,
                          child: Center(
                            child: SingleChildScrollView(child: kartu),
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
                            BrandingAuth(lebar: lebar, ringkas: true),
                            const SizedBox(height: 20),
                            kartu,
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

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_gradients.dart';
import '../core/constants/app_routes.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_text_styles.dart';

/// Layar pembuka.
///
/// Bukan halaman bernavigasi — hanya tampil sebentar lalu pindah ke Login.
/// Sumber: `docs/UI_SPEC.md` §6.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const _durasi = Duration(milliseconds: 1200);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_durasi, () {
      if (mounted) context.go(AppRoutes.login);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.burgundy900,
      body: Container(
        // Tanpa ini gradasi hanya selebar isinya. `Scaffold.body` memberi batas
        // lebar minimum 0, dan `Container` ber-dekorasi menyusut mengikuti anak
        // terlebarnya — di sini teks kutipan (±157 px), jadi gradasi berhenti di
        // 221 px dan sisanya menampilkan warna Scaffold. Terlihat sebagai pita
        // vertikal di web, dan sempat ikut terekam di 01_splash_mobile.png.
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(gradient: AppGradients.splash),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxxl),
            child: LayoutBuilder(
              builder: (context, c) {
                // Splash yang sama dipakai di ponsel dan web. Di layar lebar,
                // ukuran ponsel terlihat seperti halaman gagal memuat — jadi
                // lambang dan wordmark ikut membesar, komposisinya tetap satu
                // kolom di tengah.
                final lebar = c.maxWidth >= 900;
                final lambang = lebar ? 116.0 : 84.0;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Spacer(),
                    Column(
                      children: [
                        Container(
                          width: lambang,
                          height: lambang,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.sports_martial_arts,
                            size: lambang * 0.48,
                            color: AppColors.peach100,
                          ),
                        ),
                        SizedBox(height: lebar ? 30 : AppSpacing.xxl),
                        Text(
                          AppStrings.appName,
                          style: AppTextStyles.displayWeight.copyWith(
                            fontSize: lebar ? 46 : 34,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppStrings.appTagline,
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.peach200,
                            fontSize: lebar ? 14 : null,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      AppStrings.splashQuote,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.peach200,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

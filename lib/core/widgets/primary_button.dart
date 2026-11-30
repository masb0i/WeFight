import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';

/// Tombol utama aplikasi.
///
/// Gaya dasar berasal dari `filledButtonTheme` di `app/theme.dart`; widget ini
/// menambahkan state loading dan ikon opsional.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.iconDiBelakang = false,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Ikon diletakkan sesudah label, bukan sebelumnya. Dipakai tombol
  /// "Masuk →" pada halaman login.
  final bool iconDiBelakang;

  final bool loading;

  /// Bila false, lebar mengikuti isi (dipakai di dalam Row).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.peach100,
            ),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null && !iconDiBelakang) ...[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.h3.copyWith(color: AppColors.peach100),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (icon != null && iconDiBelakang) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(icon, size: 20),
              ],
            ],
          );

    final button = FilledButton(
      onPressed: loading ? null : onPressed,
      child: child,
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

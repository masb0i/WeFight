import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/angka.dart';
import '../../models/kelas_berat.dart';
import '../kelas_berat_providers.dart';

/// Isian cepat kelas berat untuk halaman Target Timbang (D29).
///
/// Memilih kelas akan **menulis angka** batas berat ke kolom di bawahnya —
/// bukan mengikat target ke kelas. Pilihan yang tampil dihitung dari isi kolom
/// itu, jadi kalau atlet mengetik angka lain, pilihannya ikut lepas dengan
/// sendirinya. Tidak ada state pilihan yang bisa basi.
///
/// Bila pengelola belum menambahkan kelas apa pun, widget ini tidak
/// menggambar apa-apa: halaman Target tetap sama seperti sebelumnya.
class PilihKelasField extends ConsumerWidget {
  const PilihKelasField({
    super.key,
    required this.controller,
    this.enabled = true,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kelas =
        ref.watch(kelasBeratProvider).asData?.value ?? const <KelasBerat>[];
    if (kelas.isEmpty) return const SizedBox.shrink();

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, nilai, _) {
        final terpilih = _cocokkan(kelas, Angka.parseKg(nilai.text));

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: DropdownButtonFormField<String>(
            initialValue: terpilih,
            isExpanded: true,
            hint: Text(
              AppStrings.targetKelasKosong,
              style: AppTextStyles.body.copyWith(color: AppColors.ink300),
            ),
            style: AppTextStyles.body,
            dropdownColor: AppColors.white,
            icon: const Icon(Icons.expand_more, color: AppColors.ink500),
            items: [
              for (final k in kelas)
                DropdownMenuItem<String>(
                  value: k.id,
                  child: Text(
                    '${k.nama} — ${Angka.kg(k.batasKg)} kg',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: enabled
                ? (id) {
                    if (id == null) return;
                    final dipilih = kelas.firstWhere((k) => k.id == id);
                    // Menulis ke controller yang sama dengan kolom batas berat.
                    controller.text = Angka.kg(dipilih.batasKg);
                  }
                : null,
            decoration: InputDecoration(
              labelText: AppStrings.targetKelasLabel,
              helperText: AppStrings.targetKelasHelper,
              helperMaxLines: 2,
              filled: true,
              fillColor: enabled ? AppColors.white : AppColors.cream100,
              labelStyle: AppTextStyles.body.copyWith(color: AppColors.ink500),
              floatingLabelStyle: AppTextStyles.label.copyWith(
                color: AppColors.burgundy700,
              ),
              helperStyle: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              border: _border(AppColors.border),
              enabledBorder: _border(AppColors.border),
              focusedBorder: _border(AppColors.burgundy700, 1.5),
              disabledBorder: _border(AppColors.border),
            ),
          ),
        );
      },
    );
  }

  /// Kelas yang batasnya sama dengan isi kolom. Null bila tidak ada yang cocok
  /// (termasuk saat kolom masih kosong).
  static String? _cocokkan(List<KelasBerat> kelas, double? angka) {
    if (angka == null) return null;
    for (final k in kelas) {
      if ((k.batasKg - angka).abs() < 0.001) return k.id;
    }
    return null;
  }

  static OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_nav.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/angka.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/app_scaffold.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/gagal_muat.dart';
import '../features/admin/models/admin_data.dart';
import '../features/admin/presentation/admin_providers.dart';

/// H9 Data Atlet — daftar seluruh atlet untuk pengelola (D28).
///
/// Satu baris per atlet. Angka yang ditampilkan sama dengan yang dilihat atlet
/// di dasbornya sendiri, karena dihitung dengan `WeightMath` yang sama.
class AdminAtletPage extends ConsumerWidget {
  const AdminAtletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(adminDataProvider);
    final lebar = MediaQuery.sizeOf(context).width;
    final padding = lebar >= AppBreakpoints.mobile
        ? AppSpacing.pageWeb
        : AppSpacing.pageMobile;

    return AppScaffold(
      index: 1,
      destinations: adminDestinations,
      title: AppStrings.adminAtletJudul,
      showFab: false,
      actions: [
        IconButton(
          tooltip: AppStrings.adminMuatUlang,
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(adminDataProvider),
        ),
      ],
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          padding,
          padding,
          padding,
          AppSpacing.bottomFor(lebar),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: data.when(
              loading: () => const Padding(
                padding: EdgeInsets.only(top: AppSpacing.huge),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => GagalMuatHalaman(
                onCobaLagi: () => ref.invalidate(adminDataProvider),
              ),
              data: (isi) => _Daftar(data: isi),
            ),
          ),
        ),
      ),
    );
  }
}

class _Daftar extends StatelessWidget {
  const _Daftar({required this.data});

  final AdminData data;

  @override
  Widget build(BuildContext context) {
    final daftar = data.semuaTerurut;

    if (daftar.isEmpty) {
      return AppCard(
        child: EmptyState(
          icon: Icons.groups_outlined,
          title: AppStrings.adminTidakAdaData,
          message: AppStrings.adminBelumAdaAtlet,
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < daftar.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _Baris(atlet: daftar[i]),
          ],
        ],
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris({required this.atlet});

  final AtletRingkas atlet;

  @override
  Widget build(BuildContext context) {
    // Lebar yang menentukan adalah lebar DI DALAM kartu, bukan lebar jendela:
    // di 768 px sidebar sudah memakan 88 px sehingga baris penuh tidak muat
    // walaupun jendelanya terlihat lebar. Diukur dulu, baru dipilih susunan.
    return LayoutBuilder(
      builder: (context, batas) {
        final lapang = batas.maxWidth >= 800;
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: _isi(lapang),
        );
      },
    );
  }

  Widget _isi(bool lapang) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 19,
          backgroundColor: AppColors.peach200.withValues(alpha: 0.7),
          child: Text(
            _inisial(atlet.profil.nama),
            style: AppTextStyles.label.copyWith(color: AppColors.burgundy700),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                atlet.profil.nama,
                style: AppTextStyles.h3,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                atlet.profil.email,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (lapang) ...[
          const SizedBox(width: AppSpacing.md),
          _Angka(
            label: AppStrings.adminBeratTerakhir,
            nilai: atlet.beratTerakhir == null
                ? '—'
                : '${Angka.kg(atlet.beratTerakhir!)} kg',
          ),
          const SizedBox(width: AppSpacing.lg),
          _Angka(
            label: AppStrings.adminSelisih,
            nilai: _selisihRingkas(atlet.selisih),
          ),
          const SizedBox(width: AppSpacing.lg),
          _Angka(
            label: AppStrings.adminSisaHari,
            nilai: atlet.sisaHari == null ? '—' : '${atlet.sisaHari} hari',
          ),
          const SizedBox(width: AppSpacing.lg),
        ] else
          const SizedBox(width: AppSpacing.sm),
        _Status(atlet: atlet, ringkas: !lapang),
      ],
    );
  }
}

/// Satu angka berlabel di sisi kanan baris (hanya di layar lebar).
class _Angka extends StatelessWidget {
  const _Angka({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.ink500,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            nilai,
            style: AppTextStyles.label.copyWith(
              color: AppColors.burgundy700,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Penanda keadaan: di atas batas, belum punya target, atau tidak ada kabar.
class _Status extends StatelessWidget {
  const _Status({required this.atlet, required this.ringkas});

  final AtletRingkas atlet;
  final bool ringkas;

  @override
  Widget build(BuildContext context) {
    final masalah = atlet.catatanMasalah;
    final warna = masalah == null ? AppColors.success : AppColors.danger;
    final teks = masalah ?? 'Sesuai target';

    if (ringkas) {
      // Di ponsel ruangnya sempit: berat saja, status lewat warna titik.
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            atlet.beratTerakhir == null
                ? '—'
                : '${Angka.kg(atlet.beratTerakhir!)} kg',
            style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      );
    }

    return Container(
      width: 164,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: warna.withValues(alpha: 0.35)),
      ),
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: AppTextStyles.caption.copyWith(
          color: warna,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// `+2.6 kg` / `-1.2 kg` / `—`. Label panjang dari `WeightMath` tidak dipakai
/// di tabel karena kolomnya sempit — judul kolomnya sudah menjelaskan.
String _selisihRingkas(double? selisih) {
  if (selisih == null) return '—';
  final teks = '${Angka.kg(selisih)} kg';
  return selisih > 0 ? '+$teks' : teks;
}

String _inisial(String nama) {
  final bersih = nama.trim();
  if (bersih.isEmpty) return '?';
  return bersih.substring(0, 1).toUpperCase();
}

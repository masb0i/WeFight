import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_routes.dart';
import '../core/constants/app_nav.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/angka.dart';
import '../core/utils/date_format.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/app_scaffold.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/gagal_muat.dart';
import '../features/admin/models/admin_data.dart';
import '../features/admin/presentation/admin_providers.dart';

/// H8 Ringkasan — halaman pertama panel pengelola (D28).
///
/// Isinya hanya keadaan data: berapa atlet, berapa yang sudah punya target,
/// berapa yang masih di atas batas, dan siapa yang perlu ditindaklanjuti.
/// Tidak ada penilaian dan tidak ada saran — aturan bisnis §3 poin 9 berlaku
/// untuk semua peran.
class AdminRingkasanPage extends ConsumerWidget {
  const AdminRingkasanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(adminDataProvider);
    final lebar = MediaQuery.sizeOf(context).width;
    final padding = lebar >= AppBreakpoints.mobile
        ? AppSpacing.pageWeb
        : AppSpacing.pageMobile;

    return AppScaffold(
      index: 0,
      destinations: adminDestinations,
      title: AppStrings.adminRingkasanJudul,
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
              data: (isi) => _Isi(data: isi),
            ),
          ),
        ),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi({required this.data});

  final AdminData data;

  @override
  Widget build(BuildContext context) {
    if (data.totalAtlet == 0) {
      return AppCard(
        child: EmptyState(
          icon: Icons.groups_outlined,
          title: AppStrings.adminTidakAdaData,
          message: AppStrings.adminBelumAdaAtlet,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.adminRingkasanSubjudul,
          style: AppTextStyles.body.copyWith(color: AppColors.ink500),
        ),
        const SizedBox(height: AppSpacing.xl),
        _KpiGrid(data: data),
        const SizedBox(height: AppSpacing.gap),
        _Distribusi(data: data),
        const SizedBox(height: AppSpacing.gap),
        _PerluPerhatian(data: data),
        const SizedBox(height: AppSpacing.gap),
        _Aktivitas(data: data),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.data});

  final AdminData data;

  @override
  Widget build(BuildContext context) {
    final kartu = [
      (AppStrings.adminKpiTotalAtlet, '${data.totalAtlet}', 'atlet terdaftar'),
      (
        AppStrings.adminKpiPunyaTarget,
        '${data.jumlahPunyaTarget}',
        'sudah mengatur target',
      ),
      (
        AppStrings.adminKpiDiAtasBatas,
        '${data.jumlahDiAtasBatas}',
        'berat di atas batas',
      ),
      (
        AppStrings.adminKpiCatatanPekan,
        '${data.catatanTujuhHari}',
        'catatan tujuh hari terakhir',
      ),
    ];

    return LayoutBuilder(
      builder: (context, batas) {
        // Empat sejajar di layar lebar, dua-dua di ponsel.
        // IntrinsicHeight + stretch: kartu dalam satu baris dipaksa sama
        // tinggi. Tanpa ini, keterangan yang membungkus dua baris membuat
        // kartu sebelahnya terlihat lebih pendek.
        if (batas.maxWidth >= 760) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < kartu.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(child: _Kpi(kartu: kartu[i])),
                ],
              ],
            ),
          );
        }

        return Column(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _Kpi(kartu: kartu[0])),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _Kpi(kartu: kartu[1])),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _Kpi(kartu: kartu[2])),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _Kpi(kartu: kartu[3])),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.kartu});

  final (String, String, String) kartu;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kartu.$1,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.ink500,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            kartu.$2,
            style: AppTextStyles.displayWeight.copyWith(
              fontSize: 34,
              color: AppColors.burgundy700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            kartu.$3,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
          ),
        ],
      ),
    );
  }
}

class _PerluPerhatian extends StatelessWidget {
  const _PerluPerhatian({required this.data});

  final AdminData data;

  @override
  Widget build(BuildContext context) {
    final daftar = data.perluPerhatian;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_none,
                size: 20,
                color: AppColors.burgundy700,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(AppStrings.adminPerluPerhatian, style: AppTextStyles.h3),
              const Spacer(),
              Text(
                '${daftar.length}',
                style: AppTextStyles.label.copyWith(color: AppColors.ink500),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (daftar.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      AppStrings.adminSemuaAman,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.ink500),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final atlet in daftar.take(6))
              _BarisAtlet(atlet: atlet),
        ],
      ),
    );
  }
}

class _BarisAtlet extends StatelessWidget {
  const _BarisAtlet({required this.atlet});

  final AtletRingkas atlet;

  @override
  Widget build(BuildContext context) {
    final berat = atlet.beratTerakhir;
    final ringkas = [
      if (berat != null) '${Angka.kg(berat)} kg',
      if (atlet.jumlahCatatan > 0) '${atlet.jumlahCatatan} catatan',
    ].join(' · ');

    return InkWell(
      onTap: () => context.push(
        AppRoutes.adminAtletDetailPath(atlet.profil.uid),
      ),
      borderRadius: BorderRadius.circular(AppRadius.input),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            CircleAvatar(
            radius: 17,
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
                  [
                    atlet.catatanMasalah ?? '',
                    if (ringkas.isNotEmpty) ringkas,
                  ].where((e) => e.isNotEmpty).join(' · '),
                  style:
                      AppTextStyles.caption.copyWith(color: AppColors.ink500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }
}


/// Sebaran keadaan atlet dalam empat keranjang. Batangnya proporsional
/// terhadap jumlah atlet, jadi perbandingannya terbaca tanpa sumbu.
class _Distribusi extends StatelessWidget {
  const _Distribusi({required this.data});

  final AdminData data;

  @override
  Widget build(BuildContext context) {
    final total = data.totalAtlet;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.adminDistribusiJudul, style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.md),
          _BarisStatus(
            label: AppStrings.adminStatusDiAtasBatas,
            jumlah: data.jumlahDiAtasBatas,
            total: total,
            warna: AppColors.danger,
          ),
          const SizedBox(height: AppSpacing.sm),
          _BarisStatus(
            label: AppStrings.adminStatusSesuai,
            jumlah: data.jumlahSesuai,
            total: total,
            warna: AppColors.success,
          ),
          const SizedBox(height: AppSpacing.sm),
          _BarisStatus(
            label: AppStrings.adminStatusBelumCatatan,
            jumlah: data.jumlahBelumCatatan,
            total: total,
            warna: AppColors.ink300,
          ),
          const SizedBox(height: AppSpacing.sm),
          _BarisStatus(
            label: AppStrings.adminStatusBelumTarget,
            jumlah: data.jumlahBelumTarget,
            total: total,
            warna: AppColors.peach200,
          ),
        ],
      ),
    );
  }
}

class _BarisStatus extends StatelessWidget {
  const _BarisStatus({
    required this.label,
    required this.jumlah,
    required this.total,
    required this.warna,
  });

  final String label;
  final int jumlah;
  final int total;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final porsi = total == 0 ? 0.0 : jumlah / total;
    return Row(
      children: [
        SizedBox(
          width: 132,
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.cream100,
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: porsi,
              child: Container(
                decoration: BoxDecoration(
                  color: warna,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        SizedBox(
          width: 24,
          child: Text(
            '$jumlah',
            textAlign: TextAlign.right,
            style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Lima catatan terbaru lintas atlet. Mengetuk satu baris membuka detail
/// atlet yang mencatatnya.
class _Aktivitas extends StatelessWidget {
  const _Aktivitas({required this.data});

  final AdminData data;

  @override
  Widget build(BuildContext context) {
    final daftar = data.aktivitas;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.timeline,
                size: 20,
                color: AppColors.burgundy700,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(AppStrings.adminAktivitasJudul, style: AppTextStyles.h3),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (daftar.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                AppStrings.adminBelumAdaAktivitas,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            )
          else
            for (var i = 0; i < daftar.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              _BarisAktivitas(aktivitas: daftar[i]),
            ],
        ],
      ),
    );
  }
}

class _BarisAktivitas extends StatelessWidget {
  const _BarisAktivitas({required this.aktivitas});

  final Aktivitas aktivitas;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(
        AppRoutes.adminAtletDetailPath(aktivitas.uid),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    aktivitas.namaAtlet,
                    style: AppTextStyles.h3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppDate.panjang(aktivitas.tanggal),
                    style:
                        AppTextStyles.caption.copyWith(color: AppColors.ink500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              '${Angka.kg(aktivitas.berat)} ${AppStrings.satuanKg}',
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.burgundy700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _inisial(String nama) {
  final bersih = nama.trim();
  if (bersih.isEmpty) return '?';
  return bersih.substring(0, 1).toUpperCase();
}

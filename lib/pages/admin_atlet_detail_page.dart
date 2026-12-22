import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/angka.dart';
import '../core/utils/date_format.dart';
import '../core/utils/weight_math.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/gagal_muat.dart';
import '../features/admin/models/admin_data.dart';
import '../features/admin/presentation/admin_providers.dart';
import '../features/dashboard/presentation/widgets/tren_chart.dart';
import '../features/weight_log/models/weight_log.dart';
import '../features/weight_log/presentation/weight_log_providers.dart';

/// H11 Detail Atlet — dibuka dari daftar atlet (D30).
///
/// Read-only. Pengelola boleh membaca catatan dan target atlet (aturan
/// Firestore mengizinkan), tetapi tidak boleh menulis apa pun di sini —
/// menulis catatan tetap milik atlet.
class AdminAtletDetailPage extends ConsumerWidget {
  const AdminAtletDetailPage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(adminDataProvider);
    final lebar = MediaQuery.sizeOf(context).width;
    final padding = lebar >= AppBreakpoints.mobile
        ? AppSpacing.pageWeb
        : AppSpacing.pageMobile;

    return Scaffold(
      backgroundColor: AppColors.cream100,
      appBar: AppBar(
        title: const Text(AppStrings.adminDetailJudul),
        centerTitle: lebar >= AppBreakpoints.mobile,
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => GagalMuatHalaman(
          onCobaLagi: () => ref.invalidate(adminDataProvider),
        ),
        data: (isi) {
          AtletRingkas? atlet;
          for (final a in isi.atlet) {
            if (a.profil.uid == uid) {
              atlet = a;
              break;
            }
          }
          if (atlet == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xxl),
                child: Text(AppStrings.adminAtletTidakDitemukan),
              ),
            );
          }
          return _Isi(atlet: atlet, padding: padding);
        },
      ),
    );
  }
}

class _Isi extends ConsumerWidget {
  const _Isi({required this.atlet, required this.padding});

  final AtletRingkas atlet;
  final double padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(weightLogsProviderFor(atlet.profil.uid));

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(padding, padding, padding, AppSpacing.huge),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _KartuIdentitas(atlet: atlet),
              const SizedBox(height: AppSpacing.gap),
              _KartuTarget(atlet: atlet),
              const SizedBox(height: AppSpacing.gap),
              logs.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.xxl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => GagalMuatHalaman(
                  onCobaLagi: () =>
                      ref.invalidate(weightLogsProviderFor(atlet.profil.uid)),
                ),
                data: (daftar) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TrenChart(logs: daftar, batasBerat: atlet.batasBerat),
                    const SizedBox(height: AppSpacing.gap),
                    _KartuRiwayat(logs: daftar),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuIdentitas extends StatelessWidget {
  const _KartuIdentitas({required this.atlet});

  final AtletRingkas atlet;

  @override
  Widget build(BuildContext context) {
    final nama = atlet.profil.nama;
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.peach200.withValues(alpha: 0.7),
            child: Text(
              nama.isEmpty ? '?' : nama.substring(0, 1).toUpperCase(),
              style: AppTextStyles.h2.copyWith(color: AppColors.burgundy700),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: AppTextStyles.h2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  atlet.profil.email,
                  style:
                      AppTextStyles.caption.copyWith(color: AppColors.ink500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuTarget extends StatelessWidget {
  const _KartuTarget({required this.atlet});

  final AtletRingkas atlet;

  @override
  Widget build(BuildContext context) {
    if (!atlet.punyaTarget) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.adminTargetAtlet, style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.adminBelumAdaTargetAtlet,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
          ],
        ),
      );
    }

    final selisih = atlet.selisih;
    final sisa = atlet.sisaHari;
    final tanggal = atlet.tanggalTimbang;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.adminTargetAtlet, style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xxl,
            runSpacing: AppSpacing.md,
            children: [
              _Fakta(
                label: AppStrings.adminBeratTerakhir,
                nilai: atlet.beratTerakhir == null
                    ? '—'
                    : '${Angka.kg(atlet.beratTerakhir!)} kg',
              ),
              _Fakta(
                label: AppStrings.labelBatasBerat,
                nilai: atlet.batasBerat == null
                    ? '—'
                    : '${Angka.kg(atlet.batasBerat!)} kg',
              ),
              _Fakta(
                label: AppStrings.adminSelisih,
                nilai: selisih == null ? '—' : WeightMath.labelSelisih(selisih),
              ),
              _Fakta(
                label: AppStrings.adminSisaHari,
                nilai: sisa == null ? '—' : '$sisa hari',
              ),
              if (tanggal != null)
                _Fakta(
                  label: AppStrings.labelTanggalTimbang,
                  nilai: AppDate.panjang(tanggal),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fakta extends StatelessWidget {
  const _Fakta({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.ink500,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          nilai,
          style: AppTextStyles.label.copyWith(
            color: AppColors.burgundy700,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _KartuRiwayat extends StatelessWidget {
  const _KartuRiwayat({required this.logs});

  final List<WeightLog> logs;

  @override
  Widget build(BuildContext context) {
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
              Text(AppStrings.adminRiwayatCatatan, style: AppTextStyles.h3),
              const Spacer(),
              Text(
                '${logs.length}',
                style: AppTextStyles.label.copyWith(color: AppColors.ink500),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (logs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(
                AppStrings.adminBelumAdaCatatan,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
              ),
            )
          else
            for (var i = 0; i < logs.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              _BarisCatatan(log: logs[i]),
            ],
        ],
      ),
    );
  }
}

class _BarisCatatan extends StatelessWidget {
  const _BarisCatatan({required this.log});

  final WeightLog log;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppDate.panjang(log.tanggal),
                  style: AppTextStyles.body,
                ),
                if (log.punyaCatatan) ...[
                  const SizedBox(height: 2),
                  Text(
                    log.catatan!,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.ink500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            '${Angka.kg(log.berat)} ${AppStrings.satuanKg}',
            style: AppTextStyles.label.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.burgundy700,
            ),
          ),
        ],
      ),
    );
  }
}

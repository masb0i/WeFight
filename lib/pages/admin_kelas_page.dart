import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_nav.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_text_styles.dart';
import '../core/utils/angka.dart';
import '../core/utils/validators.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/app_scaffold.dart';
import '../core/widgets/app_snackbar.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/gagal_muat.dart';
import '../features/admin/models/admin_data.dart';
import '../features/admin/presentation/admin_providers.dart';
import '../features/kelas_berat/models/kelas_berat.dart';
import '../features/kelas_berat/presentation/kelas_berat_providers.dart';

/// H10 Kelas Berat — data acuan yang diisi pengelola (D29).
///
/// Kelas di sini adalah **isian cepat** untuk atlet: memilih kelas akan
/// mengisi batas berat di halaman Target Timbang. Nilainya disalin ke target,
/// bukan dirujuk, jadi mengubah kelas tidak mengubah target atlet yang sudah
/// ada.
class AdminKelasPage extends ConsumerWidget {
  const AdminKelasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kelas = ref.watch(kelasBeratProvider);
    final adminData = ref.watch(adminDataProvider).asData?.value;
    final lebar = MediaQuery.sizeOf(context).width;
    final padding = lebar >= AppBreakpoints.mobile
        ? AppSpacing.pageWeb
        : AppSpacing.pageMobile;

    final daftar = kelas.asData?.value ?? const <KelasBerat>[];
    final urutanBaru = daftar.isEmpty
        ? 0
        : daftar.map((k) => k.urutan).reduce((a, b) => a > b ? a : b) + 1;

    return AppScaffold(
      index: 2,
      destinations: adminDestinations,
      title: AppStrings.adminKelasJudul,
      showFab: false,
      actions: [
        IconButton(
          tooltip: AppStrings.adminKelasTambah,
          icon: const Icon(Icons.add),
          onPressed: () => _bukaDialog(context, ref, urutanBaru: urutanBaru),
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
            child: kelas.when(
              loading: () => const Padding(
                padding: EdgeInsets.only(top: AppSpacing.huge),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => GagalMuatHalaman(
                onCobaLagi: () => ref.invalidate(kelasBeratProvider),
              ),
              data: (isi) => isi.isEmpty
                  ? _Kosong(
                      onTambah: () => _bukaDialog(
                        context,
                        ref,
                        urutanBaru: urutanBaru,
                        namaLain: _namaLain(isi),
                      ),
                    )
                  : _Daftar(
                      daftar: isi,
                      pemakai: _hitungPemakai(adminData, isi),
                      onUbah: (k) => _bukaDialog(
                        context,
                        ref,
                        awal: k,
                        namaLain: _namaLain(isi, kecualiId: k.id),
                      ),
                      onHapus: (k) => _konfirmasiHapus(context, ref, k),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// Jumlah atlet yang batas beratnya sama dengan batas kelas ini.
  ///
  /// Dicocokkan lewat angka, bukan rujukan: kelas menyalin nilainya ke target
  /// atlet, jadi inilah satu-satunya cara yang jujur menghitungnya.
  Map<String, int> _hitungPemakai(AdminData? data, List<KelasBerat> kelas) {
    if (data == null) return const {};
    final hasil = <String, int>{};
    for (final k in kelas) {
      hasil[k.id] = data.atlet
          .where((a) => a.batasBerat != null && (a.batasBerat! - k.batasKg).abs() < 0.001)
          .length;
    }
    return hasil;
  }

  List<String> _namaLain(List<KelasBerat> kelas, {String? kecualiId}) {
    return kelas
        .where((k) => k.id != kecualiId)
        .map((k) => k.nama.trim().toLowerCase())
        .toList();
  }

  Future<void> _bukaDialog(
    BuildContext context,
    WidgetRef ref, {
    KelasBerat? awal,
    int urutanBaru = 0,
    List<String> namaLain = const [],
  }) async {
    final hasil = await showDialog<KelasBerat>(
      context: context,
      builder: (_) => _DialogKelas(
        awal: awal,
        urutan: urutanBaru,
        namaLain: namaLain,
      ),
    );
    if (hasil == null || !context.mounted) return;

    try {
      await ref.read(kelasBeratRepositoryProvider).simpan(hasil);
      if (context.mounted) AppSnackBar.sukses(context, AppStrings.adminKelasTersimpan);
    } catch (_) {
      if (context.mounted) AppSnackBar.galat(context, AppStrings.adminKelasGagal);
    }
  }

  Future<void> _konfirmasiHapus(
    BuildContext context,
    WidgetRef ref,
    KelasBerat kelas,
  ) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.cream200,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        title: const Text(AppStrings.adminKelasHapusJudul),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${kelas.nama} — ${Angka.kg(kelas.batasKg)} kg',
              style: AppTextStyles.h3,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.adminKelasHapusPesan,
              style: AppTextStyles.body.copyWith(color: AppColors.ink500),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.batal),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.hapus),
          ),
        ],
      ),
    );

    if (setuju != true || !context.mounted) return;

    try {
      await ref.read(kelasBeratRepositoryProvider).hapus(kelas.id);
      if (context.mounted) AppSnackBar.sukses(context, AppStrings.adminKelasTerhapus);
    } catch (_) {
      if (context.mounted) AppSnackBar.galat(context, AppStrings.adminKelasGagal);
    }
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong({required this.onTambah});

  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: EmptyState(
        icon: Icons.fitness_center_outlined,
        title: AppStrings.adminKelasKosongJudul,
        message: AppStrings.adminKelasKosongPesan,
        primaryLabel: AppStrings.adminKelasTambah,
        onPrimary: onTambah,
      ),
    );
  }
}

class _Daftar extends StatelessWidget {
  const _Daftar({
    required this.daftar,
    required this.pemakai,
    required this.onUbah,
    required this.onHapus,
  });

  final List<KelasBerat> daftar;
  final Map<String, int> pemakai;
  final void Function(KelasBerat) onUbah;
  final void Function(KelasBerat) onHapus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.adminKelasSubjudul,
          style: AppTextStyles.body.copyWith(color: AppColors.ink500),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < daftar.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                _Baris(
                  kelas: daftar[i],
                  jumlahPemakai: pemakai[daftar[i].id] ?? 0,
                  onUbah: () => onUbah(daftar[i]),
                  onHapus: () => onHapus(daftar[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris({
    required this.kelas,
    required this.jumlahPemakai,
    required this.onUbah,
    required this.onHapus,
  });

  final KelasBerat kelas;
  final int jumlahPemakai;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.peach200.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 18,
              color: AppColors.burgundy700,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kelas.nama,
                  style: AppTextStyles.h3,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Batas ${Angka.kg(kelas.batasKg)} kg · '
                  '${jumlahPemakai == 0 ? AppStrings.adminKelasBelumDipakai : AppStrings.adminKelasDipakai(jumlahPemakai)}',
                  style:
                      AppTextStyles.caption.copyWith(color: AppColors.ink500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: AppStrings.ubah,
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onUbah,
          ),
          IconButton(
            tooltip: AppStrings.hapus,
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: onHapus,
          ),
        ],
      ),
    );
  }
}

/// Dialog tambah/ubah. Mengembalikan [KelasBerat] lewat `Navigator.pop`,
/// atau null bila dibatalkan.
class _DialogKelas extends StatefulWidget {
  const _DialogKelas({
    this.awal,
    required this.urutan,
    this.namaLain = const [],
  });

  final KelasBerat? awal;
  final int urutan;

  /// Nama kelas lain (huruf kecil), untuk menolak nama ganda.
  final List<String> namaLain;

  @override
  State<_DialogKelas> createState() => _DialogKelasState();
}

class _DialogKelasState extends State<_DialogKelas> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _batas;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.awal?.nama ?? '');
    _batas = TextEditingController(
      text: widget.awal == null ? '' : Angka.kg(widget.awal!.batasKg),
    );
  }

  @override
  void dispose() {
    _nama.dispose();
    _batas.dispose();
    super.dispose();
  }

  String? _validasiNama(String? nilai) {
    final dasar = Validators.namaKelas(nilai);
    if (dasar != null) return dasar;
    final bersih = (nilai ?? '').trim().toLowerCase();
    if (widget.namaLain.contains(bersih)) {
      return AppStrings.validasiNamaKelasGanda;
    }
    return null;
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final batas = Angka.parseKg(_batas.text);
    if (batas == null) return;

    Navigator.of(context).pop(
      KelasBerat(
        id: widget.awal?.id ?? '',
        nama: _nama.text.trim(),
        batasKg: batas,
        urutan: widget.awal?.urutan ?? widget.urutan,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mengubah = widget.awal != null;

    return AlertDialog(
      backgroundColor: AppColors.cream200,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      title: Text(mengubah ? AppStrings.ubahKelas : AppStrings.adminKelasTambah),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _nama,
                label: AppStrings.labelNamaKelas,
                hint: AppStrings.hintNamaKelas,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: _validasiNama,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _batas,
                label: AppStrings.labelBatasKelas,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                validator: Validators.batasKelas,
                onFieldSubmitted: (_) => _simpan(),
              ),
            ],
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

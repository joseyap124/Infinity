// =============================================================================
// KEPT (dulu INFINITY) - Personal Finance Manager (Flutter, Android, offline)
// -----------------------------------------------------------------------------
// Satu library Dart yang dipecah per bagian: setiap `part 'src/NN_*.dart'` di
// bawah ini masuk ke library ini, jadi semua bagian saling akses.
//
// Kebutuhan:
//   - Flutter dan paket dikunci di tool/versions.env (Flutter 3.47.6).
//   - Proyek Android dibuat oleh tool/ci_setup.sh dan tool/setup_android.py
//     (tidak ada pubspec.yaml atau folder android di repo). Panduan: README.md
//
// Fitur: multi-akun, multi mata uang, transfer, kategori & sub-kategori,
// anggaran (global, per kategori, khusus), aman dibelanjakan hari ini dengan
// ritme, transaksi berulang, cicilan, target tabungan, statistik dan
// rekap, backup/restore terenkripsi, kunci PIN +
// biometrik, catat otomatis dari notifikasi bank/e-wallet, baca struk offline,
// dan widget layar utama.
// =============================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture, kIsWeb;
import 'package:flutter/material.dart' hide Text;
// Text bawaan dipakai lewat m.Text; Text milik app (47_bahasa.dart) menerjemahkan isinya.
import 'package:flutter/material.dart' as m show Text;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
// NOTIF-IMPORTS-BEGIN
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
// NOTIF-IMPORTS-END
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
// STORAGE-IMPORTS-BEGIN
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// STORAGE-IMPORTS-END
// BIO-IMPORTS-BEGIN
import 'package:local_auth/local_auth.dart' as la;
// BIO-IMPORTS-END
// WIDGET-IMPORTS-BEGIN
import 'package:home_widget/home_widget.dart';

part 'src/01_design_tokens.dart';
part 'src/02_format_parsing.dart';
part 'src/03_date_helpers.dart';
part 'src/04_enums.dart';
part 'src/05_models.dart';
part 'src/06_platform_penyimpanan_terenkripsi_biometr.dart';
part 'src/07_store_seluruh_data_logika_bisnis.dart';
part 'src/08_notifikasi.dart';
part 'src/09_app_shell.dart';
part 'src/10_shared_ui.dart';
part 'src/11_salin_tempel_struk.dart';
part 'src/12_aksi_transaksi.dart';
part 'src/13_tab_1_beranda.dart';
part 'src/14_tab_2_riwayat.dart';
part 'src/15_tab_3_statistik.dart';
part 'src/16_tab_4_lainnya.dart';
part 'src/17_form_transaksi_berulang_template.dart';
part 'src/18_detail_transaksi.dart';
part 'src/19_kalkulator.dart';
part 'src/20_halaman_akun.dart';
part 'src/21_halaman_kategori.dart';
part 'src/22_halaman_anggaran.dart';
part 'src/23_halaman_transaksi_berulang.dart';
part 'src/24_halaman_template.dart';
part 'src/25_halaman_mata_uang_kurs.dart';
part 'src/26_halaman_notifikasi.dart';
part 'src/27_halaman_catat_otomatis_dari_notifikasi.dart';
part 'src/28_pin.dart';
part 'src/29_halaman_backup_pulihkan.dart';
part 'src/30_import_dari_money_manager.dart';
part 'src/31_utang_piutang_target_tabungan.dart';
part 'src/32_ekspor_excel_ringkasan_bulanan.dart';
part 'src/33_aman_dibelanjakan_insight.dart';
part 'src/34_riwayat_akun.dart';
part 'src/36_kekayaan_bersih.dart';
part 'src/37_acara.dart';
part 'src/38_catatan_error.dart';
part 'src/39_kesehatan_data.dart';
part 'src/40_panduan_bantuan.dart';
part 'src/41_rekap_tahunan.dart';
part 'src/42_rekap_saran_bulanan.dart';
part 'src/43_rencana_pengaturan.dart';
part 'src/44_golongan_pengeluaran.dart';
part 'src/45_ikon_kartun.dart';
part 'src/46_kesehatan_backup.dart';
part 'src/47_bahasa.dart';
part 'src/48_terjemahan_en.dart';
part 'src/49_terjemahan_zh.dart';
part 'src/50_pilih_banyak.dart';
part 'src/51_bagikan_ringkasan.dart';
part 'src/52_cicilan.dart';
part 'src/53_fitur.dart';
part 'src/54_ikon_flat.dart';
part 'src/55_maskot.dart';
part 'src/56_ritme_budget.dart';
part 'src/57_kalender_heat.dart';
part 'src/58_rekap_cerita.dart';
part 'src/59_tunda_beli.dart';
part 'src/60_log_tangkapan.dart';
part 'src/61_data_terkunci.dart';
part 'src/62_laporan_pdf.dart';
part 'src/64_kalender_kalau.dart';
part 'src/66_tinjauan_mingguan.dart';
part 'src/67_logo_gerak.dart';
part 'src/68_pratinjau_web.dart';
part 'src/69_transaksi_kategori.dart';
part 'src/70_dari_notifikasi.dart';
part 'src/71_teks_flutter.dart';
// WIDGET-IMPORTS-END

void main() {
  // Semua error dicatat ke file lokal (Lainnya → Laporan error), supaya bug di
  // HP keluarga bisa dilacak walau app lama tidak diupdate.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      ErrorLog.record(details.exception, details.stack, source: 'flutter');
    };
    ui.PlatformDispatcher.instance.onError = (error, stack) {
      ErrorLog.record(error, stack, source: 'platform');
      return true;
    };
    ErrorWidget.builder = friendlyErrorWidget;
    await ErrorLog.init();
    await initializeDateFormatting('id_ID', null);
    await initializeDateFormatting('en_US', null);
    await initializeDateFormatting('zh_CN', null);
    runApp(const InfinityApp());
  }, (error, stack) => ErrorLog.record(error, stack, source: 'zone'));
}

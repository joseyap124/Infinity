part of '../main.dart';

// Teks bawaan Flutter dalam bahasa aplikasi (v7.11.0): pemilih tanggal dan jam,
// menu Salin/Tempel, dan label tombol yang dibacakan TalkBack. Sampai v7.10
// semuanya Inggris dan minggunya mulai hari Minggu.
//
// Sengaja tidak memakai paket flutter_localizations: ia mengunci versi intl dan
// membawa puluhan bahasa. Isinya dibaca lewat [tr] setiap kali dipakai, jadi
// ikut berganti begitu bahasa aplikasinya diganti.

const List<LocalizationsDelegate<dynamic>> kKeptLocalizations = [
  _KeptMaterialDelegate(),
  _KeptWidgetsDelegate(),
];

class _KeptMaterialDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _KeptMaterialDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const KeptMaterialLocalizations());

  @override
  bool shouldReload(_KeptMaterialDelegate old) => false;
}

class _KeptWidgetsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const _KeptWidgetsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(const KeptWidgetsLocalizations());

  @override
  bool shouldReload(_KeptWidgetsDelegate old) => false;
}

class KeptMaterialLocalizations extends DefaultMaterialLocalizations {
  const KeptMaterialLocalizations();

  // ------------------------------------------------------------- tanggal

  /// Senin, sama dengan "Minggu ini" dan kalender di Riwayat.
  @override
  int get firstDayOfWeekIndex => DateTime.monday;

  @override
  List<String> get narrowWeekdays => dfmt('E').dateSymbols.NARROWWEEKDAYS;

  @override
  String formatMonthYear(DateTime date) => dfmt('MMMM yyyy').format(date);

  @override
  String formatMediumDate(DateTime date) => dfmt('EEE, d MMM').format(date);

  @override
  String formatFullDate(DateTime date) =>
      dfmt('EEEE, d MMMM yyyy').format(date);

  @override
  String formatShortDate(DateTime date) => dfmt('d MMM yyyy').format(date);

  @override
  String formatShortMonthDay(DateTime date) => dfmt('d MMM').format(date);

  /// Saat tanggalnya diketik: tanggal dulu, kecuali 中文 yang tahunnya dulu.
  /// Bawaan Flutter bulan dulu, jadi 3/12 terbaca 12 Maret.
  bool get _yearFirst => gLang.value == AppLang.zh;

  @override
  String formatCompactDate(DateTime date) =>
      DateFormat(_yearFirst ? 'yyyy/MM/dd' : 'dd/MM/yyyy').format(date);

  @override
  String get dateHelpText =>
      _yearFirst ? 'yyyy/mm/dd' : tr('hh/bb/tttt');

  @override
  DateTime? parseCompactDate(String? inputString) {
    final n = [
      for (final p in (inputString ?? '').trim().split(RegExp(r'[/.\- ]+')))
        int.tryParse(p)
    ];
    if (n.length != 3 || n.contains(null)) return null;
    final y = _yearFirst ? n[0]! : n[2]!;
    final m = n[1]!;
    final d = _yearFirst ? n[2]! : n[0]!;
    if (y < 1000 || y > 9999) return null;
    final date = DateTime(y, m, d);
    // DateTime menggeser 31/02 jadi 3 Maret; itu salah ketik, bukan tanggal.
    return date.month == m && date.day == d ? date : null;
  }

  @override
  String get datePickerHelpText => tr('Pilih tanggal');
  @override
  String get dateInputLabel => tr('Tulis tanggalnya');
  @override
  String get unspecifiedDate => tr('Tanggal');
  @override
  String get invalidDateFormatLabel => tr('Tanggal tidak dikenali.');
  @override
  String get dateOutOfRangeLabel => tr('Di luar tanggal yang bisa dipilih.');
  @override
  String get calendarModeButtonLabel => tr('Pilih dari kalender');
  @override
  String get inputDateModeButtonLabel => tr('Tulis tanggalnya');
  @override
  String get selectYearSemanticsLabel => tr('Pilih tahun');
  @override
  String get currentDateLabel => tr('Hari ini');
  @override
  String get selectedDateLabel => tr('Terpilih');
  @override
  String get nextMonthTooltip => tr('Bulan berikutnya');
  @override
  String get previousMonthTooltip => tr('Bulan sebelumnya');

  // ----------------------------------------------------------------- jam

  /// Selalu 24 jam, sama dengan jam di seluruh aplikasi.
  @override
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) =>
      TimeOfDayFormat.HH_colon_mm;

  @override
  String formatTimeOfDay(TimeOfDay timeOfDay,
          {bool alwaysUse24HourFormat = false}) =>
      super.formatTimeOfDay(timeOfDay, alwaysUse24HourFormat: true);

  @override
  String get timePickerDialHelpText => tr('Pilih jam');
  @override
  String get timePickerInputHelpText => tr('Tulis jamnya');
  @override
  String get timePickerHourLabel => tr('Jam');
  @override
  String get timePickerMinuteLabel => tr('Menit');
  @override
  String get timePickerHourModeAnnouncement => tr('Pilih jam');
  @override
  String get timePickerMinuteModeAnnouncement => tr('Pilih menit');
  @override
  String get invalidTimeLabel => tr('Jamnya tidak valid');
  @override
  String get dialModeButtonLabel => tr('Pilih dari jam bundar');
  @override
  String get inputTimeModeButtonLabel => tr('Tulis jamnya');

  // -------------------------------------------------------------- tombol

  @override
  String get okButtonLabel => 'OK';
  @override
  String get cancelButtonLabel => tr('Batal');
  @override
  String get closeButtonLabel => tr('Tutup');
  @override
  String get closeButtonTooltip => tr('Tutup');
  @override
  String get continueButtonLabel => tr('Lanjut');
  @override
  String get saveButtonLabel => tr('Simpan');
  @override
  String get backButtonTooltip => tr('Kembali');
  @override
  String get clearButtonTooltip => tr('Kosongkan');
  @override
  String get deleteButtonTooltip => tr('Hapus');
  @override
  String get moreButtonTooltip => tr('Pilihan');
  @override
  String get showMenuTooltip => tr('Pilihan');
  @override
  String get searchFieldLabel => tr('Cari');
  @override
  String get refreshIndicatorSemanticLabel => tr('Muat ulang');

  // ------------------------------------------------- dibacakan TalkBack

  @override
  String get modalBarrierDismissLabel => tr('Tutup');
  @override
  String get menuDismissLabel => tr('Tutup menu');
  @override
  String get popupMenuLabel => tr('Menu');
  @override
  String get dialogLabel => tr('Dialog');
  @override
  String get alertDialogLabel => tr('Dialog');
  @override
  String get bottomSheetLabel => tr('Lembar bawah');
  @override
  String get scrimLabel => tr('Latar');
  @override
  String scrimOnTapHint(String modalRouteContentName) =>
      tr('Tutup {0}', [modalRouteContentName]);
  @override
  String tabLabel({required int tabIndex, required int tabCount}) =>
      tr('Tab {0} dari {1}', [tabIndex, tabCount]);
  @override
  String get expandedIconTapHint => tr('Ciutkan');
  @override
  String get collapsedIconTapHint => tr('Buka rincian');
  @override
  String get expansionTileExpandedHint => tr('ketuk dua kali untuk menciutkan');
  @override
  String get expansionTileCollapsedHint => tr('ketuk dua kali untuk membuka');
  @override
  String get expansionTileExpandedTapHint => tr('Ciutkan');
  @override
  String get expansionTileCollapsedTapHint => tr('Buka rincian');
  @override
  String get expandedHint => tr('Diciutkan');
  @override
  String get collapsedHint => tr('Dibuka');
  @override
  String remainingTextFieldCharacterCount(int remaining) =>
      tr('Sisa {0} karakter', [remaining]);

  // --------------------------------------------------- menu teks terpilih

  @override
  String get copyButtonLabel => tr('Salin');
  @override
  String get cutButtonLabel => tr('Potong');
  @override
  String get pasteButtonLabel => tr('Tempel');
  @override
  String get selectAllButtonLabel => tr('Pilih semua');
  @override
  String get scanTextButtonLabel => tr('Pindai teks');
  @override
  String get lookUpButtonLabel => tr('Cari arti');
  @override
  String get searchWebButtonLabel => tr('Cari di web');
  @override
  String get shareButtonLabel => tr('Bagikan');
}

class KeptWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const KeptWidgetsLocalizations();

  @override
  String get reorderItemUp => tr('Pindah ke atas');
  @override
  String get reorderItemDown => tr('Pindah ke bawah');
  @override
  String get reorderItemLeft => tr('Pindah ke kiri');
  @override
  String get reorderItemRight => tr('Pindah ke kanan');
  @override
  String get reorderItemToStart => tr('Pindah ke paling awal');
  @override
  String get reorderItemToEnd => tr('Pindah ke paling akhir');
  @override
  String get copyButtonLabel => tr('Salin');
  @override
  String get cutButtonLabel => tr('Potong');
  @override
  String get pasteButtonLabel => tr('Tempel');
  @override
  String get selectAllButtonLabel => tr('Pilih semua');
  @override
  String get lookUpButtonLabel => tr('Cari arti');
  @override
  String get searchWebButtonLabel => tr('Cari di web');
  @override
  String get shareButtonLabel => tr('Bagikan');
}

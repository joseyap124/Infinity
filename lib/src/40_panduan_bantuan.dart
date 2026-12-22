part of '../main.dart';

// =============================================================================
// PANDUAN PERTAMA KALI + BANTUAN / FAQ
// Untuk keluarga & teman yang memasang Infinity tanpa bisa bertanya langsung.
// =============================================================================

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.store, required this.onDone});
  final AppStore store;
  final VoidCallback onDone;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  int _index = 0;
  static const _count = 4;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  void _next() {
    if (_index == _count - 1) {
      widget.onDone();
    } else {
      _pages.nextPage(
          duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    }
  }

  Widget _page({
    required IconData icon,
    required Color color,
    required String title,
    required String body,
    List<Widget> actions = const [],
    bool logo = false,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (logo)
            const AnimatedKeptLogo(size: 104)
          else
            CatIcon(icon: icon, color: color, size: 96),
          const SizedBox(height: 20),
          Text(title,
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, color: C.carbon)),
          const SizedBox(height: 12),
          Text(body,
              style: TextStyle(fontSize: 15, height: 1.45, color: C.muted)),
          const SizedBox(height: 20),
          for (final a in actions) ...[a, const SizedBox(height: 10)],
        ],
      ),
    );
  }

  Widget _action(String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.onDone,
                child: const Text('Lewati'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) {
                  // Papan ketik dari kolom saldo tidak ikut ke halaman lain.
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _index = i);
                },
                children: [
                  _page(
                    logo: true,
                    icon: Icons.savings_rounded,
                    color: C.accentDark,
                    title: 'Selamat datang di Kept',
                    body:
                        'Catatan keuangan yang sepenuhnya offline: data hanya ada di HP ini, '
                        'terenkripsi, dan aplikasi tidak punya izin internet.\n\nCatat pemasukan, '
                        'pengeluaran, dan transfer. Beranda menunjukkan sisa jatah hari ini dan '
                        'hal yang perlu perhatian.',
                  ),
                  _page(
                    icon: Icons.account_balance_wallet_rounded,
                    color: C.blueDark,
                    title: 'Isi akun & saldo',
                    body:
                        'Isi saldo yang ada sekarang. Boleh dikosongkan dan diisi nanti.',
                    actions: [StartBalances(store: store)],
                  ),
                  _page(
                    icon: Icons.notifications_active_rounded,
                    color: C.amberDark,
                    title: 'Catat otomatis (opsional)',
                    body:
                        'Kept bisa membaca notifikasi bank & e-wallet (GoPay, BCA, SeaBank, '
                        'dll.) lalu mencatat transaksinya. Notifikasi dibaca di HP ini saja.\n\nDi '
                        'Android 13+, aktifkan sekali, lalu buka Info aplikasi → ⋮ → Izinkan '
                        'setelan terbatas, dan aktifkan lagi. Panduannya ada di halaman Catat '
                        'otomatis.',
                    actions: [
                      _action('Buka catat otomatis', Icons.bolt_rounded,
                          () => _push(AutoCapturePage(store: store))),
                    ],
                  ),
                  _page(
                    icon: Icons.lock_rounded,
                    color: C.income,
                    title: 'Amankan & backup',
                    body:
                        'Pasang PIN (bisa pakai sidik jari). Atur kata sandi backup supaya '
                        'backup harian di folder Download terkunci, lalu simpan salinannya ke '
                        'Google Drive seminggu sekali.\n\nKalau aplikasi dihapus atau HP rusak, '
                        'data hanya bisa kembali dari backup.',
                    actions: [
                      _action('Pasang PIN', Icons.pin_rounded,
                          () => _push(SecurityPage(store: store))),
                      _action('Atur kata sandi backup', Icons.backup_rounded,
                          () => _push(BackupPage(store: store))),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? C.accentDark : C.line,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                        backgroundColor: C.accentDark,
                        minimumSize: const Size(120, 48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18))),
                    child: Text(_index == _count - 1 ? 'Mulai' : 'Lanjut'),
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

/// Halaman kedua panduan awal (v7.11.0): saldo tiap akun diketik di tempat dan
/// langsung tersimpan. Dulu halaman ini hanya teks, dan pengguna baru harus
/// membuka tiap akun satu per satu di halaman Akun & dompet.
class StartBalances extends StatefulWidget {
  const StartBalances({super.key, required this.store});
  final AppStore store;

  @override
  State<StartBalances> createState() => _StartBalancesState();
}

class _StartBalancesState extends State<StartBalances> {
  AppStore get store => widget.store;
  final _ctrls = <String, TextEditingController>{};
  final _focus = <String, FocusNode>{};

  @override
  void initState() {
    super.initState();
    _sync();
    store.addListener(_onStore);
  }

  @override
  void dispose() {
    store.removeListener(_onStore);
    for (final c in _ctrls.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _onStore() {
    if (mounted) setState(_sync);
  }

  /// Saldo hanya bisa diketik di sini selama akunnya belum punya transaksi.
  /// Sesudah itu (panduan dibuka lagi dari Bantuan) mengubahnya perlu pilihan
  /// "catat transaksi" atau "ubah saldo awal", jadi lewat edit akun.
  bool _typable(Account a) =>
      a.type != AccountType.credit &&
      a.initialBalance >= 0 &&
      !store.accountHasTx(a.id);

  double _typed(Account a) =>
      parseAmount(_ctrls[a.id]!.text, decimals: hasDecimals(a.currency));

  /// Samakan kolom dengan data, mis. sesudah akunnya diubah lewat edit akun.
  void _sync() {
    for (final a in store.accounts) {
      final c = _ctrls.putIfAbsent(a.id, TextEditingController.new);
      _focus.putIfAbsent(a.id, FocusNode.new);
      if (_typed(a) != a.initialBalance) {
        c.text = a.initialBalance <= 0
            ? ''
            : amountToInput(a.initialBalance, a.currency);
      }
    }
  }

  void _edit([Account? a]) => showSheet<void>(
      context, AccountEditorSheet(store: store, account: a));

  void _nextField(Account a) {
    final typable = store.accounts.where(_typable).toList();
    final i = typable.indexWhere((x) => x.id == a.id);
    if (i >= 0 && i + 1 < typable.length) {
      _focus[typable[i + 1].id]!.requestFocus();
    } else {
      _focus[a.id]!.unfocus();
    }
  }

  Widget _field(Account a) {
    final dec = hasDecimals(a.currency);
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w));
    return Semantics(
      label: tr('Saldo {0}', [a.name]),
      child: TextField(
        controller: _ctrls[a.id],
        focusNode: _focus[a.id],
        keyboardType: TextInputType.numberWithOptions(decimal: dec),
        inputFormatters: [AmountFormatter(decimals: dec)],
        textInputAction: TextInputAction.next,
        onEditingComplete: () => _nextField(a),
        onChanged: (_) => store.setInitialBalance(a.id, _typed(a)),
        // Tanpa jarak huruf: "125.000.000" masih utuh di layar 360 dp.
        style: TextStyle(
            fontSize: 15,
            letterSpacing: 0,
            color: C.carbon,
            fontFeatures: kTabular),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: C.bg,
          hintText: '0',
          hintStyle: TextStyle(color: C.muted),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Text(currencySymbol(a.currency),
                style: TextStyle(fontSize: 15, color: C.muted)),
          ),
          prefixIconConstraints: const BoxConstraints(),
          contentPadding: const EdgeInsets.fromLTRB(0, 14, 10, 14),
          border: border(C.line, 1),
          enabledBorder: border(C.line, 1),
          focusedBorder: border(C.accentDark, 2),
        ),
      ),
    );
  }

  Widget _row(Account a, double fieldWidth) {
    final balance = store.balanceOf(a.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _edit(a),
              borderRadius: BorderRadius.circular(14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    CatIcon(
                        icon: a.type.icon,
                        art: a.type.art,
                        color: a.colorValue,
                        size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: C.carbon)),
                          Text(a.type.label,
                              style: TextStyle(fontSize: 12, color: C.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: fieldWidth,
            child: _typable(a)
                ? _field(a)
                : Text(money(balance, a.currency),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFeatures: kTabular,
                        color: balance < 0 ? C.redDark : C.carbon)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fieldWidth = MediaQuery.sizeOf(context).width < 400 ? 136.0 : 160.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TxGroup(
          dividerIndent: 14,
          children: [for (final a in store.accounts) _row(a, fieldWidth)],
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _edit,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Tambah akun',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: m.Text.rich(
                TextSpan(
                  text: '${tr('Total')} ',
                  style: TextStyle(fontSize: 13, color: C.muted),
                  children: [
                    TextSpan(
                        text: money(store.netWorthIDR),
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFeatures: kTabular,
                            color: C.carbon)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
            'Nama akun yang memuat nama aplikasinya ("GoPay", "BCA") membuat catat otomatis bisa menebak akunnya. Ketuk nama akun untuk mengubahnya.',
            style: TextStyle(fontSize: 13, height: 1.45, color: C.muted)),
      ],
    );
  }
}

/// Langkah pindah HP (dipakai di Bantuan dan Backup & Pulihkan).
const List<String> kMoveSteps = [
  'Di HP lama: Beranda → gerigi → Backup & pindah HP. Atur kata sandi '
  'backup kalau belum, lalu ketuk "Simpan ke Google Drive…" (atau "Backup '
  'sekarang" lalu kirim file .infb dari folder Download/Infinity ke HP '
  'baru).',
  'Di HP baru: pasang APK Kept versi terbaru dari halaman Releases.',
  'Buka Kept → Beranda → gerigi → Backup & pindah HP → "Pulihkan dari file", pilih file .infb, masukkan kata sandi backup.',
  'Atur ulang PIN, sidik jari, dan izin Catat otomatis di HP baru (setelan '
  'keamanan sengaja tidak ikut backup).',
  'Cek saldo tiap akun. Kalau sudah cocok, data di HP lama boleh dihapus.',
];

/// [kMoveSteps] bernomor.
class MoveSteps extends StatelessWidget {
  const MoveSteps({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < kMoveSteps.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: C.accent.withValues(alpha: 0.2),
                  child: Text('${i + 1}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: C.accentDark)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(kMoveSteps[i],
                      style: const TextStyle(fontSize: 13, height: 1.35)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Faq {
  const _Faq(this.q, this.a);
  final String q;
  final String a;
}

const List<_Faq> _faqs = [
  _Faq('Kenapa namanya sekarang Kept?',
      'Infinity berganti nama jadi Kept sejak v7.4.0, dengan logo toples koin: uang yang kamu simpan. Datamu, PIN, dan pengaturan tetap sama, dan versi baru dipasang di atas versi lama seperti biasa. Folder backup sengaja tetap Download/Infinity supaya backup lama tetap ditemukan.'),
  _Faq('Apa arti "Sisa jatah hari ini"?',
      'Kalau anggaran bulanan diatur: sisa anggaran dibagi sisa hari. Kalau belum: saldo e-wallet, tunai, dan bank, dikurangi tagihan kartu kredit, setoran target tabungan, dan tagihan berulang sampai akhir bulan keuangan, lalu dibagi sisa hari. Tagihan berulang sudah disisihkan sejak awal, jadi saat tercatat di hari jatuh temponya tidak memotong sisa jatah hari itu lagi. Ketuk kartunya untuk melihat rinciannya. Akun tabungan bisa dikecualikan lewat edit akun.'),
  _Faq('Beli sesuatu yang disengaja, apa harus membuat hari itu "lewat jatah"?',
      'Tidak. Di form Catat pengeluaran, ketuk baris Detail lalu nyalakan "Di luar jatah harian". Transaksinya tetap tercatat dan tetap mengurangi sisa anggaran, tapi tidak dihitung ke jatah hari itu, jadi hari itu tidak berstatus lewat jatah. Karena uangnya memang keluar, jatah hari-hari berikutnya turun sedikit, dibagi ke sisa hari.'),
  _Faq('Anggaran, target, dan tagihan pindah ke mana?',
      'Ke Rencana (menu bawah), dibagi jadi empat tab di atas: Anggaran, Tagihan (termasuk kartu kredit), Cicilan, dan Target. Titik merah di Tagihan berarti ada yang jatuh tempo dalam 3 hari. Kartu di Beranda bisa kamu atur sendiri lewat Beranda → gerigi → Preferensi → Atur beranda.'),
  _Faq('Transaksi mana saja yang membentuk angka satu kategori?',
      'Ketuk baris kategorinya di Statistik, atau di Rencana → Anggaran → Per kategori. Halamannya berisi total, anggarannya kalau ada, dan semua transaksinya per hari. Chip di atas daftar menyaring sub-kategori, panah kiri dan kanan pindah periode. Belanja yang dibagi ke beberapa kategori hanya dihitung bagiannya; nominal utuhnya ditulis di bawahnya.'),
  _Faq('Ganti minggu, bulan, atau tahun di Statistik',
      'Ketuk tombol di samping judul Statistik (misalnya "Bulanan") lalu pilih Mingguan, Bulanan, atau Tahunan. Panah kiri dan kanan di bawahnya pindah ke periode sebelum atau sesudahnya. Tab Kategori, Tren, Aset, dan Kalender di bawah ringkasan mengganti isi halaman.'),
  _Faq('Bisa mencatat untuk tanggal ke depan?',
      'Bisa, sampai 60 hari ke depan: pilih tanggalnya di form Catat. Transaksinya langsung menambah atau mengurangi saldo, tapi baru masuk statistik dan anggaran periode tanggalnya. Cocok untuk gaji yang cair tanggal 1 tapi sudah mau dicatat tanggal 31.'),
  _Faq('Bulan mulai tanggal gajian',
      'Beranda → gerigi → Preferensi → Awal bulan keuangan (atau Rencana → '
      'Anggaran → Atur). Misalnya gajian tanggal 25: "Oktober" dihitung 25 Sep '
      'sampai 24 Okt. Berlaku untuk anggaran, jatah harian, Statistik bulanan, '
      'rekap & saran, dan filter "Bulan ini". Kalender di Riwayat tetap bulan '
      'kalender.'),
  _Faq('Saldo di Kept beda dengan saldo sebenarnya',
      'Kept hanya tahu yang dicatat, jadi isi saldo yang lupa dicatat membuat saldonya kurang. Kalau form Catat memperingatkan saldonya kurang padahal uangnya memang sudah keluar, ketuk "Tetap simpan". Untuk menyamakannya: Beranda → gerigi → Akun & dompet, ketuk akunnya, isi saldo yang sebenarnya, lalu pilih dicatat sebagai transaksi atau cukup mengubah saldo awal.'),
  _Faq('Form Catat tertutup sebelum disimpan',
      'Isiannya masih ada. Ketuk "Lanjutkan" di pesan yang muncul di bawah; pesannya tampil 8 detik. Setelah menyimpan, pesannya menyebut kategori dan akunnya. Kalau salah, ketuk "Ubah".'),
  _Faq('Memilih kategori lebih cepat',
      'Di atas tombol angka ada lima kategori yang paling sering kamu pakai. Ketuk salah satunya untuk mengganti kategori, atau "Semua" untuk daftar lengkap: grup di kiri, sub-nya di kanan. Tahan kategori di deretan itu untuk menyematkannya (pin) supaya selalu muncul. Chip nominal yang biasa dipakai bisa dinyalakan di Beranda → gerigi → Preferensi → Fitur → Nominal biasa.'),
  _Faq('Kategori terisi sendiri',
      'Kalau judul yang sama (mis. "Kopi Kenangan") sudah minimal 2 kali kamu taruh di kategori yang sama, Kept memilih kategori itu otomatis, termasuk untuk notifikasi. Kategori yang kamu pilih sendiri tidak pernah ditimpa.'),
  _Faq('Cara mencari transaksi',
      'Di Riwayat, ketuk ikon kaca pembesar di samping judul. Ketik beberapa kata sekaligus (semua harus cocok): "kopi gopay". Saring nominal dengan ">50rb", "<20000", ">=1jt". Pakai pilihan di bawah kolom cari untuk jenis dan waktu. Total hasil tampil di atas daftar. Tombol X menutup pencarian.'),
  _Faq('Satu belanja, beberapa kategori',
      'Di form Catat, ketuk baris Detail lalu "Bagi ke beberapa kategori", kemudian tambah kategori dan isi nominalnya. Baris pertama otomatis berisi sisanya, jadi totalnya selalu sama dengan nominal transaksi. Di Riwayat tetap satu transaksi; di Statistik dan Anggaran masuk ke kategori masing-masing.'),
  _Faq('Huruf terlalu kecil',
      'Beranda → gerigi → Preferensi → Tampilan → Ukuran huruf: Besar atau Sangat besar. Ini dikalikan dengan ukuran huruf HP, dibatasi supaya tampilan tidak berantakan.'),
  _Faq('Catat otomatis tidak jalan',
      '1) Pastikan izin akses notifikasi aktif (Beranda → gerigi → Preferensi → Catat otomatis). Di Android 13+ perlu "Izinkan setelan terbatas" di Info aplikasi. 2) Di Xiaomi/Oppo/Vivo/Realme, atur Baterai Kept ke "Tanpa batasan" dan izinkan Mulai otomatis. 3) Beri nama akun yang memuat nama aplikasinya ("GoPay", "BCA"). 4) Notifikasi yang tidak yakin akunnya masuk ke kartu "Dari Notifikasi" di Beranda untuk dicek. Kartunya memuat 3 terbaru; ketuk "Semua" untuk sisanya.'),
  _Faq('Nominal dari notifikasi salah',
      'Pembacaan notifikasi memakai pola umum dan bisa meleset untuk format bank tertentu. Koreksi transaksinya, lalu kirim contoh teks notifikasinya (tanpa nomor rekening) ke yang merawat Kept supaya polanya diperbaiki.'),
  _Faq('Bagaimana backup bekerja?',
      // Angka 14 ditulis langsung (bukan $kKeepBackups) supaya kalimatnya bisa
      // diterjemahkan; ada tes yang mencocokkannya.
      'Setiap hari (kalau ada perubahan) Kept menyimpan backup ke Download/Infinity, 14 terakhir disimpan, dan file itu tetap ada walau aplikasi dihapus. Dengan kata sandi backup, file berformat .infb terkunci AES-256 dan ikut menyimpan foto struk; tanpa kata sandi itu tidak bisa dibuka siapa pun. Simpan juga salinannya seminggu sekali: ketuk "Simpan ke Google Drive…", lalu pilih Drive di layar simpan Android. Unggahnya dikerjakan aplikasi Drive, Kept tetap tanpa internet, dan Kept mengingatkan kalau sudah lewat 7 hari.'),
  _Faq('Perbarui aplikasi tanpa kehilangan data',
      'Pasang APK versi baru langsung di atas versi lama. Jangan uninstall dulu: uninstall menghapus semua data di HP.'),
  _Faq('Lupa PIN', kForgotPin),
  _Faq('Kurs mata uang asing',
      'Kurs tidak diperbarui otomatis karena Kept tidak memakai internet. Cek '
      'kurs di aplikasi bank atau bi.go.id sebulan sekali, lalu ubah di '
      'Beranda → gerigi → Preferensi → Mata uang & kurs. Kalau kurs sudah '
      'lebih dari 30 hari, muncul pengingat di Beranda.'),
  _Faq('Kenapa tidak ada sinkron cloud atau login bank?',
      'Supaya data keuangan tidak pernah keluar dari HP. Untuk cadangan, pakai backup terkunci ke Google Drive.'),
  _Faq('Ada yang aneh atau error',
      'Buka Beranda → gerigi → Cek kesehatan data untuk mencari transaksi dobel atau kategori hilang. Untuk error, buka Beranda → gerigi → Laporan error, simpan ke Download, lalu kirim filenya.'),
];

class HelpPage extends StatelessWidget {
  const HelpPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: pageBar('Bantuan'),
      body: ListView(
        padding: pagePad(context, 32),
        children: [
          const Center(child: AnimatedKeptLogo(size: 88)),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Pindah HP'),
                const SizedBox(height: 6),
                const MoveSteps(),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              children: [
                for (final f in _faqs)
                  Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(f.q,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.a,
                            style: TextStyle(
                                fontSize: 13, height: 1.4, color: C.muted)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => OnboardingPage(
                    store: store,
                    onDone: () => Navigator.of(context).pop()))),
            icon: const Icon(Icons.slideshow_rounded),
            label: const Text('Lihat lagi panduan awal'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20))),
          ),
        ],
      ),
    );
  }
}

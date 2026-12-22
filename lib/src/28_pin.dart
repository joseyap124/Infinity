part of '../main.dart';

// =============================================================================
// PIN
// =============================================================================

/// Keypad PIN 4 digit. [onComplete] mengembalikan pesan error atau null (lolos).
class PinPad extends StatefulWidget {
  const PinPad(
      {super.key,
      required this.title,
      this.subtitle,
      required this.onComplete});

  final String title;
  final String? subtitle;
  final String? Function(String pin) onComplete;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  String? _error;

  void _tap(String k) {
    HapticFeedback.selectionClick();
    if (k == '⌫') {
      if (_pin.isNotEmpty) {
        setState(() => _pin = _pin.substring(0, _pin.length - 1));
      }
      return;
    }
    if (_pin.length >= 4) return;
    setState(() {
      _pin += k;
      _error = null;
    });
    if (_pin.length == 4) {
      final entered = _pin;
      final err = widget.onComplete(entered);
      if (!mounted) return;
      if (err != null) HapticFeedback.heavyImpact();
      setState(() {
        _pin = '';
        _error = err;
      });
    }
  }

  Widget _key(String k) {
    if (k.isEmpty) return const Expanded(child: SizedBox(height: 64));
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: C.surface,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _tap(k),
            child: SizedBox(
              height: 64,
              child: Center(
                child: k == '⌫'
                    ? Icon(Icons.backspace_outlined,
                        semanticLabel: tr('Hapus'))
                    : Text(k,
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PinLogo(),
          const SizedBox(height: 12),
          Text(widget.title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(widget.subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(color: C.muted)),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 4; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? C.accentDark : Colors.transparent,
                    border: Border.all(color: C.accentDark, width: 2),
                  ),
                ),
            ],
          ),
          SizedBox(
            height: 32,
            child: Center(
              child: Text(_error ?? '',
                  style: TextStyle(
                      color: C.redDark, fontWeight: FontWeight.w600)),
            ),
          ),
          for (final r in rows) Row(children: [for (final k in r) _key(k)]),
        ],
      ),
    );
  }
}

/// Toples Kept di atas layar PIN. Kanvas logo punya tepi kosong lebar, jadi
/// bagian atas dan bawahnya dipotong supaya layar PIN tetap muat di HP pendek.
class PinLogo extends StatelessWidget {
  const PinLogo({super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: const Alignment(0, 0.22),
        heightFactor: 0.62,
        child: KeptLogo(size: 104, dark: C.isDark),
      );
}

/// Jawaban "Lupa PIN", sama di layar PIN dan di Bantuan (v7.11.0). PIN sengaja
/// tidak punya jalan pintas.
const String kForgotPin =
    'Kalau sidik jari atau wajah aktif, buka Kept dengan itu, lalu ganti PIN di Beranda → gerigi → Preferensi → Keamanan.\n\n'
    'Kalau tidak aktif, PIN tidak bisa dibuka. Jalan satu-satunya: pastikan ada backup di Download/Infinity atau Google Drive, hapus data aplikasi (Info aplikasi → Penyimpanan → Hapus data), lalu pulihkan dari backup itu. Yang dicatat sesudah backup terakhir ikut hilang.';

/// Kunci yang menutup seluruh aplikasi saat kembali dari latar belakang
/// (v7.8.1). null di [appLock] berarti tidak terkunci.
class AppLock {
  const AppLock(
      {required this.pin, required this.onUnlocked, this.biometric = false});
  final String pin;
  final bool biometric;
  final VoidCallback onUnlocked;
}

final ValueNotifier<AppLock?> appLock = ValueNotifier<AppLock?>(null);

/// Lama di latar belakang sebelum PIN diminta lagi.
const Duration kLockAfter = Duration(seconds: 30);

/// Apakah PIN perlu diminta saat aplikasi kembali dibuka.
bool lockOnResume(
        {required String? pin,
        required DateTime? pausedAt,
        required DateTime now}) =>
    pin != null && pausedAt != null && now.difference(pausedAt) >= kLockAfter;

/// Dipasang di atas Navigator lewat `MaterialApp.builder`, jadi halaman,
/// lembar, dan dialog yang sedang terbuka ikut tertutup layar PIN. Dulu layar
/// PIN hanya mengganti isi halaman pertama: kalau aplikasi ditinggal di halaman
/// lain, halaman itu tetap terbuka dan bisa dipakai tanpa PIN.
///
/// Isi di bawahnya disembunyikan, bukan dibuang, supaya form yang sedang diisi
/// masih utuh setelah PIN dimasukkan.
class LockGate extends StatelessWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLock?>(
      valueListenable: appLock,
      child: child,
      builder: (context, lock, child) => Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: lock != null,
            child: ExcludeFocus(excluding: lock != null, child: child!),
          ),
          if (lock != null)
            // Messenger sendiri: pesan singkat dari halaman yang tersembunyi
            // (judul transaksi, nominal) tidak muncul di layar PIN.
            ScaffoldMessenger(
              child: PinLockScreen(
                pin: lock.pin,
                biometric: lock.biometric,
                onUnlocked: lock.onUnlocked,
              ),
            ),
        ],
      ),
    );
  }
}

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({
    super.key,
    required this.pin,
    required this.onUnlocked,
    this.biometric = false,
  });
  final String pin;
  final VoidCallback onUnlocked;
  final bool biometric;

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  int _wrong = 0;
  DateTime? _lockedUntil;
  bool _bioAvailable = false;

  /// Penjelasan "Lupa PIN" menggantikan tombol angka di layar yang sama. Bukan
  /// lembar atau dialog, karena [LockGate] berada di atas Navigator.
  bool _forgot = false;

  @override
  void initState() {
    super.initState();
    if (widget.biometric) _initBio();
  }

  Future<void> _initBio() async {
    final ok = await Biometric.available();
    if (!mounted) return;
    setState(() => _bioAvailable = ok);
    if (ok) await _tryBio();
  }

  Future<void> _tryBio() async {
    final ok = await Biometric.authenticate();
    if (ok && mounted) widget.onUnlocked();
  }

  /// Maksimal 5 kali salah, lalu jeda 30 detik.
  String? _check(String p) {
    final until = _lockedUntil;
    if (until != null && DateTime.now().isBefore(until)) {
      final sec = until.difference(DateTime.now()).inSeconds + 1;
      return tr('Terlalu banyak salah. Coba lagi dalam {0} detik.', [sec]);
    }
    if (p == widget.pin) {
      widget.onUnlocked();
      return null;
    }
    _wrong++;
    if (_wrong >= 5) {
      _wrong = 0;
      _lockedUntil = DateTime.now().add(const Duration(seconds: 30));
      return 'Salah 5 kali. Tunggu 30 detik.';
    }
    return tr('PIN salah ({0} kesempatan lagi)', [5 - _wrong]);
  }

  Widget _help() => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PinLogo(),
            const SizedBox(height: 12),
            const Text('Lupa PIN',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text(kForgotPin,
                style: TextStyle(fontSize: 14, height: 1.45, color: C.muted)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_forgot)
                  _help()
                else
                  PinPad(
                    title: 'Masukkan PIN',
                    subtitle: 'Kept terkunci',
                    onComplete: _check,
                  ),
                if (_bioAvailable) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _tryBio,
                    icon: const Icon(Icons.fingerprint_rounded, size: 28),
                    label: const Text('Pakai sidik jari / wajah',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => setState(() => _forgot = !_forgot),
                  child: Text(_forgot ? 'Kembali ke PIN' : 'Lupa PIN?',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PinSetupPage extends StatefulWidget {
  const PinSetupPage({super.key});

  @override
  State<PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends State<PinSetupPage> {
  String? _first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: pageBar('Atur PIN'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: PinPad(
            title: _first == null ? 'Buat PIN baru' : 'Ulangi PIN',
            subtitle: _first == null
                ? '4 angka, jangan pakai tanggal lahir'
                : 'Masukkan PIN yang sama sekali lagi',
            onComplete: (p) {
              if (_first == null) {
                setState(() => _first = p);
                return null;
              }
              if (p != _first) {
                setState(() => _first = null);
                return 'PIN tidak sama, ulangi dari awal';
              }
              Navigator.of(context).pop(p);
              return null;
            },
          ),
        ),
      ),
    );
  }
}

class PinVerifyPage extends StatelessWidget {
  const PinVerifyPage({super.key, required this.pin});
  final String pin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: pageBar('Verifikasi PIN'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: PinPad(
            title: 'Masukkan PIN lama',
            onComplete: (p) {
              if (p == pin) {
                Navigator.of(context).pop(true);
                return null;
              }
              return 'PIN salah';
            },
          ),
        ),
      ),
    );
  }
}

class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key, required this.store});
  final AppStore store;

  /// Sidik jari yang sudah bisa membuka Kept juga cukup untuk mengganti PIN.
  /// Dulu selalu diminta PIN lama, jadi yang lupa PIN tetap buntu walau bisa
  /// masuk dengan sidik jari.
  Future<bool> _verify(BuildContext context) async {
    final pin = store.settings.pin;
    if (pin == null) return true;
    if (store.settings.biometric &&
        await Biometric.available() &&
        await Biometric.authenticate()) {
      return true;
    }
    if (!context.mounted) return false;
    final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => PinVerifyPage(pin: pin)));
    return ok == true;
  }

  Future<void> _setPin(BuildContext context) async {
    if (!await _verify(context)) return;
    if (!context.mounted) return;
    final p = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const PinSetupPage()));
    if (p == null || !context.mounted) return;
    store.setPin(p);
    snack(context, 'PIN aktif ✅');
  }

  Future<void> _removePin(BuildContext context) async {
    if (!await _verify(context)) return;
    if (!context.mounted) return;
    store.setPin(null);
    snack(context, 'PIN dinonaktifkan');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: pageBar('Keamanan'),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final active = store.settings.pin != null;
          return ListView(
            padding: pagePad(context, 32),
            children: [
              AppCard(
                child: Row(
                  children: [
                    CatIcon(
                        icon: active
                            ? Icons.lock_rounded
                            : Icons.lock_open_rounded,
                        color: active ? C.accent : C.muted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(active ? 'PIN aktif' : 'PIN nonaktif',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16)),
                          Text(
                              'Aplikasi minta PIN saat dibuka, dan saat kembali setelah 30 detik di latar belakang.',
                              style: TextStyle(fontSize: 12.5, color: C.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: store.settings.biometric && active,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: const Text('Buka dengan sidik jari / wajah',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text(
                          active
                              ? 'PIN tetap bisa dipakai sebagai cadangan'
                              : 'Pasang PIN dulu untuk mengaktifkan',
                          style:
                              TextStyle(fontSize: 12.5, color: C.muted)),
                      onChanged: active
                          ? (v) async {
                              if (v) {
                                if (!await Biometric.available()) {
                                  if (context.mounted) {
                                    snack(context,
                                        'Sidik jari/wajah belum terdaftar di HP ini, atau tidak didukung.');
                                  }
                                  return;
                                }
                                if (!await Biometric.authenticate()) return;
                              }
                              store.updateSettings((x) => x.biometric = v);
                            }
                          : null,
                    ),
                    SwitchListTile(
                      value: store.settings.secureScreen,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: const Text('Mode layar aman',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text(
                          'Isi aplikasi disembunyikan di daftar aplikasi terbaru dan screenshot diblokir',
                          style: TextStyle(fontSize: 12.5, color: C.muted)),
                      onChanged: (v) =>
                          store.updateSettings((x) => x.secureScreen = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                  'Data keuangan disimpan terenkripsi di HP ini (kunci di Android Keystore). PIN ikut tersimpan di penyimpanan terenkripsi itu dan tidak ikut ke file backup. Tidak ada data yang dikirim ke internet.',
                  style: TextStyle(fontSize: 12.5, color: C.muted)),
              const SizedBox(height: 16),
              PrimaryButton(
                label: active ? 'Ganti PIN' : 'Pasang PIN',
                icon: Icons.lock_rounded,
                onPressed: () => _setPin(context),
              ),
              if (active) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _removePin(context),
                  style: TextButton.styleFrom(foregroundColor: C.redDark),
                  child: const Text('Nonaktifkan PIN'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

part of '../main.dart';

// =============================================================================
// APP SHELL
// =============================================================================

/// Pilihan tampilan dari setelan, format "mode:aksen", mis. "system:0".
final ValueNotifier<String> themePref = ValueNotifier<String>('system:0');

/// Ukuran huruf pilihan di app (Beranda → gerigi → Preferensi → Tampilan).
final ValueNotifier<double> appTextScale = ValueNotifier<double>(1.0);

/// Batas ukuran huruf efektif (HP x app). Di atas ini tata letak mulai
/// berdesakan, jadi dibatasi.
const double kMaxTextScale = 1.4;

/// Ukuran huruf HP dikali pilihan di app.
class _MulTextScaler extends TextScaler {
  const _MulTextScaler(this.base, this.factor);
  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is _MulTextScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}

String themeKey(AppSettings s) => '${s.themeMode}:${s.accentIndex}';

class InfinityApp extends StatefulWidget {
  const InfinityApp({super.key, this.home = const RootPage()});

  /// Diganti hanya di tes, supaya bungkus aplikasi (tema, kunci PIN, tombol
  /// kembali) bisa diuji tanpa membaca penyimpanan HP.
  final Widget home;

  @override
  State<InfinityApp> createState() => _InfinityAppState();
}

class _InfinityAppState extends State<InfinityApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    themePref.addListener(_apply);
    appLock.addListener(_syncSystemBack);
    C.isDark = _wantDark();
    C.accentIndex = _wantAccent();
  }

  @override
  void dispose() {
    themePref.removeListener(_apply);
    appLock.removeListener(_syncSystemBack);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _apply();

  /// Tombol kembali saat terkunci: aplikasi ke latar belakang. Tanpa ini
  /// halaman yang tersembunyi di bawah layar PIN ikut tertutup dan isian
  /// form-nya hilang. Observer ini didaftarkan sebelum milik WidgetsApp, jadi
  /// ditanya lebih dulu.
  @override
  Future<bool> didPopRoute() async {
    if (appLock.value == null) return false;
    await SystemNavigator.pop();
    return true;
  }

  bool _canPop = false;

  /// Sama dengan bawaan WidgetsApp (memberi tahu Android apakah aplikasi
  /// menangani tombol kembali), ditambah: saat terkunci jawabannya selalu
  /// tidak, termasuk untuk gestur kembali Android 14 ke atas.
  bool _onNavigation(NavigationNotification n) {
    _canPop = n.canHandlePop;
    _syncSystemBack();
    return true;
  }

  void _syncSystemBack() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.detached) return;
    SystemNavigator.setFrameworkHandlesBack(appLock.value == null && _canPop);
  }

  bool _wantDark() {
    final sys = WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    final mode = themePref.value.split(':').first;
    return mode == 'dark' || (mode == 'system' && sys);
  }

  int _wantAccent() {
    final parts = themePref.value.split(':');
    return parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
  }

  /// Warna C.* dibaca langsung oleh banyak widget, jadi saat tema berganti
  /// semua elemen dibangun ulang.
  void _apply() {
    final dark = _wantDark();
    final acc = _wantAccent();
    if ((dark == C.isDark && acc == C.accentIndex) || !mounted) {
      return;
    }
    C.isDark = dark;
    C.accentIndex = acc;
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
    setState(() {});
  }

  ThemeData _theme() {
    final dark = C.isDark;
    final scheme = ColorScheme.fromSeed(
      seedColor: C.accent,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: C.accentDark,
      onPrimary: Colors.white,
      error: C.redDark,
      surface: C.surface,
      onSurface: C.carbon,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: C.bg,
      canvasColor: C.surface,
      dividerColor: C.line,
      // Menu titik tiga dan menu pilihan (v7.7.0): latar kartu dan bayangan,
      // bukan abu kehijauan bawaan Material 3.
      popupMenuTheme: PopupMenuThemeData(
        color: C.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // Tautan teks seragam (v7.6.0): 14, semibold, warna aksen tua.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle:
              const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      dialogTheme: DialogThemeData(backgroundColor: C.surface),
      // Bawaannya hijau keabuan (surfaceContainerHigh), beda sendiri.
      datePickerTheme: DatePickerThemeData(
        backgroundColor: C.surface,
        surfaceTintColor: Colors.transparent,
        dividerColor: C.line,
        headerForegroundColor: C.carbon,
        weekdayStyle: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w500, color: C.muted),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: C.surface,
        dialBackgroundColor: C.bg,
        hourMinuteColor: WidgetStateColor.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? C.accent.withValues(alpha: 0.18)
                : C.bg),
        entryModeIconColor: C.muted,
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: C.surface),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: C.toast,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        actionTextColor: const Color(0xFF7CFC8A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kept',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      localizationsDelegates: kKeptLocalizations,
      onNavigationNotification: _onNavigation,
      builder: (context, child) => ValueListenableBuilder<double>(
        valueListenable: appTextScale,
        builder: (context, f, _) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: _MulTextScaler(mq.textScaler, f)
                  .clamp(minScaleFactor: 0.85, maxScaleFactor: kMaxTextScale),
            ),
            child: LockGate(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              C.isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: C.isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: C.surface,
          systemNavigationBarIconBrightness:
              C.isDark ? Brightness.light : Brightness.dark,
        ),
        child: widget.home,
      ),
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> with WidgetsBindingObserver {
  final AppStore store = AppStore();
  int _tab = 0;

  /// Terkunci sejak aplikasi dibuka: layar PIN menggantikan isi halaman ini.
  /// Kunci saat kembali dari latar belakang memakai [appLock].
  bool _locked = false;
  bool get _isLocked => _locked || appLock.value != null;
  bool _splashDone = false;
  DateTime? _pausedAt;
  Timer? _notifDebounce;
  Timer? _capturePoll;
  Timer? _syncPoll;
  DateTime? _lastSaveWarn;
  StreamSubscription<Uri?>? _widgetSub;
  TxType? _pendingWidgetAction;
  QuickAction? _pendingQuick;
  StreamSubscription<QuickAction>? _quickSub;
  bool? _quickShown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    await store.load();
    if (store.dataLocked) return;
    if (kIsWeb) applyWebPreview(store, Uri.base.queryParameters);
    await _afterLoad();
  }

  Future<void> _retryLoad() async {
    await store.retryLoad();
    if (!store.dataLocked && mounted) await _afterLoad();
  }

  Future<void> _freshStart() async {
    await store.startFresh();
    if (!store.dataLocked && mounted) await _afterLoad();
  }

  Future<void> _afterLoad() async {
    await Receipts.init();
    Receipts.cleanup(store.transactions);
    await Notifier.instance.init();
    if (store.settings.notifEnabled) {
      unawaited(Notifier.instance.requestPermission());
    }
    themePref.value = themeKey(store.settings);
    appTextScale.value = store.settings.textScale;
    gIconStyle.value = store.settings.iconStyle;
    gLang.value = langOf(store.settings.lang);
    store.onSaveFailed = () {
      final now = DateTime.now();
      final last = _lastSaveWarn;
      if (!mounted || (last != null && now.difference(last).inSeconds < 30)) {
        return;
      }
      _lastSaveWarn = now;
      snack(context,
          'Perubahan terakhir GAGAL disimpan. Buka gerigi di Beranda, Laporan error, lalu kirim Jejak penyimpanan.');
    };
    store.addListener(_syncTheme);
    store.addListener(_scheduleNotifications);
    store.addListener(_syncCaptureConfig);
    _syncCaptureConfig();
    _scheduleNotifications();
    unawaited(NativeBridge.setSecure(store.settings.secureScreen));
    await _ingestCaptures(quiet: true);
    unawaited(store.backupToDownloads());
    // Saat app terbuka, cek notifikasi bank/e-wallet baru setiap 20 detik.
    _capturePoll = Timer.periodic(
        const Duration(seconds: 20), (_) => _ingestCaptures());
    // Kalau ada salinan Infinity lain yang menulis, ambil perubahannya cepat.
    _syncPoll = Timer.periodic(const Duration(seconds: 5),
        (_) => unawaited(store.syncIfChangedElsewhere()));
    _widgetSub = HomeWidgetBridge.clicks().listen(_handleWidgetUri);
    final launch = await HomeWidgetBridge.initialLaunch();
    if (!mounted) return;
    setState(() => _locked = store.settings.pin != null);
    _handleWidgetUri(launch);
    _quickSub = Notifier.instance.actions.listen(_handleQuick);
    final qa = await Notifier.instance.launchAction();
    if (!mounted) return;
    _handleQuick(qa);
    final warning = store.loadWarning;
    if (warning != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) snack(context, warning);
      });
    }
  }

  /// Setiap data berubah (dengan jeda kecil): jadwal notifikasi, widget, dan
  /// mode layar aman diperbarui.
  void _scheduleNotifications() {
    _notifDebounce?.cancel();
    _notifDebounce = Timer(const Duration(milliseconds: 800), () {
      unawaited(
          Notifier.instance.replaceSchedule(store.plannedNotifications()));
      unawaited(HomeWidgetBridge.update(store.widgetData()));
      unawaited(NativeBridge.setSecure(store.settings.secureScreen));
      _syncQuickBar();
    });
  }

  void _syncTheme() {
    themePref.value = themeKey(store.settings);
    appTextScale.value = store.settings.textScale;
    gIconStyle.value = store.settings.iconStyle;
    final lang = langOf(store.settings.lang);
    if (gLang.value != lang) {
      gLang.value = lang;
      // Semua teks dibaca ulang dengan bahasa baru, tanpa menutup halaman yang terbuka.
      WidgetsBinding.instance.addPostFrameCallback((_) => rebuildAllApp());
    }
  }

  /// Pintasan tidak bergantung pada saklar pengingat: cukup setelannya aktif
  /// dan izin notifikasi Android diberikan.
  void _syncQuickBar() {
    final want = store.settings.quickBar;
    if (_quickShown == want) return;
    _quickShown = want;
    if (want) {
      unawaited(() async {
        await Notifier.instance.requestPermission();
        await NativeBridge.showQuickBar();
      }());
    } else {
      unawaited(NativeBridge.hideQuickBar());
    }
  }


  /// Tombol pintasan di panel notifikasi.
  void _handleQuick(QuickAction? action) {
    if (action == null) return;
    if (_isLocked && store.settings.pin != null) {
      _pendingQuick = action;
      return;
    }
    _runQuick(action);
  }

  void _runQuick(QuickAction action) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    switch (action.id) {
      case 'qb_quick':
        // Tampilkan ulang supaya kolom balasan di notifikasi bersih lagi.
        unawaited(NativeBridge.showQuickBar());
        final text = action.input?.trim() ?? '';
        final t = text.isEmpty ? null : store.quickExpense(text);
        if (t == null) {
          snack(context, 'Nominal tidak terbaca. Contoh: 25rb kopi');
          _openFromWidget(TxType.expense);
        } else {
          setState(() => _tab = 0);
          snack(context,
              tr('Tercatat: {0} {1} dari {2}', [t.title, money(t.amount), store.accountName(t.accountId)]));
        }
      case 'qb_add':
        _openFromWidget(TxType.expense);
      case 'qb_history':
        setState(() => _tab = 1);
      case 'qb_search':
        setState(() => _tab = 1);
        WidgetsBinding.instance.addPostFrameCallback(
            (_) => historySearchRequest.value++);
      case 'qb_template':
        setState(() => _tab = 0);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TemplatesPage(store: store)));
        });
    }
  }

  Future<void> _ingestCaptures({bool quiet = false}) async {
    if (!store.loaded || store.settings.captureMode == 'off') return;
    // Pilihan tombol di notifikasi dan notifikasi baru; antrean native
    // dikosongkan setelah hasilnya benar-benar tertulis.
    final r = await store.syncNativeCaptures();
    if (r.fetched == 0 || !mounted) return;
    if (quiet && r.auto == 0 && r.waiting <= 0 && r.buttons == 0) return;
    if (r.buttons > 0) {
      snack(context, tr('{0} transaksi dicatat dari tombol notifikasi ✅', [r.buttons]));
    } else if (r.auto > 0) {
      snack(context, tr('{0} transaksi tercatat otomatis dari notifikasi ✅', [r.auto]));
    } else if (r.waiting > 0) {
      snack(context,
          tr('{0} transaksi dari notifikasi menunggu dicek di Beranda', [r.waiting]));
    }
  }

  String? _lastCaptureConfig;

  /// Kirim pengaturan notifikasi bertombol ke native kalau berubah
  /// (mode, saklar, atau bahasa).
  void _syncCaptureConfig() {
    if (!store.loaded) return;
    final json = store.captureConfigJson();
    if (json == _lastCaptureConfig) return;
    _lastCaptureConfig = json;
    unawaited(NativeBridge.setCaptureConfig(json));
  }

  /// Tombol widget: infinity://add?type=expense|income|transfer
  void _handleWidgetUri(Uri? uri) {
    if (uri == null) return;
    // Ikon notifikasi pintasan: infinity://history | search | template
    final quick = switch (uri.host) {
      'history' => 'qb_history',
      'search' => 'qb_search',
      'template' => 'qb_template',
      _ => null,
    };
    if (quick != null) {
      _handleQuick(QuickAction(quick));
      return;
    }
    if (uri.host != 'add') return;
    final type = switch (uri.queryParameters['type']) {
      'income' => TxType.income,
      'transfer' => TxType.transfer,
      _ => TxType.expense,
    };
    if (_isLocked && store.settings.pin != null) {
      _pendingWidgetAction = type;
      return;
    }
    _openFromWidget(type);
  }

  void _openFromWidget(TxType type) {
    setState(() => _tab = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) openTxForm(context, store, type: type);
    });
  }

  void _lockNow() {
    final pin = store.settings.pin;
    if (pin == null || _isLocked) return;
    appLock.value = AppLock(
        pin: pin,
        biometric: store.settings.biometric,
        onUnlocked: _unlock);
  }

  void _unlock() {
    appLock.value = null;
    if (!mounted) return;
    setState(() => _locked = false);
    final pending = _pendingWidgetAction;
    _pendingWidgetAction = null;
    if (pending != null) _openFromWidget(pending);
    final quick = _pendingQuick;
    _pendingQuick = null;
    if (quick != null) _runQuick(quick);
  }

  @override
  void dispose() {
    _notifDebounce?.cancel();
    _capturePoll?.cancel();
    _syncPoll?.cancel();
    _widgetSub?.cancel();
    _quickSub?.cancel();
    store.removeListener(_syncTheme);
    store.removeListener(_syncCaptureConfig);
    store.removeListener(_scheduleNotifications);
    WidgetsBinding.instance.removeObserver(this);
    store.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _pausedAt ??= DateTime.now();
      unawaited(store.flush());
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (!store.loaded) return;
      unawaited(store.syncIfChangedElsewhere());
      final created = store.processRecurring();
      _quickShown = null; // tampilkan ulang kalau sempat digeser hilang
      _scheduleNotifications();
      unawaited(_ingestCaptures());
      unawaited(store.backupToDownloads());
      if (lockOnResume(
          pin: store.settings.pin,
          pausedAt: pausedAt,
          now: DateTime.now())) {
        _lockNow();
      }
      if (created > 0 && mounted) {
        snack(context, tr('{0} transaksi berulang otomatis tercatat', [created]));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        // Data ada tapi gagal dibuka: jangan mulai kosong diam-diam.
        if (store.dataLocked) {
          return DataLockedScreen(onRetry: _retryLoad, onFresh: _freshStart);
        }
        // Data belum terbaca: layar polos senada splash bawaan Android
        // (krem, atau gelap kalau HP memakai mode gelap).
        if (!store.loaded) {
          return ColoredBox(color: systemSplashBg(context));
        }
        // Animasi pembuka sesuai pilihan: sekali saja (bawaan), tiap buka, atau mati.
        final sm = store.settings.splashMode;
        final showSplash = !_splashDone &&
            (sm == 'always' || (sm == 'once' && !store.settings.splashSeen));
        if (showSplash) {
          return AnimatedSplash(
              quick: sm == 'always',
              look: splashLook(dark: C.isDark),
              onDone: () {
                setState(() => _splashDone = true);
                if (!store.settings.splashSeen) {
                  store.updateSettings((s) => s.splashSeen = true);
                }
              });
        }
        // Panduan singkat untuk install baru.
        if (!store.settings.onboarded) {
          return OnboardingPage(
              store: store,
              onDone: () => store.updateSettings((s) => s.onboarded = true));
        }
        final pin = store.settings.pin;
        if (_locked && pin != null) {
          return PinLockScreen(
            pin: pin,
            biometric: store.settings.biometric,
            onUnlocked: _unlock,
          );
        }
        return HomeTabs(
            store: store,
            tab: _tab,
            onTab: (i) => setState(() => _tab = i));
      },
    );
  }
}

/// Empat tab utama dengan bar bawahnya. Tab yang aktif dipegang pemiliknya,
/// karena notifikasi dan widget juga memindahkannya.
class HomeTabs extends StatefulWidget {
  const HomeTabs(
      {super.key, required this.store, required this.tab, required this.onTab});

  final AppStore store;
  final int tab;
  final ValueChanged<int> onTab;

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  final _history = GlobalKey<_HistoryTabState>();
  final _plan = GlobalKey<_PlanTabState>();

  /// Tombol kembali di tab lain ke Beranda dulu, baru keluar dari aplikasi
  /// (v7.10.0, anjuran navigasi Android). Satu PopScope untuk semua tab:
  /// IndexedStack membiarkan tab yang tidak terlihat tetap hidup, jadi
  /// PopScope milik Riwayat dulu ikut menahan tombol kembali di tab lain.
  void _back() {
    if (widget.tab == 1 && (_history.currentState?.handleBack() ?? false)) {
      return;
    }
    widget.onTab(0);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return PopScope<Object?>(
      canPop: widget.tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // Beranda tidak lagi punya pita warna, jadi ikon status bar sama
        // dengan tab lain (gelap di tema terang, terang di tema gelap).
        value:
            (C.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: C.bg,
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: IndexedStack(
                index: widget.tab,
                children: [
                  DashboardTab(
                      store: store,
                      onSeeAll: () => widget.onTab(1),
                      onOpenPlan: () {
                        _plan.currentState?.show(_PlanSub.anggaran);
                        widget.onTab(2);
                      }),
                  HistoryTab(key: _history, store: store),
                  PlanTab(key: _plan, store: store),
                  StatsTab(store: store),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _BottomBar(
            tab: widget.tab,
            onTab: widget.onTab,
            onAdd: () => openTxForm(context, store),
          ),
        ),
      ),
    );
  }
}

/// Bar bawah (v7.0.0): empat tab dan tombol Catat bulat di tengah yang selalu
/// tampil, tidak lagi tombol melayang yang menutupi isi. Lainnya jadi halaman
/// Pengaturan yang dibuka dari ikon gerigi di Beranda.
class _BottomBar extends StatelessWidget {
  const _BottomBar(
      {required this.tab, required this.onTab, required this.onAdd});
  final int tab;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

  Widget _item(int i, String glyph, IconData out, IconData fill, String label) {
    final sel = tab == i;
    return Expanded(
      child: Semantics(
        button: true,
        selected: sel,
        label: label,
        child: InkWell(
          onTap: () => onTab(i),
          child: IconTheme(
            data: IconThemeData(color: sel ? C.carbon : C.muted, size: 26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 30,
                  decoration: BoxDecoration(
                    color: sel
                        ? C.accent.withValues(alpha: 0.18)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  alignment: Alignment.center,
                  child: Icon(sel ? fill : out),
                ),
                const SizedBox(height: 2),
                ExcludeSemantics(
                  child: m.Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                          color: sel ? C.carbon : C.muted)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: C.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _item(0, 'home', Icons.home_outlined, Icons.home_rounded,
                  tr('Beranda')),
              _item(1, 'receipt', Icons.receipt_long_outlined,
                  Icons.receipt_long_rounded, tr('Riwayat')),
              SizedBox(
                width: 76,
                child: Center(
                  child: Semantics(
                    button: true,
                    label: tr('Catat'),
                    child: Material(
                      color: C.accentDark,
                      shape: const CircleBorder(),
                      elevation: 3,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onAdd,
                        child: const SizedBox(
                          width: 54,
                          height: 54,
                          child: Icon(Icons.add_rounded,
                              color: Colors.white, size: 30),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _item(2, 'target', Icons.track_changes_outlined,
                  Icons.track_changes_rounded, tr('Rencana')),
              _item(3, 'pie', Icons.pie_chart_outline,
                  Icons.pie_chart_rounded, tr('Statistik')),
            ],
          ),
        ),
      ),
    );
  }
}

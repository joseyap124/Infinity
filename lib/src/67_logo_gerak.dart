part of '../main.dart';

// =============================================================================
// LOGO BERGERAK (v6.1; sejak v7.4.0 gambarnya toples koin untuk nama Kept)
// Satu painter dipakai oleh animasi pembuka, panduan pertama kali, Bantuan,
// rekap cerita, dan foto profil bawaan di Beranda. Gambarnya sama dengan ikon
// app (lihat tool/make_logo.py). Garis waktu ada di LogoMotion supaya bisa
// diuji tanpa menggambar apa pun.
// =============================================================================

/// Latar splash mode terang. Sama dengan @color/ic_bg di android_overlay.
const Color kSplashCream = Color(0xFFFFF6E2);

/// Latar splash mode gelap. Sama dengan @color/ic_bg di values-night dan
/// latar ikon app.
const Color kSplashDark = Color(0xFF121316);
const Color kSplashInk = Color(0xFF1C1C1C);

/// Lama animasi pembuka. Versi singkat dipakai untuk mode "Tiap buka".
const int kSplashMs = 2000;
const int kSplashQuickMs = 1100;

/// Lama gerak saat logo diketuk.
const int kLogoTapMs = 800;

/// Warna splash bawaan Android sebelum Flutter siap. Mengikuti mode gelap HP
/// (values-night), bukan pilihan tema di app.
Color systemSplashBg(BuildContext context) =>
    MediaQuery.platformBrightnessOf(context) == Brightness.dark
        ? kSplashDark
        : kSplashCream;

/// Warna animasi pembuka menurut tema app.
class SplashLook {
  const SplashLook(this.bg, this.text, {required this.dark});
  final Color bg;
  final Color text;

  /// Toples digambar dengan garis terang (untuk latar gelap).
  final bool dark;
}

SplashLook splashLook({required bool dark}) => dark
    ? const SplashLook(kSplashDark, Color(0xFFECEDEF), dark: true)
    : const SplashLook(kSplashCream, kSplashInk, dark: false);

/// Warna toples per latar. Koin selalu emas.
class KeptPalette {
  const KeptPalette(
      {required this.ink,
      required this.glass,
      required this.lid,
      required this.lidLine});
  final Color ink;
  final Color glass;
  final Color lid;
  final Color lidLine;

  static const light = KeptPalette(
      ink: Color(0xFF1C1C1C),
      glass: Color(0xB3FFFFFF),
      lid: Color(0xFF1E9E33),
      lidLine: Color(0xFF12805C));
  static const dark = KeptPalette(
      ink: Color(0xFFECEDEF),
      glass: Color(0x1FFFFFFF),
      lid: Color(0xFF22A845),
      lidLine: Color(0xFF12805C));
}

/// Ukuran logo pada kanvas 256x256 (sama dengan tool/make_logo.py).
class KeptLogoShape {
  static const double coinR = 21;

  /// Koin kiri bawah, kanan bawah, lalu atas: urutan jatuhnya juga.
  static const List<Offset> coins = [
    Offset(104, 180),
    Offset(152, 180),
    Offset(128, 146),
  ];
  static const Rect jar = Rect.fromLTRB(70, 92, 186, 210);
  static const double jarRadius = 30;
  static const double jarLine = 9;
  static const Rect lid = Rect.fromLTRB(84, 62, 172, 92);
}

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
double _outCubic(double x) => 1 - math.pow(1 - x, 3).toDouble();
double _inPow(double x) => math.pow(x, 2.2).toDouble();
double _hop(double u) => 4 * u * (1 - u);
double _outBack(double x) {
  const c = 1.70158;
  final y = x - 1;
  return 1 + (c + 1) * y * y * y + c * y * y;
}

/// Satu bingkai gerak logo. Semua geseran dalam satuan kanvas 256x256;
/// nilai negatif berarti di atas posisi diamnya.
class LogoMotion {
  const LogoMotion({
    required this.bgMix,
    required this.jar,
    required this.lidY,
    required this.lidA,
    required this.coinY,
    required this.coinA,
    required this.coinSX,
    required this.coinSY,
    required this.coinSpin,
    required this.shine,
  });

  /// 0 = warna splash bawaan Android, 1 = warna tema app.
  final double bgMix;

  /// Skala toples dari dasarnya (0 sampai 1, boleh sedikit lewat saat membal).
  final double jar;

  /// Geseran tutup dari posisi tertutup (0 = tertutup).
  final double lidY;
  final double lidA;

  /// Per koin, urutan sama dengan [KeptLogoShape.coins].
  final List<double> coinY;
  final List<double> coinA;
  final List<double> coinSX;
  final List<double> coinSY;

  /// Putaran koin; kosinusnya menentukan sisi depan (Rp) atau belakang.
  final List<double> coinSpin;

  /// Kilau yang menyapu kaca, 0 sampai 1 (di luar itu tidak tampil).
  final double shine;

  /// Saat koin mulai jatuh di animasi pembuka.
  static const List<double> coinStart = [0.22, 0.36, 0.50];
  static const double fallLen = 0.13;

  /// Koin jatuh dari setinggi ini di atas tempatnya.
  static const double dropFrom = 200;

  /// Tutup mulai jatuh setelah koin terakhir mendarat dan diam.
  static const double lidStart = 0.66;
  static const double lidLand = 0.78;

  /// Animasi pembuka: toples muncul tanpa tutup, tiga koin jatuh satu per
  /// satu ke dalamnya, lalu tutup jatuh dan menutup. [t] dari 0 sampai 1.
  static LogoMotion intro(double t) {
    final ys = <double>[], alphas = <double>[];
    final sxs = <double>[], sys = <double>[];
    final spins = <double>[];
    for (final s in coinStart) {
      final f = _seg(t, s, s + fallLen);
      final land = s + fallLen;
      var y = 0.0;
      if (f < 1) {
        y = -dropFrom * (1 - _inPow(f));
      } else {
        y = -8 * _hop(_seg(t, land + 0.05, land + 0.12));
      }
      final sq = math.sin(math.pi * _seg(t, land, land + 0.05)) * 0.18;
      ys.add(y);
      alphas.add(f > 0 ? (f * 6).clamp(0.0, 1.0) : 0.0);
      sxs.add(1 + sq * 0.7);
      sys.add(1 - sq);
      spins.add(2 * math.pi * f);
    }
    final lf = _seg(t, lidStart, lidLand);
    final lidY = lf < 1
        ? -110 * (1 - _inPow(lf))
        : -6 * _hop(_seg(t, lidLand, lidLand + 0.08));
    return LogoMotion(
      bgMix: _seg(t, 0, 0.12),
      jar: _outBack(_seg(t, 0, 0.22)),
      lidY: lidY,
      lidA: lf > 0 ? (lf * 5).clamp(0.0, 1.0) : 0.0,
      coinY: ys,
      coinA: alphas,
      coinSX: sxs,
      coinSY: sys,
      coinSpin: spins,
      shine: _seg(t, 0.86, 0.98),
    );
  }

  /// Gerak saat logo diketuk: tutup terangkat, koin atas melompat dan
  /// berputar sekali, lalu semuanya kembali diam.
  static LogoMotion tap(double tt) {
    final up = _seg(tt, 0.06, 0.62);
    final land = math.sin(math.pi * _seg(tt, 0.62, 0.72)) * 0.16;
    final jiggle = -4 * _hop(_seg(tt, 0.62, 0.74));
    return LogoMotion(
      bgMix: 1,
      jar: 1,
      lidY: -22 * _hop(_seg(tt, 0, 0.55)),
      lidA: 1,
      coinY: [jiggle, jiggle, -46 * _hop(up)],
      coinA: const [1, 1, 1],
      coinSX: [1, 1, 1 + land * 0.7],
      coinSY: [1, 1, 1 - land],
      coinSpin: [0, 0, 2 * math.pi * Curves.easeInOut.transform(up)],
      shine: _seg(tt, 0.66, 0.98),
    );
  }

  /// Logo diam: sama dengan gerak ketukan pada awal atau akhirnya.
  static LogoMotion rest() => tap(0);
}

/// Logo toples koin pada kanvas 256x256.
class LogoPainter extends CustomPainter {
  LogoPainter(this.m, {this.dark = false});
  final LogoMotion m;

  /// Garis terang untuk latar gelap.
  final bool dark;

  void _label(Canvas canvas, String text, double size, double cx, double cy) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w900,
              height: 1,
              color: const Color(0xFF8A5A06))),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _coin(Canvas canvas, int i) {
    final a = m.coinA[i];
    if (a <= 0.001) return;
    const r = KeptLogoShape.coinR;
    final cx = KeptLogoShape.coins[i].dx;
    final cy = KeptLogoShape.coins[i].dy + m.coinY[i];
    final o = Offset(cx, cy);
    final faded = a < 1;
    if (faded) {
      canvas.saveLayer(Rect.fromCircle(center: o, radius: r + 4),
          Paint()..color = Color.fromRGBO(0, 0, 0, a));
    }
    canvas.save();
    // Gepeng saat mendarat: dasar koin tetap menempel.
    canvas.translate(cx, cy + r);
    canvas.scale(m.coinSX[i], m.coinSY[i]);
    canvas.translate(-cx, -(cy + r));
    // Berputar: lebar mengikuti kosinus.
    final c = math.cos(m.coinSpin[i]);
    canvas.translate(cx, cy);
    canvas.scale(math.max(c.abs(), 0.06), 1);
    canvas.translate(-cx, -cy);
    canvas.drawCircle(
        o,
        r,
        Paint()
          ..isAntiAlias = true
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE27A), Color(0xFFE9A21B)],
          ).createShader(Rect.fromCircle(center: o, radius: r)));
    canvas.drawCircle(
        o,
        r,
        Paint()
          ..isAntiAlias = true
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.16
          ..color = const Color(0xFFB9770E));
    canvas.drawCircle(
        o,
        r * 0.7,
        Paint()
          ..isAntiAlias = true
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = const Color(0xCCFFF1B8));
    if (c >= 0) _label(canvas, 'Rp', r * 0.74, cx, cy);
    canvas.restore();
    if (faded) canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (m.jar <= 0.001) return;
    final p = dark ? KeptPalette.dark : KeptPalette.light;
    final jar = RRect.fromRectAndRadius(
        KeptLogoShape.jar, const Radius.circular(KeptLogoShape.jarRadius));
    canvas.save();
    canvas.scale(size.width / 256);
    // Toples muncul membesar dari dasarnya.
    canvas.translate(128, KeptLogoShape.jar.bottom);
    canvas.scale(m.jar);
    canvas.translate(-128, -KeptLogoShape.jar.bottom);

    canvas.drawRRect(jar, Paint()..color = p.glass);
    // Koin digambar sebelum garis toples, jadi saat jatuh terlihat masuk ke
    // balik bibir toples.
    for (var i = 0; i < KeptLogoShape.coins.length; i++) {
      _coin(canvas, i);
    }
    if (m.shine > 0 && m.shine < 1) {
      canvas.save();
      canvas.clipRRect(jar.deflate(KeptLogoShape.jarLine / 2));
      canvas.translate(128, 151);
      canvas.rotate(-0.6);
      final x0 = -150 + 300 * m.shine;
      final band = Rect.fromLTWH(x0 - 14, -150, 28, 300);
      canvas.drawRect(
          band,
          Paint()
            ..shader = LinearGradient(colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.5),
              Colors.white.withValues(alpha: 0),
            ]).createShader(band));
      canvas.restore();
    }
    canvas.drawRRect(
        jar,
        Paint()
          ..isAntiAlias = true
          ..style = PaintingStyle.stroke
          ..strokeWidth = KeptLogoShape.jarLine
          ..color = p.ink);

    if (m.lidA > 0.001) {
      final lid = RRect.fromRectAndRadius(
          KeptLogoShape.lid.shift(Offset(0, m.lidY)), const Radius.circular(9));
      final faded = m.lidA < 1;
      if (faded) {
        canvas.saveLayer(lid.outerRect.inflate(4),
            Paint()..color = Color.fromRGBO(0, 0, 0, m.lidA));
      }
      canvas.drawRRect(lid, Paint()..color = p.lid);
      canvas.drawRRect(
          lid,
          Paint()
            ..isAntiAlias = true
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..color = p.lidLine);
      if (faded) canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LogoPainter old) => old.m != m || old.dark != dark;
}

/// Logo diam, misalnya di foto profil bawaan Beranda (latar putih).
class KeptLogo extends StatelessWidget {
  const KeptLogo({super.key, this.size = 40, this.dark = false});
  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(size, size),
      painter: LogoPainter(LogoMotion.rest(), dark: dark));
}

/// Animasi pembuka: toples muncul, koin jatuh satu per satu, tutup menutup,
/// huruf naik satu per satu. Warna latar mengikuti tema app.
class AnimatedSplash extends StatefulWidget {
  const AnimatedSplash(
      {super.key,
      required this.onDone,
      required this.look,
      this.quick = false});
  final VoidCallback onDone;
  final SplashLook look;

  /// Versi singkat (sekitar 1 detik) untuk mode "tiap buka".
  final bool quick;

  @override
  State<AnimatedSplash> createState() => _AnimatedSplashState();
}

class _AnimatedSplashState extends State<AnimatedSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  static const _word = 'Kept';

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this,
        duration: Duration(
            milliseconds: widget.quick ? kSplashQuickMs : kSplashMs))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onDone();
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _c.value = 1; // hormati setelan "kurangi animasi"
        widget.onDone();
      } else {
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final start = systemSplashBg(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final m = LogoMotion.intro(t);
        return Scaffold(
          // Mulai dari warna splash Android, lalu bergeser ke warna tema app
          // supaya tidak ada kedipan.
          backgroundColor: Color.lerp(start, look.bg, m.bgMix),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: CustomPaint(painter: LogoPainter(m, dark: look.dark)),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < _word.length; i++)
                      _letter(i, t, look.text),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _letter(int i, double t, Color color) {
    final a = 0.70 + 0.04 * i;
    final pr = _outBack(_seg(t, a, a + 0.14));
    final al = _outCubic(_seg(t, a, a + 0.10));
    return Opacity(
      opacity: al,
      child: Transform.translate(
        offset: Offset(0, (1 - pr) * 14),
        child: m.Text(_word[i],
            style: TextStyle(
                color: color,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5)),
      ),
    );
  }
}

/// Logo yang bisa diketuk: tutup terangkat, koin atas melompat dan berputar,
/// lalu kembali diam. Main sekali saat tampil, kecuali "Kurangi animasi" di
/// HP menyala.
class AnimatedKeptLogo extends StatefulWidget {
  const AnimatedKeptLogo({super.key, this.size = 104});
  final double size;

  @override
  State<AnimatedKeptLogo> createState() => _AnimatedKeptLogoState();
}

class _AnimatedKeptLogoState extends State<AnimatedKeptLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: kLogoTapMs));

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _play();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _play() {
    if (MediaQuery.of(context).disableAnimations) return;
    _c.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _play,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
              painter:
                  LogoPainter(LogoMotion.tap(_c.value), dark: C.isDark)),
        ),
      ),
    );
  }
}

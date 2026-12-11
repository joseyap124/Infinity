"""Menggambar logo Kept (toples kaca berisi tiga koin Rp) jadi PNG.

Tidak dijalankan CI. Jalankan sendiri kalau logo diubah:
    pip install playwright && python3 tool/make_logo.py
Chromium bawaan Playwright dipakai; set CHROMIUM kalau ingin path lain.

Ukuran dan warna sama dengan LogoPainter di lib/src/67_logo_gerak.dart
(kanvas 256x256). Hasil:
  drawable-nodpi/ic_launcher_foreground.png   ikon adaptif, garis terang
  drawable-nodpi/ic_launcher_monochrome.png   ikon tema Android 13+
  drawable-nodpi/ic_splash_logo.png           splash mode terang (garis gelap)
  drawable-night-nodpi/ic_splash_logo.png     splash mode gelap (garis terang)
  mipmap-*/ic_launcher.png                    ikon lama (Android 7 ke bawah)
  docs/icon.png                               README dan prototipe web
Latar ikon adaptif ada di drawable/ic_launcher_background.xml (#121316).
"""
import os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
R = os.path.join(ROOT, 'android_overlay', 'app', 'src', 'main', 'res')

BG_DARK = '#121316'
PAL = {
    'dark': dict(ink='#ECEDEF', glass='#FFFFFF1F', lid='#22A845', lid_line='#12805C'),
    'light': dict(ink='#1C1C1C', glass='#FFFFFFB3', lid='#1E9E33', lid_line='#12805C'),
}
COINS = [(104, 180), (152, 180), (128, 146)]
COIN_R = 21

DEFS = ('<defs><linearGradient id="gold" x1="0" y1="0" x2="1" y2="1">'
        '<stop offset="0" stop-color="#FFE27A"/><stop offset="1" stop-color="#E9A21B"/>'
        '</linearGradient></defs>')


def coin(cx, cy, r=COIN_R):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#gold)" stroke="#B9770E" stroke-width="{r * .16:.2f}"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r * .7:.2f}" fill="none" stroke="#FFF1B8" stroke-width="2.5" opacity=".8"/>'
            f'<text x="{cx}" y="{cy + r * .27:.2f}" text-anchor="middle" font-family="Roboto, DejaVu Sans, sans-serif" '
            f'font-weight="900" font-size="{r * .74:.2f}" fill="#8A5A06">Rp</text>')


def jar(theme):
    p = PAL[theme]
    return (f'<rect x="70" y="92" width="116" height="118" rx="30" fill="{p["glass"]}"/>'
            + ''.join(coin(x, y) for x, y in COINS)
            + f'<rect x="70" y="92" width="116" height="118" rx="30" fill="none" stroke="{p["ink"]}" stroke-width="9"/>'
            f'<rect x="84" y="62" width="88" height="30" rx="9" fill="{p["lid"]}" stroke="{p["lid_line"]}" stroke-width="5"/>')


def mono(c='#000'):
    return (f'<rect x="70" y="92" width="116" height="118" rx="30" fill="none" stroke="{c}" stroke-width="12"/>'
            f'<rect x="84" y="58" width="88" height="30" rx="9" fill="{c}"/>'
            + ''.join(f'<circle cx="{x}" cy="{y}" r="19" fill="{c}"/>' for x, y in COINS))


def scaled(inner, k):
    return f'<g transform="translate(128 128) scale({k}) translate(-128 -128)">{inner}</g>'


def page(inner, size, bg=None, radius=0):
    rect = f'<rect width="256" height="256" rx="{radius}" fill="{bg}"/>' if bg else ''
    return (f'<!doctype html><html><head><style>html,body{{margin:0;background:transparent}}'
            f'svg{{display:block}}</style></head><body>'
            f'<svg width="{size}" height="{size}" viewBox="0 0 256 256">{DEFS}{rect}{inner}</svg></body></html>')


# Ikon adaptif: kanvas 108 dp, yang terlihat 72 dp di tengah, jadi gambar
# yang dirancang untuk 256 unit "terlihat" dikecilkan 72/108.
ADAPT = 72 / 108
jobs = [
    (f'{R}/drawable-nodpi/ic_launcher_foreground.png', 432, scaled(jar('dark'), ADAPT), None, 0),
    (f'{R}/drawable-nodpi/ic_launcher_monochrome.png', 432, scaled(mono(), ADAPT), None, 0),
    # Splash Android 12+: ikon harus muat di lingkaran 2/3 kanvas.
    (f'{R}/drawable-nodpi/ic_splash_logo.png', 432, scaled(jar('light'), 0.8), None, 0),
    (f'{R}/drawable-night-nodpi/ic_splash_logo.png', 432, scaled(jar('dark'), 0.8), None, 0),
    (os.path.join(ROOT, 'docs', 'icon.png'), 192, scaled(jar('dark'), 0.9), BG_DARK, 56),
]
for d, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    jobs.append((f'{R}/mipmap-{d}/ic_launcher.png', px, scaled(jar('dark'), 0.9), BG_DARK, 56))

if __name__ == '__main__':
    from playwright.sync_api import sync_playwright
    with sync_playwright() as pw:
        exe = os.environ.get('CHROMIUM')
        b = pw.chromium.launch(executable_path=exe) if exe else pw.chromium.launch()
        for path, size, inner, bg, radius in jobs:
            os.makedirs(os.path.dirname(path), exist_ok=True)
            pg = b.new_page(viewport={'width': size, 'height': size})
            pg.set_content(page(inner, size, bg, radius))
            pg.screenshot(path=path, omit_background=True,
                          clip={'x': 0, 'y': 0, 'width': size, 'height': size})
            pg.close()
        b.close()
    print('ok', len(jobs), 'gambar')

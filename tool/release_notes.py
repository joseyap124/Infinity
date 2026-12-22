"""Catatan rilis dari CHANGELOG.md.

  python3 tool/release_notes.py next 1.4 [judul-commit]  -> isi rilis baru (bagian "Berikutnya")
  python3 tool/release_notes.py sync                      -> perbarui teks rilis v1.x yang sudah ada
"""
import json, pathlib, re, subprocess, sys, tempfile, time

ROOT = pathlib.Path(__file__).resolve().parent.parent
HEAD = ('Pasang `Kept-v{v}.apk` dari HP, menimpa versi lama (data tetap aman). '
        'File `-hp-lama-32bit` hanya untuk HP lama yang gagal memasang versi biasa.\n\n')


def sections():
    text = (ROOT / 'CHANGELOG.md').read_text(encoding='utf-8')
    out = {}
    for m in re.finditer(r'^## (.+?)\n(.*?)(?=^## |\Z)', text, re.S | re.M):
        title = m.group(1).strip()
        key = 'next' if title.lower().startswith('berikutnya') else title.split()[0]
        out[key] = m.group(2).strip()
    return out


def main():
    cmd = sys.argv[1]
    secs = sections()
    if cmd == 'next':
        v = sys.argv[2]
        body = secs.get('next') or secs.get('v' + v) or ''
        if not body:
            title = sys.argv[3] if len(sys.argv) > 3 else ''
            body = f'Perubahan: {title}' if title else ''
        print(HEAD.format(v=v) + body)
    elif cmd == 'sync':
        # Hanya rilis yang teksnya berubah yang ditulis ulang. Dulu semua rilis
        # (80 lebih) ditulis tiap kali, dan satu kegagalan sesaat dari GitHub
        # menghentikan semuanya.
        failed = []
        for key, body in secs.items():
            if not re.fullmatch(r'v\d+\.\d+(\.\d+)?', key) or not body:
                continue
            r = subprocess.run(['gh', 'release', 'view', key, '--json', 'body'],
                               capture_output=True, text=True)
            if r.returncode != 0:
                continue
            want = HEAD.format(v=key[1:]) + body
            have = (json.loads(r.stdout).get('body') or '').replace('\r\n', '\n')
            if have.strip() == want.strip():
                continue
            with tempfile.NamedTemporaryFile('w', suffix='.md', delete=False, encoding='utf-8') as f:
                f.write(want)
            for attempt in range(3):
                e = subprocess.run(['gh', 'release', 'edit', key, '--notes-file', f.name],
                                   capture_output=True, text=True)
                if e.returncode == 0:
                    print('diperbarui:', key)
                    break
                print(f'gagal ({attempt + 1}/3):', key, e.stderr.strip()[:200])
                time.sleep(5 * (attempt + 1))
            else:
                failed.append(key)
        if failed:
            sys.exit('tidak berhasil diperbarui: ' + ', '.join(failed))

main()

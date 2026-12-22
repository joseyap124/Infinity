# -*- coding: utf-8 -*-
T = []
def t(i, en, zh): T.append((i, en, zh))
# 7.10.0: tiap baris Perlu perhatian bisa ditindak, halaman Dari Notifikasi,
# transaksi per kategori, empat tab di Rencana
t('Tercatat otomatis hari ini.', 'Will be recorded automatically today.', '今天会自动记账。')
t('Tercatat otomatis {0} hari lagi ({1}).', 'Recorded automatically in {0} days ({1}).', '{0} 天后自动记账（{1}）。')
t('Jatuh tempo {0} hari lagi.', 'Due in {0} days.', '{0} 天后到期。')
t('Bayar', 'Pay', '还款')
t('dari {0}', 'of {0}', '共 {0}')
t('ada yang jatuh tempo', 'something is due', '有即将到期的项目')
t('Abaikan {0} notifikasi?', 'Ignore {0} notifications?', '忽略 {0} 条通知？')
t('Abaikan semua', 'Ignore all', '全部忽略')
t('Semua yang menunggu dihapus dan tidak bisa dikembalikan. Transaksi yang sudah tercatat tidak berubah.',
  'Everything waiting will be removed and cannot be restored. Recorded transactions are not changed.',
  '所有等待处理的通知都会被删除，且无法恢复。已记录的交易不受影响。')
t('Tidak ada yang menunggu', 'Nothing waiting', '没有待处理的通知')
t('Notifikasi bank dan e-wallet yang belum dicatat muncul di sini.',
  'Bank and e-wallet notifications you have not recorded yet appear here.',
  '尚未记账的银行和电子钱包通知会显示在这里。')
t('Terbaru di atas. Catat membuka form dulu, jadi kategori dan akunnya bisa diperiksa.',
  'Newest first. Add opens the form, so you can check the category and account.',
  '最新的在最上面。点“记账”会先打开表单，方便核对类别和账户。')
t('Dari Notifikasi', 'From Notifications', '来自通知')
t('Ke Rencana (menu bawah), dibagi jadi empat tab di atas: Anggaran, Tagihan (termasuk kartu kredit), Cicilan, dan Target. Titik merah di Tagihan berarti ada yang jatuh tempo dalam 3 hari. Kartu di Beranda bisa kamu atur sendiri lewat Beranda → gerigi → Preferensi → Atur beranda.',
  'To Plan (bottom menu), split into four tabs at the top: Budget, Bills (including credit cards), Installments, and Goals. A red dot on Bills means something is due within 3 days. You can arrange the Home cards yourself in Home → gear → Preferences → Customize Home.',
  '移到“计划”（底部菜单），顶部分为四个标签：预算、账单（含信用卡）、分期和目标。账单上的红点表示 3 天内有到期项目。首页卡片可在 首页 → 齿轮 → 偏好设置 → 自定义首页 中自行安排。')
t('Transaksi mana saja yang membentuk angka satu kategori?',
  'Which transactions make up a category total?',
  '某个类别的金额由哪些交易组成？')
t('Ketuk baris kategorinya di Statistik, atau di Rencana → Anggaran → Per kategori. Halamannya berisi total, anggarannya kalau ada, dan semua transaksinya per hari. Chip di atas daftar menyaring sub-kategori, panah kiri dan kanan pindah periode. Belanja yang dibagi ke beberapa kategori hanya dihitung bagiannya; nominal utuhnya ditulis di bawahnya.',
  'Tap the category in Stats, or in Plan → Budget → By category. The page shows the total, its budget if there is one, and every transaction by day. The chips above the list filter sub-categories, and the arrows switch periods. A purchase split across categories only counts its share; the full amount is written below it.',
  '在“统计”中点该类别，或在 计划 → 预算 → 按分类 中点它。页面会显示总额、预算（如有），以及按天排列的全部交易。列表上方的按钮可筛选子类别，左右箭头切换周期。拆分到多个类别的消费只计算对应部分，完整金额写在下方。')
t('1) Pastikan izin akses notifikasi aktif (Beranda → gerigi → Preferensi → Catat otomatis). Di Android 13+ perlu "Izinkan setelan terbatas" di Info aplikasi. 2) Di Xiaomi/Oppo/Vivo/Realme, atur Baterai Kept ke "Tanpa batasan" dan izinkan Mulai otomatis. 3) Beri nama akun yang memuat nama aplikasinya ("GoPay", "BCA"). 4) Notifikasi yang tidak yakin akunnya masuk ke kartu "Dari Notifikasi" di Beranda untuk dicek. Kartunya memuat 3 terbaru; ketuk "Semua" untuk sisanya.',
  '1) Make sure notification access is on (Home → gear → Preferences → Auto-record). On Android 13+ you need "Allow restricted settings" in App info. 2) On Xiaomi/Oppo/Vivo/Realme, set Battery for Kept to "No restrictions" and allow Autostart. 3) Give accounts the app name ("GoPay", "BCA"). 4) Notifications whose account is unclear go to the "From Notifications" card on Home to be checked. The card shows the 3 latest; tap "All" for the rest.',
  '1) 确认已开启通知访问（首页 → 齿轮 → 偏好设置 → 自动记账）。Android 13+ 需要在应用信息中“允许受限设置”。2) 在小米/OPPO/vivo/realme 上，把 Kept 的电池设为“无限制”并允许自启动。3) 账户名包含应用名称（“GoPay”“BCA”）。4) 账户不确定的通知会进入首页的“来自通知”卡片等你检查。卡片只显示最新 3 条，点“全部”查看其余通知。')
t('Tagihan', 'Bills', '账单')

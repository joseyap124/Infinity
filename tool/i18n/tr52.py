# -*- coding: utf-8 -*-
T = []
def t(i, en, zh): T.append((i, en, zh))
# 7.11.0: form Transfer, pemilih tanggal dan jam, halaman Backup, layar PIN,
# saldo di panduan awal, dan kalimat berisi angka yang dulu tidak diterjemahkan
t('Isi saldo {0}', '{0} top-up', '{0} 充值')
t('Transaksi {0}', '{0} transaction', '{0} 交易')
t('Dari notifikasi {0}', 'From a {0} notification', '来自 {0} 通知')
t('Otomatis dari notifikasi {0}', 'Automatic from a {0} notification', '根据 {0} 通知自动记录')
t('Saldo {0} diubah manual', '{0} balance changed manually', '{0} 余额已手动修改')
t('masuk {0}', 'in {0}', '收入 {0}')
t('Terbaca dari struk: {0}. Cek dulu sebelum simpan.', 'Read from the receipt: {0}. Check before saving.', '从小票识别到：{0}。保存前请核对。')
t('Terisi dari struk: {0}. Cek akun dan kategori sebelum simpan.', 'Filled in from the receipt: {0}. Check the account and category before saving.', '已根据小票填写：{0}。保存前请核对账户和类别。')
t('jatuh tempo tgl {0}', 'due on day {0}', '每月 {0} 日到期')
t('{0}\n\nTidak bisa dibatalkan. Backup dulu kalau ragu.', '{0}\n\nThis cannot be undone. Back up first if you are unsure.', '{0}\n\n此操作无法撤销。如不确定，请先备份。')
t('1 {0} = … Rupiah (dipakai)', '1 {0} = … Rupiah (in use)', '1 {0} = … 印尼盾（使用中）')
t('1 {0} = … Rupiah', '1 {0} = … Rupiah', '1 {0} = … 印尼盾')
t('{0} bulan', '{0} months', '{0} 个月')
t('Anggaran mingguan', 'Weekly budget', '每周预算')
t('Anggaran bulanan', 'Monthly budget', '每月预算')
t('Anggaran tahunan', 'Yearly budget', '年度预算')
t('Menurut notifikasi ({0}) {1}, di Kept {2}. Ada transaksi yang belum dicatat?', 'The notification ({0}) says {1}, Kept says {2}. Is a transaction missing?', '通知（{0}）显示 {1}，Kept 中为 {2}。是否有交易没记？')
t('Kept akan mencatat penyesuaian {0} pada waktu notifikasi, supaya saldo saat itu jadi {1}. Kalau selisihnya karena transaksi yang lupa dicatat, lebih baik catat transaksinya saja.',
  'Kept will record an adjustment of {0} at the time of the notification, so the balance then becomes {1}. If the difference comes from a transaction you forgot, record that transaction instead.',
  'Kept 会在通知时间记录一笔 {0} 的调整，使当时余额变为 {1}。如果差额来自漏记的交易，直接补记那笔交易更好。')
t('Backup di Download/Infinity ikut hilang kalau HP hilang atau rusak. Buka Backup & Pulihkan lalu ketuk "Simpan ke Google Drive…".',
  'Backups in Download/Infinity are lost if the phone is lost or broken. Open Backup & Restore and tap "Save to Google Drive…".',
  '手机丢失或损坏时，Download/Infinity 里的备份也会丢失。打开“备份与恢复”，点“保存到 Google Drive…”。')
t('Antrean Dari Notifikasi sempat penuh ({0}). Cocokkan saldo dengan aplikasi bank kalau ada yang terlewat.',
  'The From notifications queue was full ({0}). Compare your balances with the bank app in case something was missed.',
  '“来自通知”的队列曾经满了（{0}）。请与银行应用核对余额，以免遗漏。')
t('sejak {0}', 'since {0}', '自 {0} 起')
t('naik {0} poin dari periode lalu', 'up {0} points from the last period', '比上期高 {0} 个百分点')
t('turun {0} poin dari periode lalu', 'down {0} points from the last period', '比上期低 {0} 个百分点')
t('Kode: {0}', 'Code: {0}', '代码：{0}')
t('Mulai dari nol (ketik HAPUS)', 'Start from zero (type DELETE)', '从零开始（输入“删除”）')
t('Ketik {0} untuk melanjutkan:', 'Type {0} to continue:', '输入“{0}”以继续：')
# layar PIN
t('Lupa PIN?', 'Forgot PIN?', '忘记 PIN？')
t('Kembali ke PIN', 'Back to PIN', '返回输入 PIN')
t('Kalau sidik jari atau wajah aktif, buka Kept dengan itu, lalu ganti PIN di Beranda → gerigi → Preferensi → Keamanan.\n\nKalau tidak aktif, PIN tidak bisa dibuka. Jalan satu-satunya: pastikan ada backup di Download/Infinity atau Google Drive, hapus data aplikasi (Info aplikasi → Penyimpanan → Hapus data), lalu pulihkan dari backup itu. Yang dicatat sesudah backup terakhir ikut hilang.',
  'If fingerprint or face unlock is on, open Kept with it, then change the PIN in Home → gear → Preferences → Security.\n\nIf it is off, the PIN cannot be recovered. The only way: make sure you have a backup in Download/Infinity or Google Drive, clear the app data (App info → Storage → Clear data), then restore from that backup. Anything recorded after the last backup is lost.',
  '如果已开启指纹或面容解锁，用它打开 Kept，然后在 首页 → 齿轮 → 偏好设置 → 安全 中更改 PIN。\n\n如果没有开启，PIN 无法找回。唯一的办法是：确认 Download/Infinity 或 Google Drive 里有备份，清除应用数据（应用信息 → 存储 → 清除数据），再从该备份恢复。上次备份之后记录的内容会丢失。')
# halaman Backup
t('Ke Download/Infinity, {0} terakhir disimpan', 'To Download/Infinity, the last {0} are kept', '保存到 Download/Infinity，保留最近 {0} 份')
t('Terkunci kata sandi', 'Locked with a password', '已用密码锁定')
t('Belum terkunci kata sandi', 'Not locked with a password', '尚未用密码锁定')
t('Foto struk ikut disimpan. Kalau kata sandinya lupa, backup tidak bisa dibuka.', 'Receipt photos are included. If you forget the password, the backup cannot be opened.', '小票照片也会一起保存。如果忘记密码，备份将无法打开。')
t('File bisa dibaca siapa saja yang memegangnya.', 'Anyone who has the file can read it.', '拿到文件的任何人都能读取。')
t('Simpan ke Google Drive…', 'Save to Google Drive…', '保存到 Google Drive…')
t('Pulihkan dari file', 'Restore from a file', '从文件恢复')
t('Langkah demi langkah', 'Step by step', '分步说明')
t('Salin atau tempel sebagai teks', 'Copy or paste as text', '以文本形式复制或粘贴')
t('Tidak terkunci', 'Not locked', '未锁定')
t('Backup sebagai teks', 'Backup as text', '文本备份')
t('{0} transaksi, {1} akun, {2} kategori. Teksnya tidak terkunci, jadi simpan hanya di tempat yang kamu percaya.',
  '{0} transactions, {1} accounts, {2} categories. The text is not locked, so keep it only in a place you trust.',
  '{0} 笔交易、{1} 个账户、{2} 个类别。文本没有加锁，请只保存在你信任的地方。')
t('Tempel dan pulihkan', 'Paste and restore', '粘贴并恢复')
t('Pindah HP', 'Switch phone', '更换手机')
t('Di HP lama: Beranda → gerigi → Backup & pindah HP. Atur kata sandi backup kalau belum, lalu ketuk "Simpan ke Google Drive…" (atau "Backup sekarang" lalu kirim file .infb dari folder Download/Infinity ke HP baru).',
  'On the old phone: Home → gear → Backup & switch phone. Set a backup password if you have not, then tap "Save to Google Drive…" (or "Back up now", then send the .infb file from the Download/Infinity folder to the new phone).',
  '在旧手机上：首页 → 齿轮 → 备份与换手机。如未设置备份密码请先设置，再点“保存到 Google Drive…”（或“立即备份”，然后把 Download/Infinity 文件夹里的 .infb 文件发到新手机）。')
t('Setiap hari (kalau ada perubahan) Kept menyimpan backup ke Download/Infinity, 14 terakhir disimpan, dan file itu tetap ada walau aplikasi dihapus. Dengan kata sandi backup, file berformat .infb terkunci AES-256 dan ikut menyimpan foto struk; tanpa kata sandi itu tidak bisa dibuka siapa pun. Simpan juga salinannya seminggu sekali: ketuk "Simpan ke Google Drive…", lalu pilih Drive di layar simpan Android. Unggahnya dikerjakan aplikasi Drive, Kept tetap tanpa internet, dan Kept mengingatkan kalau sudah lewat 7 hari.',
  'Every day (if something changed) Kept saves a backup to Download/Infinity. The last 14 are kept, and the files stay even if the app is uninstalled. With a backup password, the .infb file is locked with AES-256 and includes receipt photos; nobody can open it without that password. Also save a copy once a week: tap "Save to Google Drive…", then choose Drive on the Android save screen. The Drive app does the upload, Kept still has no internet access, and Kept reminds you after 7 days.',
  '每天（如有变动）Kept 会把备份保存到 Download/Infinity，保留最近 14 份，卸载应用后文件仍在。设置备份密码后，.infb 文件用 AES-256 加密，并包含小票照片；没有密码谁也打不开。也请每周保存一份副本：点“保存到 Google Drive…”，然后在 Android 保存界面选择 Drive。上传由 Drive 应用完成，Kept 依然不联网；超过 7 天 Kept 会提醒你。')
# nama menunya dulu ditulis beda dengan yang tampil di Pengaturan
t('Buka Kept → Beranda → gerigi → Backup & pindah HP → "Pulihkan dari file", pilih file .infb, masukkan kata sandi backup.',
  'Open Kept → Home → gear → Backup & switch phone → "Restore from file", pick the .infb file, enter the backup password.',
  '打开 Kept → 首页 → 齿轮 → 备份与换手机 → “从文件恢复”，选择 .infb 文件，输入备份密码。')
t('Kept akan mulai kosong. File data yang tidak bisa dibuka disimpan terpisah di HP ini, tidak dihapus. Setelah itu pulihkan dari file backup lewat Beranda, gerigi, Backup & pindah HP, Pulihkan.',
  'Kept will start empty. The data file that cannot be opened is kept separately on this phone, not deleted. Then restore from a backup file via Home, gear, Backup & switch phone, Restore.',
  'Kept 将以空数据启动。无法打开的数据文件会单独保留在这部手机上，不会被删除。之后请通过“首页”，“齿轮”，“备份与换手机”，“恢复”从备份文件恢复。')
# panduan awal
t('Isi saldo yang ada sekarang. Boleh dikosongkan dan diisi nanti.', 'Enter the balances you have now. You can leave them empty and fill them in later.', '填写现在的余额。也可以留空，以后再填。')
t('Tambah akun', 'Add account', '添加账户')
t('Nama akun yang memuat nama aplikasinya ("GoPay", "BCA") membuat catat otomatis bisa menebak akunnya. Ketuk nama akun untuk mengubahnya.',
  'Account names that include the app name ("GoPay", "BCA") let auto-record guess the account. Tap an account name to change it.',
  '账户名包含应用名称（“GoPay”“BCA”）时，自动记账就能猜出账户。点账户名可以修改。')
# form Transfer
t('Dari akun', 'From account', '转出账户')
t('Ke akun', 'To account', '转入账户')
# pemilih tanggal dan jam
t('Pilih tanggal', 'Select date', '选择日期')
t('Tulis tanggalnya', 'Type the date', '输入日期')
t('hh/bb/tttt', 'dd/mm/yyyy', 'yyyy/mm/dd')
t('Tanggal tidak dikenali.', 'Date not recognized.', '无法识别该日期。')
t('Di luar tanggal yang bisa dipilih.', 'Outside the dates you can pick.', '超出可选日期范围。')
t('Pilih dari kalender', 'Pick from the calendar', '从日历选择')
t('Pilih tahun', 'Select year', '选择年份')
t('Terpilih', 'Selected', '已选择')
t('Pilih jam', 'Select time', '选择时间')
t('Tulis jamnya', 'Type the time', '输入时间')
t('Jam', 'Hour', '小时')
t('Menit', 'Minute', '分钟')
t('Pilih menit', 'Select minutes', '选择分钟')
t('Jamnya tidak valid', 'Enter a valid time', '请输入有效时间')
t('Pilih dari jam bundar', 'Pick from the dial', '从表盘选择')
# tombol dan label bawaan Flutter, sebagian hanya dibacakan TalkBack
t('Kosongkan', 'Clear', '清除')
t('Cari', 'Search', '搜索')
t('Muat ulang', 'Refresh', '刷新')
t('Tutup menu', 'Close menu', '关闭菜单')
t('Menu', 'Menu', '菜单')
t('Dialog', 'Dialog', '对话框')
t('Lembar bawah', 'Bottom sheet', '底部面板')
t('Latar', 'Backdrop', '背景')
t('Tutup {0}', 'Close {0}', '关闭 {0}')
t('Tab {0} dari {1}', 'Tab {0} of {1}', '第 {0} 个标签，共 {1} 个')
t('Ciutkan', 'Collapse', '收起')
t('Buka rincian', 'Show details', '展开')
t('ketuk dua kali untuk menciutkan', 'double tap to collapse', '双击以收起')
t('ketuk dua kali untuk membuka', 'double tap to expand', '双击以展开')
t('Diciutkan', 'Collapsed', '已收起')
t('Dibuka', 'Expanded', '已展开')
t('Sisa {0} karakter', '{0} characters left', '还可输入 {0} 个字符')
t('Potong', 'Cut', '剪切')
t('Pindai teks', 'Scan text', '扫描文字')
t('Cari arti', 'Look up', '查询')
t('Cari di web', 'Search web', '搜索网页')
t('Bagikan', 'Share', '分享')
t('Pindah ke atas', 'Move up', '上移')
t('Pindah ke bawah', 'Move down', '下移')
t('Pindah ke kiri', 'Move left', '左移')
t('Pindah ke kanan', 'Move right', '右移')
t('Pindah ke paling awal', 'Move to the start', '移到最前')
t('Pindah ke paling akhir', 'Move to the end', '移到最后')
# ejaan dan nama yang dulu tidak sama antar halaman
t('Dari Notifikasi ({0})',
  'From notifications ({0})',
  '来自通知（{0}）')
t('Lihat efek hemat atau tabung ke target dan cicilan',
  'See how saving affects goals and installments',
  '查看节省或储蓄对目标和分期的影响')
t('tambahan bayar cicilan per bulan',
  'extra installment per month',
  '每月额外还款')
t('Coba ubah kebiasaan, lihat efeknya ke target dan cicilan. Hanya perkiraan dari datamu.',
  'Try changing a habit and see the effect on your goals and installments. Only an estimate from your data.',
  '试着改变习惯，看看对目标和分期的影响。仅为根据你的数据得出的估算。')
t('Belum ada cicilan aktif. Tambahkan dulu di Rencana, Cicilan.',
  'No active installments yet. Add one first under Plan, Installments.',
  '还没有进行中的分期。请先在“计划”的“分期”中添加。')
t('{0} bulan lebih cepat. Cicilan 0% tidak menghemat bunga, tapi kamu bebas lebih awal.',
  '{0} months sooner. A 0% installment saves no interest, but you are free earlier.',
  '提前{0}个月。0%分期不会省利息，但能更早还清。')
t('Dihitung dari target dan cicilan yang sudah kamu catat. Bukan janji: kalau pengeluaran naik lagi, hasilnya bergeser.',
  'Calculated from the goals and installments you have recorded. Not a promise: if spending rises again, the result shifts.',
  '根据你已记录的目标和分期计算。并非承诺：如果支出再次上升，结果会随之改变。')
t('Kalau cicilan kamu bayar lebih…',
  'If you pay your installment more…',
  '如果你多还分期……')
t('Setiap notifikasi masuk ke kartu "Dari Notifikasi" di Beranda. Kamu tinggal ketuk Catat atau Abaikan.',
  'Each notification goes to the "From notifications" card on Home. Just tap Add or Ignore.',
  '每条通知都会进入首页的“来自通知”卡片，你只需点“记录”或“忽略”。')
t('Dari Notifikasi',
  'From notifications',
  '来自通知')
t('1) Pastikan izin akses notifikasi aktif (Beranda → gerigi → Preferensi → Catat otomatis). Di Android 13+ perlu "Izinkan setelan terbatas" di Info aplikasi. 2) Di Xiaomi/Oppo/Vivo/Realme, atur Baterai Kept ke "Tanpa batasan" dan izinkan Mulai otomatis. 3) Beri nama akun yang memuat nama aplikasinya ("GoPay", "BCA"). 4) Notifikasi yang tidak yakin akunnya masuk ke kartu "Dari Notifikasi" di Beranda untuk dicek. Kartunya memuat 3 terbaru; ketuk "Semua" untuk sisanya.',
  '1) Make sure notification access is on (Home → gear → Preferences → Auto-record). On Android 13+ you need "Allow restricted settings" in App info. 2) On Xiaomi/Oppo/Vivo/Realme, set Battery for Kept to "No restrictions" and allow Autostart. 3) Give accounts the app name ("GoPay", "BCA"). 4) Notifications whose account is unclear go to the "From notifications" card on Home to be checked. The card shows the 3 latest; tap "All" for the rest.',
  '1) 确认已开启通知访问（首页 → 齿轮 → 偏好设置 → 自动记账）。Android 13+ 需要在应用信息中“允许受限设置”。2) 在小米/OPPO/vivo/realme 上，把 Kept 的电池设为“无限制”并允许自启动。3) 账户名包含应用名称（“GoPay”“BCA”）。4) 账户不确定的通知会进入首页的“来自通知”卡片等你检查。卡片只显示最新 3 条，点“全部”查看其余通知。')
# huruf kapital hanya di awal, seperti di docs/TULISAN.md
t('Tren harian', 'Daily trend', '每日趋势')
t('Simpan kurs', 'Save rates', '保存汇率')
t('Simpan kategori', 'Save category', '保存分类')
t('Simpan anggaran', 'Save budget', '保存预算')
t('Simpan akun', 'Save account', '保存账户')
t('Kekayaan bersih', 'Net worth', '净资产')
t('Hapus transaksi', 'Delete transaction', '删除交易')
t('Edit transaksi berulang', 'Edit recurring transaction', '编辑周期交易')
t('Edit kategori', 'Edit category', '编辑分类')
t('Buka catat otomatis', 'Open auto-record', '打开自动记录')
t('Minggu ini', 'This week', '本周')
t('Rekening bank', 'Bank account', '银行账户')
t('Tren 6 bulan', '6-month trend', '6 个月趋势')
t('Tren bulanan {0}', 'Monthly trend {0}', '{0} 月度趋势')
t('Saldo per akun', 'Balance per account', '各账户余额')
t('Kategori {0} baru', 'New {0} category', '新{0}类别')
t('Saldo akun dihitung dari transaksi yang diimpor saja. Setelah import, cocokkan saldo tiap akun di Akun & Dompet (ubah saldo awal) supaya sama dengan Money Manager.',
  'Account balances are calculated from the imported transactions only. After importing, match each account balance in Accounts & wallets (change the starting balance) so it equals Money Manager.',
  '账户余额仅根据导入的交易计算。导入后，请在“账户与钱包”中核对每个账户的余额（修改初始余额），使其与 Money Manager 一致。')
t('Cocokkan saldo di Akun & Dompet',
  'Match balances in Accounts & wallets',
  '在“账户与钱包”中核对余额')
t('Akun & dompet',
  'Accounts & wallets',
  '账户与钱包')
t('Kept hanya tahu yang dicatat, jadi isi saldo yang lupa dicatat membuat saldonya kurang. Kalau form Catat memperingatkan saldonya kurang padahal uangnya memang sudah keluar, ketuk "Tetap simpan". Untuk menyamakannya: Beranda → gerigi → Akun & dompet, ketuk akunnya, isi saldo yang sebenarnya, lalu pilih dicatat sebagai transaksi atau cukup mengubah saldo awal.',
  'Kept only knows what you record, so a forgotten top-up makes the balance too low. If the Add form warns that the balance is too low but the money is already spent, tap "Save anyway". To match it: Home → gear → Accounts & wallets, tap the account, enter the real balance, then choose to record it as a transaction or just change the starting balance.',
  'Kept 只知道你记下的内容，忘记记录充值就会让余额偏低。如果“记一笔”表单提示余额不足，但钱确实已经花出去了，点“仍然保存”。要校正余额：首页 → 齿轮 → 账户与钱包，点该账户，填入实际余额，然后选择记为一笔交易或只修改初始余额。')
t('Diisi kurs BI {0}. Ketuk Simpan kurs.', 'Filled with the BI rates of {0}. Tap Save rates.', '已填入印尼央行 {0} 汇率。请点“保存汇率”。')
# judul notifikasi tanpa emoji (docs/TULISAN.md)
t('Besok: cicilan {0}', 'Tomorrow: {0} installment', '明天：{0} 分期')
t('Besok: {0}', 'Tomorrow: {0}', '明天：{0}')

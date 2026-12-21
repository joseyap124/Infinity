# -*- coding: utf-8 -*-
T = []
def t(i, en, zh): T.append((i, en, zh))
# 7.6.0: tampilan dirapikan (Beranda, Riwayat, Rencana, Statistik)
t('Sisa anggaran', 'Budget left', '剩余预算')
t('{0} dari {1}', '{0} of {1}', '{0} / {1}')
t('Pilih periode', 'Choose period', '选择周期')
t('Ganti minggu, bulan, atau tahun di Statistik', 'Switch week, month, or year in Stats', '在统计中切换周、月或年')
t('Ketuk tombol di samping judul Statistik (misalnya "Bulanan") lalu pilih Mingguan, Bulanan, atau Tahunan. Panah kiri dan kanan di bawahnya pindah ke periode sebelum atau sesudahnya. Tab Kategori, Tren, Aset, dan Kalender di bawah ringkasan mengganti isi halaman.',
  'Tap the button next to the Stats title (for example "Monthly") and choose Weekly, Monthly, or Yearly. The left and right arrows below it move to the previous or next period. The Categories, Trend, Assets, and Calendar tabs below the summary change what the page shows.',
  '点统计标题旁的按钮（例如“每月”），然后选择每周、每月或每年。下方的左右箭头切换到上一个或下一个周期。摘要下方的分类、趋势、资产和日历标签用于切换页面内容。')

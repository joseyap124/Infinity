# -*- coding: utf-8 -*-
T = []
def t(i, en, zh): T.append((i, en, zh))
# 7.5.1: tagihan berulang hari ini tidak dihitung dua kali di sisa jatah
t('Tagihan berulang tercatat hari ini', 'Recurring bills recorded today', '今天记录的定期账单')
t('Kalau anggaran bulanan diatur: sisa anggaran dibagi sisa hari. Kalau belum: saldo e-wallet, tunai, dan bank, dikurangi tagihan kartu kredit, setoran target tabungan, dan tagihan berulang sampai akhir bulan keuangan, lalu dibagi sisa hari. Tagihan berulang sudah disisihkan sejak awal, jadi saat tercatat di hari jatuh temponya tidak memotong sisa jatah hari itu lagi. Ketuk kartunya untuk melihat rinciannya. Akun tabungan bisa dikecualikan lewat edit akun.',
  'If a monthly budget is set: the remaining budget divided by the days left. If not: your e-wallet, cash, and bank balances, minus credit card bills, savings goal deposits, and recurring bills until the end of the financial month, then divided by the days left. Recurring bills are set aside from the start, so when one is recorded on its due day it does not cut that day\'s allowance again. Tap the card to see the breakdown. Savings accounts can be excluded by editing the account.',
  '如果设置了月预算：剩余预算除以剩余天数。如果没有：电子钱包、现金和银行余额，减去信用卡账单、储蓄目标存款以及到财务月底的定期账单，再除以剩余天数。定期账单从一开始就已预留，所以在到期日记录时不会再次扣减当天的额度。点卡片可查看明细。储蓄账户可在编辑账户时排除。')

# -*- coding: utf-8 -*-
T = []
def t(i, en, zh): T.append((i, en, zh))
# 7.8.1: dialog hapus akun dan nama periode anggaran
t('Tahun {0}', '{0}', '{0} 年')
t('Saldo sekarang {0}. Saldo ini ikut hilang dari total saldo.',
  'Current balance {0}. It will be removed from your total balance.',
  '当前余额 {0}。该余额也会从总余额中移除。')
t('{0} transaksi di akun ini (termasuk transfer) ikut terhapus.',
  '{0} transactions in this account (including transfers) will be deleted too.',
  '该账户的 {0} 笔交易（含转账）也会被删除。')
t('Ikut terhapus juga: {0}.', 'Also deleted: {0}.', '同时删除：{0}。')
t('{0} transaksi berulang', '{0} recurring items', '{0} 笔周期交易')

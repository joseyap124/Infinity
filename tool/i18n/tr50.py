# -*- coding: utf-8 -*-
T = []
def t(i, en, zh): T.append((i, en, zh))
# 7.9.0: saldo kurang diperingatkan, isian bisa dilanjutkan, tombol simpan menempel
t('Saldo {0} di Kept {1}', '{0} balance in Kept is {1}', 'Kept 中 {0} 的余额为 {1}')
t('Saldo {0} di Kept kurang', '{0} balance in Kept is too low', 'Kept 中 {0} 的余额不足')
t('Melewati limit {0}', 'Over the {0} limit', '超出 {0} 的额度')
t('Kalau uangnya memang sudah keluar, simpan saja. Saldonya jadi {0}.',
  'If the money is already spent, save it anyway. The balance becomes {0}.',
  '如果钱已经花出去了，照样保存即可。余额会变成 {0}。')
t('Kalau uangnya memang sudah keluar, simpan saja. Saldonya jadi minus.',
  'If the money is already spent, save it anyway. The balance goes negative.',
  '如果钱已经花出去了，照样保存即可。余额会变成负数。')
t('Sisa limitnya {0}. Kalau transaksinya memang sudah terjadi, simpan saja.',
  '{0} of the limit is left. If the transaction already happened, save it anyway.',
  '剩余额度 {0}。如果交易已经发生，照样保存即可。')
t('Kalau transaksinya memang sudah terjadi, simpan saja.',
  'If the transaction already happened, save it anyway.',
  '如果交易已经发生，照样保存即可。')
t('Samakan saldo', 'Fix balance', '校正余额')
t('Ubah limit', 'Change limit', '修改额度')
t('Tetap simpan', 'Save anyway', '仍然保存')
t('Saldo {0} jadi {1}.', '{0} balance is now {1}.', '{0} 余额变为 {1}。')
t('Saldo {0} jadi minus.', '{0} balance is now negative.', '{0} 余额变为负数。')
t('Melewati limit {0}.', 'Over the {0} limit.', '已超出 {0} 的额度。')
t('Anggaran {0} tinggal {1}.', 'Budget {0}: {1} left.', '{0}预算还剩 {1}。')
t('Anggaran {0} lewat {1}.', 'Budget {0}: over by {1}.', '{0}预算超出 {1}。')
t('Anggaran {0} hampir habis.', 'Budget {0}: almost used up.', '{0}预算快用完了。')
t('Anggaran {0} sudah lewat.', 'Budget {0}: already over.', '{0}预算已超出。')
t('Anggaran {0}: {1}', 'Budget {0}: {1}', '{0}预算：{1}')
t('Hampir habis', 'Almost used up', '快用完了')
t('Lewat {0} dari {1}.', 'Over by {0} of {1}.', '超出 {0}，预算 {1}。')
t('Sisa {0} dari {1}.', '{0} left of {1}.', '剩余 {0}，预算 {1}。')
t('Ubah', 'Edit', '修改')
t('{0} belum disimpan', '{0} not saved', '{0} 尚未保存')
t('Isian belum disimpan', 'Entry not saved', '内容尚未保存')
t('Perubahan belum disimpan', 'Changes not saved', '修改尚未保存')
t('Lanjutkan', 'Continue', '继续填写')
t('Simpan perubahan?', 'Save changes?', '保存修改？')
t('Anggaran yang kamu ubah belum disimpan.', 'Your budget changes are not saved yet.', '你修改的预算尚未保存。')
t('Kurs yang kamu ubah belum disimpan.', 'Your rate changes are not saved yet.', '你修改的汇率尚未保存。')
t('Buang', 'Discard', '放弃')
t('Saldo di Kept beda dengan saldo sebenarnya', 'My balance in Kept differs from the real one', 'Kept 里的余额和实际不一致')
t('Kept hanya tahu yang dicatat, jadi isi saldo yang lupa dicatat membuat saldonya kurang. Kalau form Catat memperingatkan saldonya kurang padahal uangnya memang sudah keluar, ketuk "Tetap simpan". Untuk menyamakannya: Beranda → gerigi → Akun & dompet, ketuk akunnya, isi saldo yang sebenarnya, lalu pilih dicatat sebagai transaksi atau cukup mengubah saldo awal.',
  'Kept only knows what you record, so a forgotten top-up makes the balance too low. If the Add form warns that the balance is too low but the money is already spent, tap "Save anyway". To match it: Home → gear → Accounts & Wallets, tap the account, enter the real balance, then choose to record it as a transaction or just change the starting balance.',
  'Kept 只知道你记下的内容，忘记记录充值就会让余额偏低。如果“记一笔”表单提示余额不足，但钱确实已经花出去了，点“仍然保存”。要校正余额：首页 → 齿轮 → 账户与钱包，点该账户，填入实际余额，然后选择记为一笔交易或只修改初始余额。')
t('Form Catat tertutup sebelum disimpan', 'The Add form closed before I saved', '“记一笔”表单没保存就关掉了')
t('Isiannya masih ada. Ketuk "Lanjutkan" di pesan yang muncul di bawah; pesannya tampil 8 detik. Setelah menyimpan, pesannya menyebut kategori dan akunnya. Kalau salah, ketuk "Ubah".',
  'Your entry is still there. Tap "Continue" in the message at the bottom; it stays for 8 seconds. After saving, the message names the category and the account. If something is wrong, tap "Edit".',
  '填写的内容还在。点底部消息里的“继续填写”，消息会显示 8 秒。保存后，消息会写出类别和账户；如果不对，点“修改”。')

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get navTasks => 'Tugas';

  @override
  String get navRewards => 'Hadiah';

  @override
  String get navCoach => 'Asisten';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get navTracker => 'Pelacak';

  @override
  String get newTracker => 'Pelacak baru';

  @override
  String get editTracker => 'Edit pelacak';

  @override
  String get noTrackersTitle => 'Belum ada pelacak';

  @override
  String get noTrackersMessage =>
      'Buat pelacak untuk memantau kemajuanmu menuju sebuah tujuan — bab yang dipelajari, item yang di-farming, apa pun yang tak ingin kamu lupakan.';

  @override
  String get trackerTitleHint => 'mis. Baca buku Biologi';

  @override
  String get trackerCategoryLabel => 'Kategori';

  @override
  String get trackerCategoryStudy => 'Belajar';

  @override
  String get trackerCategoryGaming => 'Gaming';

  @override
  String get trackerCategoryFitness => 'Kebugaran';

  @override
  String get trackerCategoryWork => 'Kerja';

  @override
  String get trackerCategoryOther => 'Lainnya';

  @override
  String get trackerTargetLabel => 'Target';

  @override
  String get trackerTargetHint => 'Opsional';

  @override
  String get trackerUnitLabel => 'Satuan';

  @override
  String get trackerUnitHint => 'mis. bab';

  @override
  String get trackerStartValueLabel => 'Nilai awal';

  @override
  String get trackerStartValueHint => 'Sudah ada progres? Opsional';

  @override
  String get trackerNoteLabel => 'Catatan (opsional)';

  @override
  String get trackerLogProgress => 'Catat progres';

  @override
  String get trackerAddProgress => 'Tambah progres';

  @override
  String get trackerEntryNoteLabel => 'Catatan (opsional)';

  @override
  String get trackerEnterAmount => 'Masukkan jumlah untuk dicatat.';

  @override
  String get trackerDetailTitle => 'Pelacak';

  @override
  String get trackerNotFoundTitle => 'Pelacak tidak ditemukan';

  @override
  String get trackerNotFoundMessage => 'Pelacak ini mungkin telah dihapus.';

  @override
  String get deleteTrackerTitle => 'Hapus pelacak?';

  @override
  String deleteTrackerMessage(String title) {
    return '\"$title\" beserta riwayat progresnya akan dihapus permanen.';
  }

  @override
  String get trackerNoEntriesTitle => 'Belum ada progres';

  @override
  String get trackerNoEntriesMessage =>
      'Ketuk “Catat progres” untuk mencatat langkah pertamamu.';

  @override
  String get trackerHistory => 'Riwayat';

  @override
  String trackerProgressOf(String current, String target) {
    return '$current dari $target';
  }

  @override
  String trackerRemaining(String amount) {
    return '$amount lagi';
  }

  @override
  String get trackerComplete => 'Semua selesai! 🎉';

  @override
  String get trackerItemsLabel => 'Ceklis';

  @override
  String get trackerItemHint => 'Tambah langkah…';

  @override
  String get trackerAddItem => 'Tambah item';

  @override
  String get trackerRemoveItem => 'Hapus item';

  @override
  String get trackerNoItemsMessage =>
      'Tambahkan beberapa item ceklis untuk memantau tujuan ini langkah demi langkah.';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get delete => 'Hapus';

  @override
  String get edit => 'Ubah';

  @override
  String get retry => 'Coba lagi';

  @override
  String get somethingWrong => 'Terjadi kesalahan.';

  @override
  String get quadrantDoFirst => 'Kerjakan Dulu';

  @override
  String get quadrantSchedule => 'Jadwalkan';

  @override
  String get quadrantDelegate => 'Delegasikan';

  @override
  String get quadrantEliminate => 'Hapuskan';

  @override
  String get quadrantDoFirstSub => 'Penting & Mendesak';

  @override
  String get quadrantScheduleSub => 'Penting · Tidak Mendesak';

  @override
  String get quadrantDelegateSub => 'Tidak Penting · Mendesak';

  @override
  String get quadrantEliminateSub => 'Tidak Penting · Tidak Mendesak';

  @override
  String get myTasks => 'Tugas Saya';

  @override
  String get newTask => 'Tugas Baru';

  @override
  String get nothingHereTitle => 'Belum ada apa-apa';

  @override
  String nothingHereMessage(String quadrant) {
    return 'Tambahkan tugas \"$quadrant\" pertamamu dan mulai kumpulkan poin.';
  }

  @override
  String pointsEarned(int points) {
    return '🎉 +$points poin! Kerja bagus.';
  }

  @override
  String get editTask => 'Ubah Tugas';

  @override
  String get titleLabel => 'Judul';

  @override
  String get titleHint => 'Apa yang perlu diselesaikan?';

  @override
  String get descriptionOptional => 'Deskripsi (opsional)';

  @override
  String get quadrantLabel => 'Kuadran';

  @override
  String get pointsLabel => 'Poin';

  @override
  String get titleRequired => 'Judul wajib diisi';

  @override
  String get addDeadline => 'Tambah deadline (opsional)';

  @override
  String get clearDeadline => 'Hapus deadline';

  @override
  String get createTask => 'Buat Tugas';

  @override
  String get saveChanges => 'Simpan Perubahan';

  @override
  String get couldNotSaveTask => 'Gagal menyimpan tugas';

  @override
  String get copiedToClipboard => 'Disalin ke clipboard';

  @override
  String get remindersLabel => 'Pengingat';

  @override
  String get reminderDefaultNote =>
      'Kamu selalu diingatkan 1 jam sebelum deadline. Tambah hingga 3 lagi.';

  @override
  String get reminderNeedsDeadline =>
      'Atur deadline dulu untuk menambah pengingat.';

  @override
  String get addReminder => 'Tambah pengingat';

  @override
  String get removeReminder => 'Hapus pengingat';

  @override
  String get maxRemindersReached => 'Maksimal 3 pengingat kustom.';

  @override
  String get reminderOutOfRange =>
      'Pilih waktu di masa depan dan sebelum deadline.';

  @override
  String get deadlineInPast => 'Deadline harus di masa depan.';

  @override
  String get task => 'Tugas';

  @override
  String completeWithPoints(int points) {
    return 'Selesaikan  ·  +$points';
  }

  @override
  String get moveToQuadrant => 'Pindahkan ke kuadran';

  @override
  String get completed => 'Selesai';

  @override
  String get noDeadline => 'Tanpa deadline';

  @override
  String get overdue => 'Terlambat';

  @override
  String get deleteTaskTitle => 'Hapus tugas?';

  @override
  String get deleteTaskMessage =>
      'Tindakan ini tidak bisa dibatalkan. Poin tidak berubah.';

  @override
  String get taskNoLongerExists => 'Tugas ini sudah tidak ada.';

  @override
  String pointsBang(int points) {
    return '🎉 +$points poin!';
  }

  @override
  String get rewards => 'Hadiah';

  @override
  String get newReward => 'Hadiah Baru';

  @override
  String get redemptionHistory => 'Riwayat Penukaran';

  @override
  String get yourBalance => 'Saldo poinmu';

  @override
  String pointsValue(int points) {
    return '$points poin';
  }

  @override
  String get noRewardsTitle => 'Belum ada hadiah';

  @override
  String get noRewardsMessage =>
      'Buat hadiah untuk memanjakan diri saat poinmu cukup.';

  @override
  String get redeem => 'Tukar';

  @override
  String needMore(int points) {
    return 'Kurang $points lagi';
  }

  @override
  String rewardRedeemed(String name) {
    return 'Selamat menikmati! \"$name\" ditukar.';
  }

  @override
  String rewardDeleted(String name) {
    return '\"$name\" dihapus.';
  }

  @override
  String get deleteRewardTitle => 'Hapus hadiah?';

  @override
  String deleteRewardMessage(String name) {
    return 'Ini menghapus \"$name\".';
  }

  @override
  String get editReward => 'Ubah Hadiah';

  @override
  String get rewardName => 'Nama hadiah';

  @override
  String get rewardNameHint => 'mis. Nonton film';

  @override
  String get nameRequired => 'Nama wajib diisi';

  @override
  String get cost => 'Biaya';

  @override
  String costValue(int cost) {
    return '$cost poin';
  }

  @override
  String get pointsUnit => 'poin';

  @override
  String costRange(int min, int max) {
    return 'Masukkan $min–$max poin';
  }

  @override
  String get createReward => 'Buat Hadiah';

  @override
  String get couldNotSaveReward => 'Gagal menyimpan hadiah';

  @override
  String get noRedemptionsTitle => 'Belum ada penukaran';

  @override
  String get noRedemptionsMessage =>
      'Setelah kamu menukar hadiah, akan muncul di sini.';

  @override
  String get statistics => 'Statistik';

  @override
  String get dayStreak => 'Streak harian';

  @override
  String get bestStreak => 'Streak terbaik';

  @override
  String get planDoneThisWeekLabel => 'Blok rencana selesai';

  @override
  String get pointsThisWeekLabel => 'Poin minggu ini';

  @override
  String get planCompletedLast7Days => 'Blok rencana selesai 7 hari terakhir';

  @override
  String get planWeekCompletionTitle => 'Penyelesaian rencana mingguan';

  @override
  String planWeekRatio(int done, int total) {
    return '$done dari $total blok selesai minggu ini';
  }

  @override
  String get planWeekEmpty =>
      'Susun rencana harianmu untuk melihat progres mingguan di sini.';

  @override
  String get aiCoach => 'Asisten AI';

  @override
  String get newConversation => 'Percakapan baru';

  @override
  String get setupCoachTitle => 'Siapkan asisten AI-mu';

  @override
  String get setupCoachMessage =>
      'Tambahkan provider AI dan API key di Pengaturan untuk mulai mengobrol soal tugasmu.';

  @override
  String get askAnythingTitle => 'Tanya apa saja';

  @override
  String get askAnythingMessage =>
      'Aku bisa merencanakan harimu dan mengatur tugas — mis. \"Tambah \'Beli susu\' ke Kerjakan Dulu, 5 poin\", \"Pindahkan laporan ke Jadwalkan\", atau \"Hapus tugas gym\".';

  @override
  String get askCoachHint => 'Tanya asisten-mu…';

  @override
  String get stopGenerating => 'Hentikan';

  @override
  String get chatSuggestPlan => 'Rencanakan hariku';

  @override
  String get chatSuggestProgress => 'Bagaimana progresku?';

  @override
  String get chatSuggestPrioritize => 'Apa yang harus kuprioritaskan?';

  @override
  String get appearance => 'Tampilan';

  @override
  String get language => 'Bahasa';

  @override
  String get themeSystem => 'Ikuti sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get apiKey => 'API Key';

  @override
  String aiConfigured(String provider) {
    return '$provider terkonfigurasi';
  }

  @override
  String get notConfigured => 'Belum dikonfigurasi';

  @override
  String get dataSection => 'Data';

  @override
  String get exportData => 'Ekspor data';

  @override
  String get exportDataDesc =>
      'Simpan file cadangan semua task, reward, dan progres';

  @override
  String get importData => 'Impor data';

  @override
  String get importDataDesc => 'Pulihkan semuanya dari file cadangan';

  @override
  String get importWarning =>
      'Ini akan mengganti semua task, reward, dan progres saat ini dengan data cadangan. Tidak bisa dibatalkan. Lanjutkan?';

  @override
  String get importSuccess => 'Data dipulihkan dari cadangan';

  @override
  String get exportChooseMethod => 'Bagaimana cara mengekspor?';

  @override
  String get saveToDevice => 'Simpan ke perangkat';

  @override
  String get saveToDeviceDesc => 'Pilih folder di perangkat ini';

  @override
  String get shareBackup => 'Bagikan';

  @override
  String get shareBackupDesc => 'Kirim ke aplikasi lain (Drive, email, …)';

  @override
  String exportSavedTo(String path) {
    return 'Cadangan disimpan di $path';
  }

  @override
  String get help => 'Bantuan';

  @override
  String get replayTutorial => 'Ulangi tutorial';

  @override
  String get aboutTagline => 'Antimager · Carpe Diem';

  @override
  String get langEnglish => 'English';

  @override
  String get langIndonesian => 'Bahasa Indonesia';

  @override
  String get langMandarin => '中文';

  @override
  String get langJapanese => '日本語';

  @override
  String get langArabic => 'العربية';

  @override
  String get provider => 'Provider';

  @override
  String get model => 'Model';

  @override
  String get apiKeyHint => 'Tempel kunci rahasiamu';

  @override
  String get apiKeyNote =>
      'Kunci disimpan terenkripsi di perangkat ini dan hanya dikirim ke provider AI yang kamu pilih.';

  @override
  String get removeAiConfig => 'Hapus konfigurasi AI';

  @override
  String get enterApiKey => 'Silakan masukkan API key';

  @override
  String get aiConfiguredToast => 'Asisten AI dikonfigurasi';

  @override
  String get aiConfigRemoved => 'Konfigurasi AI dihapus';

  @override
  String get addApiKey => 'Tambah API key';

  @override
  String get editApiKey => 'Edit API key';

  @override
  String get apiKeyLabel => 'Label';

  @override
  String get apiKeyLabelHint => 'mis. OpenAI Pribadi';

  @override
  String get apiKeySaved => 'API key disimpan';

  @override
  String get testConnection => 'Uji koneksi';

  @override
  String get testingConnection => 'Menguji…';

  @override
  String get apiKeyValid => 'Koneksi berhasil — key Anda berfungsi';

  @override
  String get apiKeyDeleted => 'API key dihapus';

  @override
  String get savedApiKeys => 'API key tersimpan';

  @override
  String get noApiKeysTitle => 'Belum ada API key';

  @override
  String get noApiKeysMessage =>
      'Tambahkan API key untuk mulai memakai asisten AI.';

  @override
  String get activeConfiguration => 'Konfigurasi aktif';

  @override
  String get activeKey => 'Aktif';

  @override
  String keySelected(String name) {
    return 'Sekarang memakai $name';
  }

  @override
  String get deleteApiKeyTitle => 'Hapus API key';

  @override
  String deleteApiKeyMessage(String name) {
    return 'Hapus \"$name\"? Tindakan ini tidak bisa dibatalkan.';
  }

  @override
  String get removeAllKeysMessage =>
      'Ini menghapus semua API key tersimpan dari perangkat ini.';

  @override
  String get tourSummaryTitle => 'Poin & streak';

  @override
  String get tourSummaryBody =>
      'Ringkasan skormu: total poin dan levelmu. Kamu dapat poin tiap kali menyelesaikan tugas. Streak harian (api) ada di tab Rencana Harian — bertambah setiap hari kamu menyelesaikan minimal 90% rencanamu, jaga agar tetap menyala!';

  @override
  String get tourQuadrantsTitle => 'Matriks Eisenhower';

  @override
  String get tourQuadrantsBody =>
      'Tugasmu dikelompokkan ke empat kuadran berdasarkan penting & mendesak: Do First, Schedule, Delegate, Eliminate. Ketuk satu kuadran untuk membuka tugasnya, dan tekan-tahan sebuah tugas lalu seret untuk memindahkannya ke kuadran lain.';

  @override
  String get tourAddTitle => 'Tambah tugas';

  @override
  String get tourAddBody =>
      'Ketuk + untuk membuat tugas: pilih kuadrannya, tentukan nilai poin (1–10) dan tenggat opsional, atur agar berulang harian/mingguan/bulanan, serta tambahkan checklist atau pengingat tambahan. Nanti, buka tugasnya lalu ketuk Selesaikan untuk mendapatkan poinnya.';

  @override
  String get tourOrganizeTitle => 'Temukan & atur';

  @override
  String get tourOrganizeBody =>
      'Ketuk ikon kalender untuk agenda yang mengelompokkan tugas berdasarkan tenggat (terlambat, hari ini, minggu ini…), atau ikon cari untuk mencari, memfilter status, dan mengurutkan tugas.';

  @override
  String get tourNavTitle => 'Jelajahi semuanya';

  @override
  String get tourNavBody =>
      'Ini menu utama — geser roda untuk berpindah antara Tugas, Rencana Harian, Hadiah, asisten AI, Statistik, Tracker, dan Pengaturan. Item di tengah adalah layar yang sedang kamu buka.';

  @override
  String get tourPlanTitle => 'Rencanakan harimu';

  @override
  String get tourPlanBody =>
      'Susun jadwal blok waktu untuk hari apa pun: ketuk + untuk menambah blok dengan jam mulai/selesai, warna dan catatan, plus pengingat 10 menit sebelum mulai. Ulangi blok sebagai kebiasaan, sematkan ke lokasi di peta, atau lampirkan tautan. Ketuk blok untuk mengedit/menghapus, ketuk dua kali untuk membuka tautannya, dan tahan untuk membuka lokasinya di Google Maps.';

  @override
  String get tourRewardsTitle => 'Beri dirimu hadiah';

  @override
  String get tourRewardsBody =>
      'Ubah poin jadi motivasi: ketuk + untuk membuat hadiah dan menetapkan biayanya. Saat poinmu cukup, tukarkan di sini — saldo tampil di atas dan riwayat penukaran tersimpan.';

  @override
  String get tourAssistantTitle => 'Asisten AI-mu';

  @override
  String get tourAssistantBody =>
      'Mengobrol dengan bahasa biasa untuk menyelesaikan banyak hal: ia bisa membuat, mengedit, menyelesaikan, dan menghapus tugas, menyusun rencana harian & kebiasaan, mengelola dan menukar hadiah, serta menjawab soal poin, streak, dan statistikmu. Tambahkan API key milikmu di Pengaturan untuk mengaktifkannya.';

  @override
  String get tourStatsTitle => 'Pantau kemajuanmu';

  @override
  String get tourStatsBody =>
      'Lihat gambaran besarnya: level dan rank, pencapaian yang terbuka, streak saat ini dan terpanjang, blok rencana selesai per hari minggu ini beserta penyelesaian rencana mingguan, plus poin yang didapat dari tugas. Kamu juga bisa membeli streak freeze di sini untuk melindungi streak.';

  @override
  String get tourTrackerTitle => 'Pelacak progres';

  @override
  String get tourTrackerBody =>
      'Pecah tujuan jangka panjang menjadi ceklis milestone dan centang satu per satu — seperti pelajar mencentang bab atau langkah sebuah proyek. Tiap pelacak menampilkan berapa item yang sudah selesai.';

  @override
  String get tourTrackerAddTitle => 'Buat pelacak';

  @override
  String get tourTrackerAddBody =>
      'Ketuk + untuk menambah pelacak: beri nama, pilih kategori, dan daftar item ceklisnya. Lalu buka dan centang tiap item seiring waktu — cincin dan persentase ikut terisi, dan menyelesaikan semuanya akan dirayakan.';

  @override
  String get skip => 'Lewati';

  @override
  String get next => 'Lanjut';

  @override
  String get letsGo => 'Ayo mulai!';

  @override
  String get onboard1Title => 'Prioritaskan dengan Matriks Eisenhower';

  @override
  String get onboard1Body =>
      'Pilah tugas ke empat kuadran — Kerjakan Dulu, Jadwalkan, Delegasikan, Hapuskan — agar kamu selalu tahu mana yang paling penting.';

  @override
  String get onboard2Title => 'Kumpulkan poin, hindari penalti';

  @override
  String get onboard2Body =>
      'Selesaikan tugas untuk dapat poinnya. Lewat deadline, kamu kehilangan separuhnya — jadi tetap on track!';

  @override
  String get onboard3Title => 'Beri hadiah untuk dirimu';

  @override
  String get onboard3Body =>
      'Buat hadiah kustom dan tukarkan dengan poin yang kamu kumpulkan. Produktivitas harus terasa menyenangkan.';

  @override
  String get onboard4Title => 'Kenalan dengan asisten AI-mu';

  @override
  String get onboard4Body =>
      'Tambahkan API key di Pengaturan dan tanyakan ke asisten apa yang harus dikerjakan berikutnya, berdasarkan tugas nyatamu.';

  @override
  String get navPlan => 'Rencana';

  @override
  String get dailyPlanTitle => 'Rencana Harian';

  @override
  String get planYesterday => 'Kemarin';

  @override
  String get planEmptyTitle => 'Harimu masih kosong';

  @override
  String get planEmptyHint =>
      'Tambahkan blok waktu untuk merencanakan harimu — atau minta AI coach membuatkannya.';

  @override
  String planProgressDone(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get addPlanEntry => 'Tambah blok waktu';

  @override
  String get editPlanEntry => 'Edit blok waktu';

  @override
  String get startTimeLabel => 'Mulai';

  @override
  String get endTimeLabel => 'Selesai';

  @override
  String get setEndTime => 'Tambah waktu selesai';

  @override
  String get clearEndTime => 'Hapus';

  @override
  String get colorLabel => 'Warna';

  @override
  String get planNoteLabel => 'Catatan (opsional)';

  @override
  String get planDeleteConfirm => 'Hapus blok waktu ini?';

  @override
  String get pickDate => 'Pilih tanggal';

  @override
  String get planEndBeforeStart => 'Waktu selesai harus setelah waktu mulai.';

  @override
  String get planTimeInPast =>
      'Tidak bisa menjadwalkan waktu yang sudah lewat.';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaToday => 'Hari ini';

  @override
  String get agendaTomorrow => 'Besok';

  @override
  String get agendaThisWeek => 'Minggu ini';

  @override
  String get agendaLater => 'Nanti';

  @override
  String get agendaEmpty => 'Belum ada tugas terjadwal';

  @override
  String get agendaEmptyHint =>
      'Tugas dengan tenggat muncul di sini, dikelompokkan per hari.';

  @override
  String get streakFreezeTitle => 'Pembekuan streak';

  @override
  String get streakFreezeDesc =>
      'Melindungi streak-mu dari satu hari terlewat.';

  @override
  String streakFreezeOwned(int count) {
    return '$count dimiliki';
  }

  @override
  String streakFreezeBuy(int cost) {
    return 'Beli · $cost poin';
  }

  @override
  String get streakFreezeMax => 'Maksimum tercapai';

  @override
  String get streakFreezeBought => 'Pembekuan streak ditambahkan!';

  @override
  String get notEnoughPointsShort => 'Poin tidak cukup';

  @override
  String get dropToMove => 'Lepas di kuadran untuk memindahkan';

  @override
  String movedToQuadrant(String quadrant) {
    return 'Dipindahkan ke $quadrant';
  }

  @override
  String get recurrenceLabel => 'Ulangi';

  @override
  String get recurrenceNone => 'Tidak berulang';

  @override
  String get recurrenceDaily => 'Harian';

  @override
  String get recurrenceWeekly => 'Mingguan';

  @override
  String get recurrenceMonthly => 'Bulanan';

  @override
  String get recurringNote =>
      'Saat diselesaikan, tugas berikutnya dibuat otomatis.';

  @override
  String get subtasksLabel => 'Checklist';

  @override
  String get addSubtask => 'Tambah item';

  @override
  String get subtaskHint => 'Item checklist';

  @override
  String get removeSubtask => 'Hapus item';

  @override
  String subtaskProgress(int done, int total) {
    return '$done dari $total';
  }

  @override
  String get searchAndFilter => 'Cari & filter';

  @override
  String get searchTasksHint => 'Cari tugas…';

  @override
  String get noMatchingTasks => 'Tidak ada tugas yang cocok';

  @override
  String get noMatchingTasksHint => 'Coba kata kunci atau filter lain.';

  @override
  String get sortLabel => 'Urutkan';

  @override
  String get sortDeadline => 'Tenggat';

  @override
  String get sortPoints => 'Poin';

  @override
  String get sortRecent => 'Terbaru';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAll => 'Semua';

  @override
  String get statusActiveLabel => 'Aktif';

  @override
  String get statusCompletedLabel => 'Selesai';

  @override
  String get statusArchivedLabel => 'Diarsipkan';

  @override
  String levelTitle(int level) {
    return 'Level $level';
  }

  @override
  String levelProgress(int points, int target, int next) {
    return '$points / $target poin ke level $next';
  }

  @override
  String get maxLevelReached => 'Level maksimum tercapai!';

  @override
  String get achievementsTitle => 'Pencapaian';

  @override
  String get achievementUnlocked => 'Pencapaian terbuka!';

  @override
  String get achievementLocked => 'Terkunci';

  @override
  String achievementsProgress(int unlocked, int total) {
    return '$unlocked dari $total terbuka';
  }

  @override
  String get achFirstTaskName => 'Langkah pertama';

  @override
  String get achFirstTaskDesc => 'Selesaikan tugas pertamamu.';

  @override
  String get achTenTasksName => 'Mulai produktif';

  @override
  String get achTenTasksDesc => 'Selesaikan 10 tugas.';

  @override
  String get achFiftyTasksName => 'Mesin produktivitas';

  @override
  String get achFiftyTasksDesc => 'Selesaikan 50 tugas.';

  @override
  String get achHundredTasksName => 'Centurion';

  @override
  String get achHundredTasksDesc => 'Selesaikan 100 tugas.';

  @override
  String get achStreak3Name => 'Mulai panas';

  @override
  String get achStreak3Desc => 'Capai streak 3 hari.';

  @override
  String get achStreak7Name => 'Tak terbendung';

  @override
  String get achStreak7Desc => 'Capai streak 7 hari.';

  @override
  String get achStreak30Name => 'Master kebiasaan';

  @override
  String get achStreak30Desc => 'Capai streak 30 hari.';

  @override
  String get achPoints500Name => 'Pengumpul poin';

  @override
  String get achPoints500Desc => 'Kumpulkan total 500 poin.';

  @override
  String get achPoints1000Name => 'Penimbun poin';

  @override
  String get achPoints1000Desc => 'Kumpulkan total 1000 poin.';

  @override
  String get planRepeatLabel => 'Ulangi';

  @override
  String get planRepeatNone => 'Tidak berulang';

  @override
  String get planRepeatDaily => 'Harian';

  @override
  String get planRepeatWeekly => 'Mingguan';

  @override
  String get planRepeatMonthly => 'Bulanan';

  @override
  String planRepeatEveryDays(Object count) {
    return 'Setiap $count hari';
  }

  @override
  String planRepeatEveryWeeks(Object count) {
    return 'Setiap $count minggu';
  }

  @override
  String planRepeatEveryMonths(Object count) {
    return 'Setiap $count bulan';
  }

  @override
  String get planWeekdayMon => 'Sen';

  @override
  String get planWeekdayTue => 'Sel';

  @override
  String get planWeekdayWed => 'Rab';

  @override
  String get planWeekdayThu => 'Kam';

  @override
  String get planWeekdayFri => 'Jum';

  @override
  String get planWeekdaySat => 'Sab';

  @override
  String get planWeekdaySun => 'Min';

  @override
  String get planRepeatPickWeekday => 'Pilih minimal satu hari dalam seminggu.';

  @override
  String get planRepeatNoEnd => 'Berulang tanpa tanggal akhir';

  @override
  String planRepeatEndsOn(Object date) {
    return 'Berakhir pada $date';
  }

  @override
  String get planRepeatSetEnd => 'Atur akhir';

  @override
  String get planEditScopeTitle => 'Ubah jadwal berulang';

  @override
  String get planEditScopeThis => 'Hanya acara ini';

  @override
  String get planEditScopeFollowing => 'Acara ini dan berikutnya';

  @override
  String get planEditScopeAll => 'Semua acara';

  @override
  String get planDeleteScopeTitle => 'Hapus jadwal berulang';

  @override
  String get planDeleteScopeThis => 'Hapus hari ini saja';

  @override
  String get planDeleteScopeFollowing => 'Hapus ini dan berikutnya';

  @override
  String get planDeleteSeries => 'Hapus seluruh rangkaian';

  @override
  String get planLocationLabel => 'Lokasi';

  @override
  String get planLocationAdd => 'Tambah lokasi';

  @override
  String get planLocationClear => 'Hapus lokasi';

  @override
  String get planLocationPickTitle => 'Pilih lokasi';

  @override
  String get planLocationNameHint => 'Nama tempat atau alamat';

  @override
  String get planLocationTapHint => 'Ketuk peta untuk menaruh pin';

  @override
  String get planLocationSearchHint => 'Cari tempat atau ketik nama';

  @override
  String get planLocationSearchNotFound => 'Tempat tidak ditemukan';

  @override
  String get planLocationUseCurrent => 'Lokasi saya';

  @override
  String get planLocationConfirm => 'Gunakan lokasi ini';

  @override
  String get planLocationOpenFailed => 'Tidak dapat membuka Google Maps';

  @override
  String get planLinkLabel => 'Tautan';

  @override
  String get planLinkHint => 'https://… (meeting, dokumen, tiket)';

  @override
  String get planLinkOpenFailed => 'Tidak dapat membuka tautan';

  @override
  String get planLocationPermissionDenied => 'Izin lokasi ditolak.';

  @override
  String get planLocationServiceOff => 'Layanan lokasi dimatikan.';

  @override
  String get planLocationError => 'Tidak bisa mendapatkan lokasi Anda.';

  @override
  String get navHealth => 'Kesehatan';

  @override
  String get bmiCardTitle => 'BMI kamu';

  @override
  String get bmiNoProfileTitle => 'Pantau kesehatanmu';

  @override
  String get bmiNoProfileMessage =>
      'Isi jenis kelamin, tinggi, dan berat badan untuk melihat BMI — pelatih AI lalu menyusun rekomendasi makan untuk harimu.';

  @override
  String get bmiSetButton => 'Isi data saya';

  @override
  String get bmiFormTitle => 'Data tubuh';

  @override
  String get genderLabel => 'Jenis kelamin';

  @override
  String get genderMale => 'Laki-laki';

  @override
  String get genderFemale => 'Perempuan';

  @override
  String get heightLabel => 'Tinggi (cm)';

  @override
  String get weightLabel => 'Berat (kg)';

  @override
  String get bmiInvalidInput => 'Masukkan tinggi dan berat yang valid.';

  @override
  String get bmiUseLocationTitle => 'Gunakan lokasi saya';

  @override
  String get bmiUseLocationSubtitle =>
      'Rekomendasi makanan disesuaikan dengan masakan umum di tempat tinggalmu.';

  @override
  String get bmiCategoryUnderweight => 'Berat kurang';

  @override
  String get bmiCategoryNormal => 'Sehat';

  @override
  String get bmiCategoryOverweight => 'Berat berlebih';

  @override
  String get bmiCategoryObese => 'Obesitas';

  @override
  String bmiBodySummary(String gender, String height, String weight) {
    return '$gender · $height cm · $weight kg';
  }

  @override
  String get healthMealsTitle => 'Menu hari ini';

  @override
  String get mealBreakfast => 'Sarapan';

  @override
  String get mealLunch => 'Makan siang';

  @override
  String get mealDinner => 'Makan malam';

  @override
  String mealCalories(int kcal) {
    return '$kcal kkal';
  }

  @override
  String get macroProtein => 'Protein';

  @override
  String get macroCarbs => 'Karbo';

  @override
  String get macroFat => 'Lemak';

  @override
  String gramsValue(String grams) {
    return '$grams g';
  }

  @override
  String get healthTotalsTitle => 'Total harian';

  @override
  String get mealsEmptyTitle => 'Belum ada rencana makan';

  @override
  String get mealsEmptyMessage =>
      'Isi data tubuhmu di atas, lalu pelatih AI akan menyusun sarapan, makan siang, dan makan malam untukmu.';

  @override
  String get mealsGenerating => 'Pelatih AI sedang menyiapkan menumu…';

  @override
  String get mealsRegenerate => 'Saran baru';

  @override
  String get mealsGenerated => 'Rekomendasi makan diperbarui.';

  @override
  String get healthAiNotConfigured =>
      'Atur asisten AI di Pengaturan dulu — setelah itu rekomendasi makan bisa dibuat.';

  @override
  String get healthLocationUnavailableTitle => 'Lokasi tidak tersedia';

  @override
  String get healthLocationServiceOffMessage =>
      'Layanan lokasi perangkat sedang mati, jadi rekomendasi makanan tidak akan sesuai daerahmu. Buat tanpa lokasi?';

  @override
  String get healthLocationDeniedMessage =>
      'Izin lokasi ditolak, jadi rekomendasi makanan tidak akan sesuai daerahmu. Buat tanpa lokasi?';

  @override
  String get healthGenerateAnyway => 'Buat saja';

  @override
  String get healthChatHint =>
      'Mau yang lain? Minta ke pelatih AI, mis. \"ganti makan siangku dengan yang lebih ringan\".';

  @override
  String get tourHealthTitle => 'Kesehatan & makan';

  @override
  String get tourHealthBody =>
      'Pantau tubuhmu dan makan lebih cerdas: tab ini menampilkan BMI serta rekomendasi menu harian dari AI.';

  @override
  String get tourHealthBmiTitle => 'Mulai dari data tubuhmu';

  @override
  String get tourHealthBmiBody =>
      'Isi jenis kelamin, tinggi, dan berat untuk melihat BMI — pelatih AI lalu menyusun sarapan, makan siang, dan makan malam lengkap dengan kalori dan gizinya. Mau diganti? Tinggal minta di chat.';
}

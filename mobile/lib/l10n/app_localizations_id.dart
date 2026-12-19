// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => 'Desa musim dingin\nyang kamu bangun bersama teman';

  @override
  String get createVillage => 'Buat desa';

  @override
  String get openByLink => 'Buka tautan undangan';

  @override
  String get myVillages => 'Desaku';

  @override
  String get noVillages =>
      'Belum ada desa. Buat satu atau buka tautan undangan dari teman.';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get createHeading => 'Beri nama desamu';

  @override
  String get villageNameHint => 'mis. Desa Kepingan Salju';

  @override
  String get createCapacity => 'Hingga 6 teman bisa menempati rumah gratis.';

  @override
  String get createButton => 'Buat desa';

  @override
  String get creating => 'Membuat…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return '$count rumah lagi bisa ditempati';
  }

  @override
  String get villageComplete => 'Desa sudah lengkap';

  @override
  String get makeMyHouse => 'Bangun rumahku';

  @override
  String get myHouse => 'Rumahku';

  @override
  String get invite => 'Undang teman';

  @override
  String get deleteVillage => 'Hapus desa';

  @override
  String get deleteConfirmTitle => 'Hapus desa ini?';

  @override
  String deleteConfirmBody(int count) {
    return 'Semua $count rumah, foto, dan pesan akan dihapus permanen.';
  }

  @override
  String get deleteButton => 'Hapus desa dan semua rumah';

  @override
  String get loadFailed => 'Gagal memuat desa';

  @override
  String get retry => 'Coba lagi';

  @override
  String get notFoundTitle => 'Desa tidak ditemukan';

  @override
  String get notFoundBody => 'Tautannya mungkin salah atau desa sudah dihapus.';

  @override
  String claimTitle(int slot) {
    return 'Bangun di kavling $slot';
  }

  @override
  String get firstHouseIntro => 'Desamu sudah siap! Bangun rumah pertama?';

  @override
  String get nickname => 'Nama panggilan';

  @override
  String get nicknameHint => 'Nama yang dikenali temanmu';

  @override
  String get houseStyle => 'Jenis rumah';

  @override
  String get photo => 'Foto';

  @override
  String get optional => '(opsional)';

  @override
  String get choosePhoto => 'Pilih foto';

  @override
  String get changePhoto => 'Ganti foto';

  @override
  String get addPhoto => 'Tambah foto';

  @override
  String get removePhoto => 'Hapus foto';

  @override
  String get message => 'Pesan';

  @override
  String get messageHint => 'Sepatah kata untuk tetangga desa';

  @override
  String get visibilityNote =>
      'Nama panggilan, pesan, dan fotomu terlihat oleh siapa pun yang punya tautan desa ini.';

  @override
  String get submitHouse => 'Selesaikan rumahku';

  @override
  String get submitting => 'Membangun…';

  @override
  String moveToSlot(int slot) {
    return 'Pindah ke kavling kosong $slot';
  }

  @override
  String frameTitle(String name) {
    return 'Rumah mungil $name';
  }

  @override
  String get noMessage => 'Tidak ada pesan.';

  @override
  String joinedOn(String date) {
    return 'Pindah $date';
  }

  @override
  String get report => 'Laporkan konten tidak pantas';

  @override
  String get reported => 'Laporan diterima. Kami akan memeriksanya.';

  @override
  String get removeMine => 'Kosongkan rumahku';

  @override
  String get removeAsOwner => 'Kosongkan rumah ini (pemilik)';

  @override
  String get removeConfirm =>
      'Kosongkan rumah ini? Foto dan pesannya akan dihapus.';

  @override
  String get cancel => 'Batal';

  @override
  String get removeButton => 'Kosongkan rumah';

  @override
  String get photoLoadFailed => 'Gagal memuat foto.';

  @override
  String get inviteTitle => 'Undang teman';

  @override
  String inviteBody(int count) {
    return 'Sisa $count rumah.';
  }

  @override
  String get copyLink => 'Salin tautan';

  @override
  String get linkCopied => 'Tautan undangan disalin.';

  @override
  String get shareLink => 'Bagikan';

  @override
  String get inviteNote => 'Bagikan hanya ke orang yang kamu percaya.';

  @override
  String shareText(String url) {
    return 'Bangun rumah di desa musim dingin kami! $url';
  }

  @override
  String litUp(String name) {
    return 'Rumah $name menyala!';
  }

  @override
  String get photoFailedAfterClaim =>
      'Rumahmu sudah jadi, tapi fotonya gagal diunggah. Ketuk rumahmu untuk mencoba lagi.';

  @override
  String get alreadyHaveHouse => 'Kamu sudah punya rumah di sini.';

  @override
  String houseRemoved(String name) {
    return 'Rumah $name sudah dikosongkan.';
  }

  @override
  String get openLinkTitle => 'Buka tautan undangan';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => 'Buka';

  @override
  String get linkInvalid => 'Periksa tautan undangannya.';

  @override
  String get nameRequired => 'Masukkan nama desa.';

  @override
  String get nameTooLong => 'Maksimal 20 karakter.';

  @override
  String get nicknameRequired => 'Masukkan nama panggilan.';

  @override
  String get nicknameTooLong => 'Maksimal 10 karakter.';

  @override
  String get messageTooLong => 'Maksimal 60 karakter.';

  @override
  String get errRateLimited =>
      'Terlalu banyak permintaan. Coba lagi sebentar lagi.';

  @override
  String get errNetwork =>
      'Kamu sedang offline. Periksa koneksi lalu coba lagi.';

  @override
  String get errForbidden => 'Kamu tidak punya izin untuk itu.';

  @override
  String get errPhotoTooLarge => 'Ukuran foto terlalu besar.';

  @override
  String get errPhotoUnsupported => 'Format foto tidak didukung.';

  @override
  String get errNotFound => 'Tidak ditemukan.';

  @override
  String get errServer => 'Terjadi masalah sementara. Coba lagi sebentar lagi.';

  @override
  String get errSlotTaken =>
      'Seseorang baru saja mengambil kavling ini. Drafmu tetap tersimpan — pilih kavling kosong lain.';

  @override
  String get errVillageFull =>
      'Semua kavling yang terbuka sudah terisi. Perluas desa atau buat desa baru.';

  @override
  String get errAlreadyJoined => 'Perangkat ini sudah punya rumah di desa ini.';

  @override
  String get errNoServer => 'Server belum dikonfigurasi (build pengembangan).';

  @override
  String milestoneHint(int remaining, String reward) {
    return '$remaining teman lagi untuk membuka “$reward” 🎁';
  }

  @override
  String get decorAurora => 'Langit aurora';

  @override
  String get growBig => 'Perluas desa';

  @override
  String get useCredit => 'Pakai tiket yang kamu punya';

  @override
  String get upgradeWaiting => 'Mengonfirmasi pembelian…';

  @override
  String get purchasePendingApproval =>
      'Menunggu persetujuan pembayaran. Tiket akan ditambahkan otomatis setelah disetujui.';

  @override
  String get purchaseWillArrive =>
      'Setelah pembayaran dikonfirmasi, tiket akan ditambahkan otomatis. Kamu juga bisa mencoba lagi.';

  @override
  String get purchasePassArrived =>
      'Pembayaranmu disetujui dan tiketmu sudah masuk. Gunakan di Perluas desa.';

  @override
  String get restorePurchases => 'Pulihkan pembelian';

  @override
  String get restored => 'Pembelian dipulihkan.';

  @override
  String get purchasesUnavailable => 'Pembelian segera hadir';

  @override
  String get errNoCredit => 'Tidak ada tiket yang bisa dipakai.';

  @override
  String get errAlreadyBig => 'Desa ini sudah berukuran maksimal (60 rumah).';

  @override
  String get errPurchaseFailed => 'Pembelian tidak selesai. Silakan coba lagi.';

  @override
  String get doorDirection => 'Arah pintu';

  @override
  String get dirFrontLeft => 'Depan kiri';

  @override
  String get dirFrontRight => 'Depan kanan';

  @override
  String get dirBackRight => 'Belakang kanan';

  @override
  String get dirBackLeft => 'Belakang kiri';

  @override
  String get dirTowardCentre => 'Ke arah tengah';

  @override
  String districtOpened(String name) {
    return '3 kavling baru terbuka di $name!';
  }

  @override
  String lockedDistrict(String name) {
    return '$name (belum terbuka) · buka dengan memperluas desa';
  }

  @override
  String get pickDistrict => 'Lorong mana yang dibuka?';

  @override
  String get districtHalf => 'Setengah terbuka';

  @override
  String buyDistrict(String price) {
    return 'Perluas seharga $price';
  }

  @override
  String maxVillage(int max) {
    return 'Sudah desa terbesar ($max)';
  }

  @override
  String get editLook => '🎨 Hias';

  @override
  String get editLookMenu => 'Hias desa (jalan & dekorasi)';

  @override
  String get pathStyleTitle => 'Jalan';

  @override
  String get pathDirt => 'Tanah';

  @override
  String get pathStones => 'Batu pijakan';

  @override
  String get pathBrick => 'Bata';

  @override
  String get pathSnow => 'Salju';

  @override
  String get lookHint =>
      'Seret lingkaran di bawah dekorasi untuk memindahkannya.';

  @override
  String get resetDecor => 'Atur ulang dekorasi';

  @override
  String get saveLook => 'Simpan';

  @override
  String get savingLook => 'Menyimpan…';

  @override
  String get lookSaved => 'Dekorasi desa disimpan.';

  @override
  String itemsTitle(int count, int max) {
    return 'Hiasan $count/$max';
  }

  @override
  String get removeItem => '✕ Lepas';

  @override
  String get itemsFull =>
      'Semua hiasan sudah dipasang. Lepas satu untuk menambah yang lain.';

  @override
  String get itemNoRoom =>
      'Tidak ada tempat lagi. Pindahkan hiasan untuk memberi ruang.';

  @override
  String get itemLamp => 'Lampu jalan';

  @override
  String get itemBench => 'Bangku';

  @override
  String get itemSled => 'Kereta salju';

  @override
  String get itemSnowmanLantern => 'Lentera manusia salju';

  @override
  String get itemBush => 'Semak';

  @override
  String get itemSignpost => 'Papan penunjuk';

  @override
  String get itemFir => 'Cemara kecil';

  @override
  String get itemPines => 'Rumpun cemara';

  @override
  String get itemRock => 'Batu';

  @override
  String get signIn => 'Masuk';

  @override
  String get continueWithGoogle => 'Lanjutkan dengan Google';

  @override
  String get continueWithApple => 'Lanjutkan dengan Apple';

  @override
  String get signOut => 'Keluar';

  @override
  String get deleteAccount => 'Hapus akun';

  @override
  String get deleteAccountTitle => 'Hapus akunmu?';

  @override
  String get deleteAccountBody =>
      'Semua desa, rumah, dan fotomu akan dihapus dan tidak bisa dikembalikan.';

  @override
  String get deleteAccountButton => 'Hapus';

  @override
  String get accountDeleted => 'Akunmu sudah dihapus.';

  @override
  String get errSignIn => 'Gagal masuk. Coba lagi.';

  @override
  String get privateVillage => 'Desa privat';

  @override
  String get members => 'Anggota';

  @override
  String get requestJoin => 'Minta bergabung';

  @override
  String get joinPending => 'Menunggu persetujuan';

  @override
  String get approve => 'Setujui';

  @override
  String get decline => 'Tolak';

  @override
  String get removeMember => 'Keluarkan';

  @override
  String get noMembers => 'Belum ada';

  @override
  String get block => 'Blokir';

  @override
  String get unblock => 'Buka blokir';

  @override
  String get blockedHouse => 'Rumah diblokir';

  @override
  String get newVillageWithFriends => 'Buat desa baru dengan teman lain';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tetangga baru pindah ke sini!',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => 'Momen terbaikmu tahun ini?';

  @override
  String get messagePrompt2 => 'Hal yang ingin dilakukan bersama tahun depan?';

  @override
  String get messagePrompt3 => 'Satu hal yang membuatmu tersenyum tahun ini?';

  @override
  String get giftsTitle => 'Hadiah';

  @override
  String get giveGift => 'Tinggalkan hadiah di pintu ini';

  @override
  String get giftSnowman => 'Boneka salju';

  @override
  String get giftGift => 'Hadiah';

  @override
  String get giftCocoa => 'Cokelat';

  @override
  String get giftStar => 'Bintang';

  @override
  String giftSent(String name) {
    return 'Sudah ditaruh di pintu $name!';
  }

  @override
  String get giftNeedHouse =>
      'Bangun rumahmu dulu untuk meninggalkan hadiah bagi tetangga.';

  @override
  String get seatTitle => 'Simpan tempat untuk teman';

  @override
  String get seatLead =>
      'Ada teman yang benar-benar kamu ingin datang? Tulis namanya untuk menyimpan satu kavling kosong dan membuat tautan khusus untuknya.';

  @override
  String get seatName => 'Nama teman';

  @override
  String get seatNamePlaceholder => 'mis. Langit';

  @override
  String get seatReserve => 'Simpan tempat';

  @override
  String get seatCopyLink => 'Salin tautan';

  @override
  String get seatRelease => 'Lepas';

  @override
  String seatCopied(String name) {
    return 'Tautan untuk $name disalin. Kirimkan kepadanya.';
  }

  @override
  String get seatNoFree => 'Tidak ada kavling kosong yang bisa disimpan.';

  @override
  String seatChip(String name) {
    return 'Tempat $name';
  }

  @override
  String seatReservedFor(String name) {
    return 'Kavling ini disimpan untuk $name. Pilih kavling kosong lain.';
  }

  @override
  String seatWelcome(String name) {
    return 'Kami sudah menyimpan tempat untukmu, $name! Namanya boleh diganti.';
  }

  @override
  String get seatGone =>
      'Tempat yang disimpan untukmu sudah tidak ada. Bangun di kavling kosong lain.';

  @override
  String get seatFailed =>
      'Tempat tidak bisa disimpan. Coba lagi sebentar lagi.';

  @override
  String get seatSlotTaken => 'Teman lain baru saja pindah ke kavling itu.';

  @override
  String seatShareText(String name) {
    return '$name, aku sudah simpan tempat untukmu di desa musim dingin kita ❄️ Ayo bangun rumahmu!';
  }

  @override
  String get errSeatReserved =>
      'Kavling ini disimpan untuk teman lain. Pilih kavling kosong lain.';

  @override
  String get weatherLight => 'Hari ini salju tipis beterbangan di desa kita ❄️';

  @override
  String get weatherSteady => 'Hari ini salju turun pelan di desa kita ❄️';

  @override
  String get weatherHeavy => 'Hari ini salju tebal turun di desa kita ❄️';

  @override
  String get newsSince => 'Sejak kunjungan terakhirmu';

  @override
  String newsJoinedOne(String name) {
    return '$name baru pindah';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a dan $b baru pindah';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name dan $count lainnya baru pindah',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hadiah baru di depan rumahmu',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => 'Disimpan hari ini';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Belum datang · menunggu $count hari',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => 'Kirim lagi';

  @override
  String get eventSnow => 'Turunkan salju';

  @override
  String get eventNightOn => 'Malam pekat';

  @override
  String get eventNightOff => 'Kembali ke senja';

  @override
  String get eventBell => 'Bunyikan lonceng';

  @override
  String get eventFireworks => 'Kembang api';

  @override
  String get knockButton => 'Tok tok';

  @override
  String get knockBubble => 'Tok tok!';

  @override
  String get snowmanTitle => 'Manusia salju desa';

  @override
  String get snowmanLead =>
      'Setiap warga bisa menggulingkan bola salju sekali sehari. Makin sering digulingkan, makin besar, lalu dapat topi, hidung, dan syal.';

  @override
  String snowmanProgress(int count, int left) {
    return 'Sudah digulingkan $count kali · $left lagi sampai jadi';
  }

  @override
  String snowmanDone(int count) {
    return 'Manusia salju sudah jadi! ⛄ Sudah digulingkan $count kali';
  }

  @override
  String snowmanToday(String names) {
    return 'Menggulingkan hari ini: $names';
  }

  @override
  String get snowmanNobodyToday => 'Belum ada yang menggulingkan hari ini';

  @override
  String get snowmanRoll => 'Gulingkan bola salju';

  @override
  String get snowmanRolled =>
      'Kamu sudah menggulingkan hari ini · Datang lagi besok';

  @override
  String get snowmanNeedHouse => 'Pindah ke sini untuk ikut menggulingkan';

  @override
  String get snowmanFailed =>
      'Bola salju tidak bisa digulingkan. Coba lagi sebentar lagi.';

  @override
  String snowmanMapLabel(int count) {
    return 'Manusia salju (digulingkan $count kali)';
  }

  @override
  String get coachCreate => 'Ketuk di sini untuk membuat desa kita';

  @override
  String get coachClaim => 'Ketuk di sini untuk membangun rumahmu di desa';

  @override
  String get coachInvite => 'Ketuk di sini untuk kirim link undangan ke teman';

  @override
  String get coachFrame =>
      'Ketuk rumah yang bersinar. Foto dan pesan akan terbuka';

  @override
  String get coachSkip => 'Lewati';
}

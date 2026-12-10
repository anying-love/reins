// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appSettings => 'Pengaturan';

  @override
  String get appOk => 'OK';

  @override
  String get appCancel => 'Batal';

  @override
  String get appSave => 'Simpan';

  @override
  String get appDelete => 'Hapus';

  @override
  String get appClose => 'Tutup';

  @override
  String get appRetry => 'Coba lagi';

  @override
  String get appSelect => 'Pilih';

  @override
  String get drawerChats => 'Percakapan';

  @override
  String get chatPromptLabel => 'Prompt';

  @override
  String get chatCopy => 'Salin';

  @override
  String get chatCopied => 'Disalin ke papan klip';

  @override
  String get codeWrapLines => 'Lipat baris';

  @override
  String get codeScrollLines => 'Gulir horizontal';

  @override
  String get chatSelectText => 'Pilih teks';

  @override
  String get chatRegenerate => 'Buat ulang';

  @override
  String get chatEdit => 'Edit';

  @override
  String get chatEditMessage => 'Edit pesan';

  @override
  String get chatDeleteMessageTitle => 'Hapus pesan?';

  @override
  String get chatActionUndoable => 'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get chatThought => 'Pemikiran';

  @override
  String get chatPhotoPermissionTitle => 'Izin foto ditolak';

  @override
  String get chatPhotoPermissionBody =>
      'Silakan izinkan akses ke foto di pengaturan sistem.';

  @override
  String get modelSelectTitle => 'Pilih model';

  @override
  String get modelChangeTitle => 'Ganti model';

  @override
  String get modelNoneFound => 'Tidak ada model ditemukan.';

  @override
  String get modelFetchError =>
      'Terjadi kesalahan saat mengambil model.\nPeriksa alamat API Anda dan coba lagi.';

  @override
  String get modelSearchHint => 'Cari model';

  @override
  String get modelRefresh => 'Segarkan model';

  @override
  String get modelAddManually => 'Manual';

  @override
  String get modelDiscoveryUnsupported =>
      'API ini tidak mendukung penemuan model otomatis. Masukkan nama model secara manual.';

  @override
  String get apiTitle => 'API';

  @override
  String get apiAddressLabel => 'Alamat API';

  @override
  String get apiAddressHint => 'https://api.example.com/v1';

  @override
  String get apiKeyLabel => 'Kunci API';

  @override
  String get apiKeyHint =>
      'Dikirim sebagai token Bearer. Kosongkan jika endpoint tidak memerlukan autentikasi.';

  @override
  String get apiKeyShow => 'Tampilkan kunci';

  @override
  String get apiKeyHide => 'Sembunyikan kunci';

  @override
  String get apiKeyClear => 'Hapus kunci';

  @override
  String get apiAddressRequired => 'Masukkan alamat API.';

  @override
  String get apiAddressInvalid =>
      'Alamat API tidak valid. Gunakan: https://<host>[/v1]';

  @override
  String get apiAddressHttpsRequired =>
      'Alamat API harus memakai HTTPS. http:// plaintext tidak diizinkan.';

  @override
  String get apiTestConnection => 'Uji Koneksi';

  @override
  String get apiTestSuccess => 'Koneksi berhasil.';

  @override
  String get apiModelManualEntry => 'Masukkan nama model secara manual';

  @override
  String get apiModelManualHint => 'mis. gpt-4o-mini';

  @override
  String get themesTitle => 'Tema';

  @override
  String get themesCurrent => 'Ini adalah tema Anda saat ini';

  @override
  String get themeRed => 'Merah';

  @override
  String get themeBlue => 'Biru';

  @override
  String get themePurple => 'Ungu';

  @override
  String get themeOrange => 'Oranye';

  @override
  String get themeGreen => 'Hijau';

  @override
  String get themeGrey => 'Abu-abu';

  @override
  String get themeCustom => 'Kustom';

  @override
  String get languageTitle => 'Bahasa';

  @override
  String get languageSystemDefault => 'Ikuti sistem';

  @override
  String get languageEnglish => 'Inggris';

  @override
  String get languageChinese => 'Tionghoa Sederhana';

  @override
  String get languageFrench => 'Prancis';

  @override
  String get languagePortuguese => 'Portugis';

  @override
  String get languageIndonesian => 'Indonesia';

  @override
  String get languageTurkish => 'Turki';

  @override
  String get errorNetworkLost =>
      'Koneksi jaringan terputus. Periksa alamat API atau koneksi internet Anda.';

  @override
  String get errorTimeout =>
      'Permintaan kehabisan waktu. Periksa alamat API atau coba lagi.';

  @override
  String get errorNetworkUnreachable =>
      'Tidak dapat menghubungi API. Periksa alamat dan koneksi internet Anda.';

  @override
  String get errorTls =>
      'Handshake TLS gagal. Periksa alamat API dan sertifikatnya.';

  @override
  String get errorInvalidResponse =>
      'API mengembalikan respons yang tidak dapat diurai.';

  @override
  String get errorGeneric => 'Terjadi kesalahan.';

  @override
  String get httpError400 =>
      'Permintaan tidak valid. Periksa alamat API dan parameter permintaan.';

  @override
  String get httpError401 => 'Tidak diotorisasi. Periksa kunci API Anda.';

  @override
  String get httpError403 =>
      'Akses dilarang. Kunci API tidak memiliki izin untuk permintaan ini.';

  @override
  String get httpError404 =>
      'Tidak ditemukan. Periksa alamat API dan endpoint-nya.';

  @override
  String get httpError408 => 'Permintaan kehabisan waktu. Silakan coba lagi.';

  @override
  String get httpError429 =>
      'Terlalu banyak permintaan. Silakan tunggu dan coba lagi.';

  @override
  String get httpError500 =>
      'Kesalahan internal server. API mengalami masalah.';

  @override
  String get httpError502 =>
      'Bad gateway. Mungkin ada masalah dengan API atau proxy.';

  @override
  String get httpError503 =>
      'Layanan tidak tersedia. API sedang tidak aktif sementara.';

  @override
  String get httpError504 =>
      'Gateway kehabisan waktu. API terlalu lama merespons.';

  @override
  String get httpErrorOther => 'API mengembalikan kesalahan.';

  @override
  String get preset01Title => 'Brainstorm ide';

  @override
  String get preset01Subtitle =>
      'untuk menyalakan kreativitas dan memecahkan tantangan';

  @override
  String get preset01Prompt =>
      'Bisa bantu saya membuat 10 ide inovatif untuk startup yang berfokus pada energi terbarukan dan teknologi?';

  @override
  String get preset02Title => 'Rencanakan perjalanan';

  @override
  String get preset02Subtitle => 'dengan itinerary lengkap dan rekomendasi';

  @override
  String get preset02Prompt =>
      'Saya ingin merencanakan perjalanan 5 hari ke Paris, Prancis, termasuk tempat wajib dikunjungi, restoran, dan saran transportasi.';

  @override
  String get preset03Title => 'Pelajari keterampilan baru';

  @override
  String get preset03Subtitle => 'dengan rencana bertahap yang terstruktur';

  @override
  String get preset03Prompt =>
      'Bantu saya membuat rencana belajar 3 bulan untuk menguasai lukisan digital sebagai pemula.';

  @override
  String get preset04Title => 'Tulis sebuah cerita';

  @override
  String get preset04Subtitle =>
      'yang memikat pembaca dengan detail yang vivid';

  @override
  String get preset04Prompt =>
      'Buat cerita fiksi ilmiah pendek tentang dunia di mana AI mengendalikan semua aspek kehidupan sehari-hari.';

  @override
  String get preset05Title => 'Rancang jadwal latihan';

  @override
  String get preset05Subtitle => 'untuk mencapai target kebugaran';

  @override
  String get preset05Prompt =>
      'Saya ingin jadwal latihan 4 minggu untuk membentuk otot dan meningkatkan daya tahan. Sertakan gerakan, repetisi, dan hari istirahat.';

  @override
  String get preset06Title => 'Masakkan hidangan';

  @override
  String get preset06Subtitle =>
      'dengan resep sederhana dan langkah yang jelas';

  @override
  String get preset06Prompt =>
      'Beri saya resep lasagna rumahan yang lengkap, termasuk semua bahan dan langkah memasakannya.';

  @override
  String get preset07Title => 'Jelaskan sebuah konsep';

  @override
  String get preset07Subtitle => 'dengan cara yang mudah dipahami';

  @override
  String get preset07Prompt =>
      'Jelaskan konsep teknologi blockchain seolah-olah Anda mengajar anak usia 10 tahun.';

  @override
  String get preset08Title => 'Atasi sebuah masalah';

  @override
  String get preset08Subtitle =>
      'dengan saran praktis dan bisa ditindaklanjuti';

  @override
  String get preset08Prompt =>
      'Saya kesulitan menahan rasa malas. Bisakah Anda memberi strategi untuk mengatasinya dan meningkatkan produktivitas?';

  @override
  String get preset09Title => 'Siapkan sebuah wawancara';

  @override
  String get preset09Subtitle => 'dengan pertanyaan umum dan tips';

  @override
  String get preset09Prompt =>
      'Bantu saya bersiap untuk wawancara rekayasa perangkat lunak, termasuk tantangan coding dan pertanyaan perilaku yang mungkin muncul.';

  @override
  String get preset10Title => 'Tingkatkan kualitas menulis';

  @override
  String get preset10Subtitle =>
      'dengan tips untuk memoles dan memperkaya teks';

  @override
  String get preset10Prompt =>
      'Saya punya draf email untuk profesor saya. Bisakah Anda membantu memperbaiki nada dan kejelasannya?';

  @override
  String get preset11Title => 'Pelajari sebuah topik';

  @override
  String get preset11Subtitle => 'dengan informasi yang jelas dan ringkas';

  @override
  String get preset11Prompt =>
      'Ajarkan saya dasar-dasar kecerdasan buatan serta penerapannya dalam kehidupan sehari-hari.';

  @override
  String get preset12Title => 'Buat sebuah tabel';

  @override
  String get preset12Subtitle => 'untuk merapikan informasi';

  @override
  String get preset12Prompt =>
      'Buat tabel perbandingan tiga ponsel: iPhone 15, Samsung Galaxy S23, dan Google Pixel 8. Sertakan kolom fitur, harga, dan daya tahan baterai.';

  @override
  String get preset13Title => 'Susun rencana makan';

  @override
  String get preset13Subtitle => 'yang sesuai kebutuhan diet tertentu';

  @override
  String get preset13Prompt =>
      'Saya butuh rencana makan vegan 5 hari yang mencakup sarapan, makan siang, dan makan malam. Buatlah yang bergizi dan mudah disiapkan.';

  @override
  String get preset14Title => 'Temukan inspirasi';

  @override
  String get preset14Subtitle => 'untuk mengatasi kebuntuan kreatif';

  @override
  String get preset14Prompt =>
      'Berikan 5 ide unik untuk artikel blog tentang hidup berkelanjutan dan kebiasaan ramah lingkungan.';

  @override
  String get preset15Title => 'Analisis data';

  @override
  String get preset15Subtitle => 'untuk menemukan insight dan tren';

  @override
  String get preset15Prompt =>
      'Berdasarkan data penjualan bulanan berikut, bantu saya mengidentifikasi tren dan memberi saran perbaikan.';

  @override
  String get preset16Title => 'Tulis sebuah puisi';

  @override
  String get preset16Subtitle => 'yang menangkap emosi dan kedalaman';

  @override
  String get preset16Prompt =>
      'Tulis puisi romantis tentang menemukan cinta di tempat yang tak terduga.';

  @override
  String get preset17Title => 'Buat sebuah daftar';

  @override
  String get preset17Subtitle => 'item yang berkaitan dengan suatu topik';

  @override
  String get preset17Prompt =>
      'Berikan daftar 10 buku yang perlu dibaca untuk meningkatkan kemampuan public speaking.';

  @override
  String get preset18Title => 'Susun sebuah pidato';

  @override
  String get preset18Subtitle => 'untuk acara khusus';

  @override
  String get preset18Prompt =>
      'Bantu saya menulis pidato yang tulus untuk pernikahan teman baik saya. Sertakan kenangan dan ucapan harbanya.';

  @override
  String get preset19Title => 'Rancang anggaran';

  @override
  String get preset19Subtitle => 'untuk mengelola pengeluaran secara efektif';

  @override
  String get preset19Prompt =>
      'Penghasilan saya 3.000 dolar AS per bulan. Bantu saya membuat anggaran bulanan untuk tabungan, sewa, belanja, dan hiburan.';

  @override
  String get preset20Title => 'Pelajari sebuah bahasa';

  @override
  String get preset20Subtitle => 'dengan frasa dasar dan tips';

  @override
  String get preset20Prompt =>
      'Ajarkan saya 10 frasa penting dalam bahasa Spanyol untuk bepergian ke Spanyol.';

  @override
  String get preset21Title => 'Rencanakan sebuah acara';

  @override
  String get preset21Subtitle => 'dengan semua detail yang diperlukan';

  @override
  String get preset21Prompt =>
      'Saya ingin merencanakan pesta ultah kejutan untuk pasangan saya. Bisa bantu menyusun rencana yang mencakup tema, lokasi, dan kegiatannya?';

  @override
  String get preset22Title => 'Tulis surat lamaran';

  @override
  String get preset22Subtitle => 'yang menonjolkan kekuatan Anda';

  @override
  String get preset22Prompt =>
      'Bantu saya menulis surat lamaran untuk lowongan rekayasa perangkat lunak. Tunjukkan kemampuan pemrograman dan pengalaman proyek saya.';

  @override
  String get preset23Title => 'Buat daftar kegiatan';

  @override
  String get preset23Subtitle => 'seru yang bisa dicoba';

  @override
  String get preset23Prompt =>
      'Sarankan 10 aktivitas akhir pekan yang menyenangkan untuk sekelompok teman di kota.';

  @override
  String get preset24Title => 'Ringkas sebuah buku';

  @override
  String get preset24Subtitle => 'menjadi poin-poin penting dan pelajaran';

  @override
  String get preset24Prompt =>
      'Berikan ringkasan buku \'Atomic Habits\' karya James Clear, dengan fokus pada prinsip-prinsip utamanya.';

  @override
  String get preset25Title => 'Rancang taman';

  @override
  String get preset25Subtitle => 'dengan denah dan ide tanaman';

  @override
  String get preset25Prompt =>
      'Saya punya halaman belakang kecil. Bisa saran tata letaman dengan tanaman yang cocok untuk pemula?';

  @override
  String get preset26Title => 'Tulis sebuah ulasan';

  @override
  String get preset26Subtitle =>
      'untuk memberikan masukan yang jelas dan jujur';

  @override
  String get preset26Prompt =>
      'Bantu saya menulis ulasan untuk film Marvel terbaru. Sertakan kelebihan dan hal yang perlu diperbaiki.';

  @override
  String get preset27Title => 'Selesaikan teka-teki';

  @override
  String get preset27Subtitle => 'untuk menguji kemampuan penalaran Anda';

  @override
  String get preset27Prompt =>
      'Bisa bantu saya menyelesaikan puzzle Sudoku ini? Berikut grid saat ini: [sertakan grid].';

  @override
  String get preset28Title => 'Dapatkan tips perjalanan';

  @override
  String get preset28Subtitle => 'untuk suatu destinasi';

  @override
  String get preset28Prompt =>
      'Bulan depan saya berkunjung ke Roma, Italia. Bisa memberi tips perjalanan, termasuk kebiasaan lokal dan transportasi?';

  @override
  String get preset29Title => 'Temukan permata tersembunyi';

  @override
  String get preset29Subtitle => 'untuk menjelajahi destinasi unik';

  @override
  String get preset29Prompt =>
      'Sarankan 5 tempat tersembunyi di Tokyo yang sering terlewat oleh wisatawan, beserta alasan kenapa layak dikunjungi.';

  @override
  String get preset30Title => 'Susun jadwal belajar';

  @override
  String get preset30Subtitle => 'untuk bersiap menghadapi ujian';

  @override
  String get preset30Prompt =>
      'Bantu saya membuat rencana belajar 2 minggu untuk ujian biologi mendatang, mencakup topik utama dan menyisipkan waktu istirahat.';

  @override
  String get preset31Title => 'Pahami sebuah proses';

  @override
  String get preset31Subtitle => 'dengan panduan langkah demi langkah';

  @override
  String get preset31Prompt =>
      'Jelaskan proses fotosintesis pada tumbuhan langkah demi langkah dengan cara yang sederhana dan ringkas.';

  @override
  String get preset32Title => 'Tingkatkan produktivitas';

  @override
  String get preset32Subtitle => 'dengan strategi yang bisa dijalankan';

  @override
  String get preset32Prompt =>
      'Apa saja teknik manajemen waktu efektif untuk menyeimbangkan pekerjaan, belajar, dan kehidupan pribadi?';

  @override
  String get preset33Title => 'Dapatkan saran hubungan';

  @override
  String get preset33Subtitle => 'untuk menghadapi tantangan secara efektif';

  @override
  String get preset33Prompt =>
      'Saya pernah salah paham dengan teman saya. Bagaimana cara mendekati dia untuk menyelesaikan masalah dan membangun kembali kepercayaan?';

  @override
  String get preset34Title => 'Jelajahi pilihan karier';

  @override
  String get preset34Subtitle =>
      'yang selaras dengan keterampilan dan minat Anda';

  @override
  String get preset34Prompt =>
      'Saya mahir dalam desain grafis dan menyukai bercerita. Karier apa yang mungkin cocok untuk saya?';

  @override
  String get preset35Title => 'Buat daftar barang bawaan';

  @override
  String get preset35Subtitle => 'yang sesuai dengan destinasi perjalanan';

  @override
  String get preset35Prompt =>
      'Saya akan bepergian 10 hari ke Islandia saat musim dingin. Apa yang perlu saya bawa agar nyaman dan siap?';

  @override
  String get preset36Title => 'Dapatkan ide hadiah';

  @override
  String get preset36Subtitle => 'untuk segala acara';

  @override
  String get preset36Prompt =>
      'Saya mencari hadiah ulang tahun untuk keponakan saya yang berumur 10 tahun dan menyukai sains serta teka-teki. Bisa memberi ide?';

  @override
  String get preset37Title => 'Buat panduan meditasi';

  @override
  String get preset37Subtitle => 'untuk relaksasi dan kesadaran penuh';

  @override
  String get preset37Prompt =>
      'Berikan skrip meditasi terpandu selama 10 menit untuk membantu mengurangi stres dan meningkatkan fokus.';

  @override
  String get preset38Title => 'Pelajari fakta seru';

  @override
  String get preset38Subtitle => 'untuk mengejutkan dan menghibur orang lain';

  @override
  String get preset38Prompt =>
      'Ceritakan satu fakta menyenangkan dan mengejutkan tentang eksplorasi antariksa.';

  @override
  String get preset39Title => 'Adakan malam kuis';

  @override
  String get preset39Subtitle => 'dengan pertanyaan yang menarik';

  @override
  String get preset39Prompt =>
      'Buat set 10 pertanyaan kuis tentang sejarah dunia untuk malam permainan.';

  @override
  String get preset40Title => 'Rencanakan perjalanan hemat';

  @override
  String get preset40Subtitle => 'tanpa mengorbankan pengalaman';

  @override
  String get preset40Prompt =>
      'Bagaimana cara merencanakan perjalanan 3 hari ke New York dengan anggaran 500 dolar AS? Sertakan aktivitas dan pilihan makanan.';

  @override
  String get preset41Title => 'Tulis surat terima kasih';

  @override
  String get preset41Subtitle =>
      'untuk menyampaikan rasa terima kasih dengan tulus';

  @override
  String get preset41Prompt =>
      'Bantu saya menyusun email terima kasih untuk mentor saya atas bimbingannya selama magang.';

  @override
  String get preset42Title => 'Singkapkan sebuah mitos';

  @override
  String get preset42Subtitle => 'dengan informasi yang akurat';

  @override
  String get preset42Prompt =>
      'Apakah benar-benar membunyikan ruas jari menyebabkan artritis? Berikan informasi berbasis bukti.';

  @override
  String get preset43Title => 'Rencanakan proyek kreatif';

  @override
  String get preset43Subtitle => 'dari konsep hingga eksekusi';

  @override
  String get preset43Prompt =>
      'Saya ingin memulai seri fotografi yang menangkap kehidupan sehari-hari di kota saya. Bisa bantu merencanakan proyek ini?';

  @override
  String get preset44Title => 'Pelajari landmark terkenal';

  @override
  String get preset44Subtitle => 'dan makna sejarah di baliknya';

  @override
  String get preset44Prompt =>
      'Ceritakan kisah di balik pembangunan Menara Eiffel dan mengapa ia menjadi ikon.';

  @override
  String get preset45Title => 'Dapatkan motivasi latihan';

  @override
  String get preset45Subtitle => 'untuk mencapai target kebugaran Anda';

  @override
  String get preset45Prompt =>
      'Saya kesulitan menjaga konsistensi latihan. Bisa memberi tips motivasi dan rutinitas sederhana agar saya kembali jalannya?';

  @override
  String get preset46Title => 'Tulis deskripsi pekerjaan';

  @override
  String get preset46Subtitle => 'untuk posisi baru di tim Anda';

  @override
  String get preset46Prompt =>
      'Buat deskripsi pekerjaan untuk posisi web developer junior, dengan fokus pada keterampilan yang dibutuhkan dan tanggung jawabannya.';

  @override
  String get preset47Title => 'Buat bucket list';

  @override
  String get preset47Subtitle => 'untuk pengalaman yang tak terlupakan';

  @override
  String get preset47Prompt =>
      'Bantu saya membuat bucket list berisi 20 aktivitas unik untuk dicoba sebelum usia 40 tahun.';

  @override
  String get preset48Title => 'Rancang menu';

  @override
  String get preset48Subtitle => 'untuk pesta makan malam yang akan datang';

  @override
  String get preset48Prompt =>
      'Bisa menyarankan susunan menu tiga hidangan untuk pesta makan malam, termasuk pembuka, hidangan utama, dan tatlı?';

  @override
  String get preset49Title => 'Tulis surat persuasif';

  @override
  String get preset49Subtitle => 'untuk menyampaikan pesan secara efektif';

  @override
  String get preset49Prompt =>
      'Bantu saya menulis surat kepada dewan setempat untuk mendukung perbaikan layanan transportasi publik di daerah saya.';

  @override
  String get preset50Title => 'Jelajahi mitos dan legenda';

  @override
  String get preset50Subtitle => 'dari seluruh dunia';

  @override
  String get preset50Prompt =>
      'Bagikan mitos atau legenda terkenal dari tradisi Jepang beserta makna budayanya.';

  @override
  String get preset51Title => 'Adakan pesta bertema';

  @override
  String get preset51Subtitle => 'dengan ide kreatif dan detail';

  @override
  String get preset51Prompt =>
      'Saya ingin menyusun pesta bertema tahun 1920. Bisa menyarankan dekorasi, kostum, dan kegiatan?';

  @override
  String get preset52Title => 'Tulis proposal bisnis';

  @override
  String get preset52Subtitle => 'untuk menarik investor';

  @override
  String get preset52Prompt =>
      'Buat proposal untuk aplikasi baru yang membantu orang melacak dan mengurangi jejak karbonnya.';

  @override
  String get preset53Title => 'Rencanakan acara amal';

  @override
  String get preset53Subtitle => 'untuk mengumpulkan dana bagi suatu tujuan';

  @override
  String get preset53Prompt =>
      'Saya ingin menyelenggarakan fun run lokal untuk menggalang dana bagi rumah sakit hewan. Bisa menyediakan rencana yang rinci?';

  @override
  String get preset54Title => 'Ajarkan keterampilan hidup';

  @override
  String get preset54Subtitle => 'dengan cara yang mudah diikuti';

  @override
  String get preset54Prompt =>
      'Jelaskan cara mengikat dasi langkah demi langkah, seolah-olah mengajar seorang pemula.';

  @override
  String get preset55Title => 'Buat cerita pengantar tidur';

  @override
  String get preset55Subtitle => 'untuk menghibur dan menenangkan anak-anak';

  @override
  String get preset55Prompt =>
      'Tulis cerita pengantar tidur singkat tentang pohon ajaib yang memenuhi keinginan hewan di hutan.';

  @override
  String get preset56Title => 'Rencanakan kencan kejutan';

  @override
  String get preset56Subtitle => 'dengan ide romantis';

  @override
  String get preset56Prompt =>
      'Saran ide kencan yang kreatif dan terjangkau untuk pasangan saya akhir pekan ini.';

  @override
  String get chatThinkingIndicator => 'Berpikir';

  @override
  String get chatTitleGenerating => 'Sedang membuat judul...';

  @override
  String get errorChatNotFound => 'Percakapan tidak ditemukan.';
}

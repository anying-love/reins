// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appSettings => 'Ayarlar';

  @override
  String get appOk => 'Tamam';

  @override
  String get appCancel => 'İptal';

  @override
  String get appSave => 'Kaydet';

  @override
  String get appDelete => 'Sil';

  @override
  String get appClose => 'Kapat';

  @override
  String get appRetry => 'Yeniden dene';

  @override
  String get appSelect => 'Seç';

  @override
  String get drawerChats => 'Sohbetler';

  @override
  String get chatPromptLabel => 'İstem';

  @override
  String get chatCopy => 'Kopyala';

  @override
  String get chatCopied => 'Panoya kopyalandı';

  @override
  String get codeWrapLines => 'Satırları kır';

  @override
  String get codeScrollLines => 'Yatay kaydır';

  @override
  String get chatSelectText => 'Metni seç';

  @override
  String get chatRegenerate => 'Yeniden üret';

  @override
  String get chatEdit => 'Düzenle';

  @override
  String get chatEditMessage => 'Mesajı düzenle';

  @override
  String get chatDeleteMessageTitle => 'Mesaj silinsin mi?';

  @override
  String get chatActionUndoable => 'Bu işlem geri alınamaz.';

  @override
  String get chatThought => 'Düşünme';

  @override
  String get chatPhotoPermissionTitle => 'Fotoğraf izni reddedildi';

  @override
  String get chatPhotoPermissionBody =>
      'Lütfen sistem ayarlarından fotoğraflara erişime izin verin.';

  @override
  String get modelSelectTitle => 'Bir model seçin';

  @override
  String get modelChangeTitle => 'Modeli değiştir';

  @override
  String get modelNoneFound => 'Model bulunamadı.';

  @override
  String get modelFetchError =>
      'Modeller alınırken bir hata oluştu.\nAPI adresinizi kontrol edip yeniden deneyin.';

  @override
  String get modelSearchHint => 'Modellerde ara';

  @override
  String get modelRefresh => 'Modelleri yenile';

  @override
  String get modelAddManually => 'Elle ekle';

  @override
  String get modelDiscoveryUnsupported =>
      'Bu API otomatik model keşfini desteklemiyor. Lütfen model adını elle girin.';

  @override
  String get apiTitle => 'API';

  @override
  String get apiAddressLabel => 'API Adresi';

  @override
  String get apiAddressHint => 'https://api.example.com/v1';

  @override
  String get apiKeyLabel => 'API Anahtarı';

  @override
  String get apiKeyHint =>
      'Bearer belirteci olarak gönderilir. Uç nokta kimlik doğrulama gerektirmiyorsa boş bırakın.';

  @override
  String get apiKeyShow => 'Anahtarı göster';

  @override
  String get apiKeyHide => 'Anahtarı gizle';

  @override
  String get apiKeyClear => 'Anahtarı temizle';

  @override
  String get apiAddressRequired => 'Lütfen bir API adresi girin.';

  @override
  String get apiAddressInvalid =>
      'Geçersiz API adresi. Biçim: https://<host>[/v1]';

  @override
  String get apiAddressHttpsRequired =>
      'API adresi HTTPS kullanmalıdır. Düz metin http:// kullanımına izin verilmez.';

  @override
  String get apiTestConnection => 'Bağlantıyı Test Et';

  @override
  String get apiTestSuccess => 'Bağlantı başarılı.';

  @override
  String get apiModelManualEntry => 'Model adını elle girin';

  @override
  String get apiModelManualHint => 'örn. gpt-4o-mini';

  @override
  String get themesTitle => 'Temalar';

  @override
  String get themesCurrent => 'Mevcut temanız';

  @override
  String get themeRed => 'Kırmızı';

  @override
  String get themeBlue => 'Mavi';

  @override
  String get themePurple => 'Mor';

  @override
  String get themeOrange => 'Turuncu';

  @override
  String get themeGreen => 'Yeşil';

  @override
  String get themeGrey => 'Gri';

  @override
  String get themeCustom => 'Özel';

  @override
  String get languageTitle => 'Dil';

  @override
  String get languageSystemDefault => 'Sistem varsayılanı';

  @override
  String get languageEnglish => 'İngilizce';

  @override
  String get languageChinese => 'Basitleştirilmiş Çince';

  @override
  String get languageFrench => 'Fransızca';

  @override
  String get languagePortuguese => 'Portekizce';

  @override
  String get languageIndonesian => 'Endonezce';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get errorNetworkLost =>
      'Ağ bağlantısı koptu. API adresinizi veya internet bağlantınızı kontrol edin.';

  @override
  String get errorTimeout =>
      'İstek zaman aşımına uğradı. API adresini kontrol edin veya yeniden deneyin.';

  @override
  String get errorNetworkUnreachable =>
      'API\'ye ulaşılamadı. Adresi ve internet bağlantınızı kontrol edin.';

  @override
  String get errorTls =>
      'TLS el sıkışması başarısız oldu. API adresini ve sertifikasını kontrol edin.';

  @override
  String get errorInvalidResponse => 'API ayrıştırılamayan bir yanıt döndürdü.';

  @override
  String get errorGeneric => 'Bir şeyler ters gitti.';

  @override
  String get httpError400 =>
      'Geçersiz istek. API adresini ve istek parametrelerini kontrol edin.';

  @override
  String get httpError401 => 'Yetkisiz. Lütfen API anahtarınızı kontrol edin.';

  @override
  String get httpError403 =>
      'Erişim reddedildi. API anahtarının bu istek için izni yok.';

  @override
  String get httpError404 =>
      'Bulunamadı. API adresini ve uç noktayı kontrol edin.';

  @override
  String get httpError408 =>
      'İstek zaman aşımına uğradı. Lütfen tekrar deneyin.';

  @override
  String get httpError429 => 'Çok fazla istek. Lütfen bekleyip tekrar deneyin.';

  @override
  String get httpError500 => 'Sunucu iç hatası. API bir sorunla karşılaştı.';

  @override
  String get httpError502 =>
      'Bad gateway. API veya vekil sunucu ile ilgili bir sorun olabilir.';

  @override
  String get httpError503 =>
      'Servis kullanılamıyor. API geçici olarak devre dışı.';

  @override
  String get httpError504 =>
      'Gateway zaman aşımı. API yanıt vermek için çok uzun sürdü.';

  @override
  String get httpErrorOther => 'API bir hata döndürdü.';

  @override
  String get preset01Title => 'Fikir üret';

  @override
  String get preset01Subtitle =>
      'yaratıcılığı canlandırmak ve zorlukları çözmek için';

  @override
  String get preset01Prompt =>
      'Yenilenebilir enerji ve teknoloji odaklı bir girişim için 10 yenilikçi fikir üretmeme yardımcı olur musun?';

  @override
  String get preset02Title => 'Seyahat planla';

  @override
  String get preset02Subtitle => 'ayrıntılı bir program ve önerilerle';

  @override
  String get preset02Prompt =>
      'Fransa, Paris\'te 5 günlük bir seyahat planlamak istiyorum; mutlaka görülecek yerler, restoranlar ve ulaşım önerileri dahil.';

  @override
  String get preset03Title => 'Yeni bir beceri öğren';

  @override
  String get preset03Subtitle => 'yapılandırılmış, adım adım bir planla';

  @override
  String get preset03Prompt =>
      'Başlangıç olarak dijital resim yapmayı öğrenmek için 3 aylık bir öğrenme planı hazırlamamda yardımcı olur musun?';

  @override
  String get preset04Title => 'Bir hikaye yaz';

  @override
  String get preset04Subtitle =>
      'okuru canlı detaylarla büyüleyen bir anlatımla';

  @override
  String get preset04Prompt =>
      'Günlük hayatın her alanını yapay zeka tarafından yönetilen bir dünya hakkında kısa bir bilim kurgu hikayesi yaz.';

  @override
  String get preset05Title => 'Antrenman programı tasarla';

  @override
  String get preset05Subtitle =>
      'fitness hedeflerine etkili biçimde ulaşmak için';

  @override
  String get preset05Prompt =>
      'Kas yapımı ve dayanıklılığı artırmak için 4 haftalık bir antrenman programı istiyorum; hareketler, tekrarlar ve dinlenme günleriyle birlikte.';

  @override
  String get preset06Title => 'Özel bir yemek pişir';

  @override
  String get preset06Subtitle => 'basit bir tarif ve net adımlarla';

  @override
  String get preset06Prompt =>
      'Ev yapımı lasanya için tüm malzemeleri ve pişirme talimatlarıyla birlikte ayrıntılı bir tarif ver.';

  @override
  String get preset07Title => 'Bir kavramı açıkla';

  @override
  String get preset07Subtitle => 'herkesin anlayabileceği bir şekilde';

  @override
  String get preset07Prompt =>
      'Blokzincir teknolojisinin kavramını, 10 yaşındaki bir çocuğa anlatır gibi açıkla.';

  @override
  String get preset08Title => 'Bir sorunu çöz';

  @override
  String get preset08Subtitle => 'uygulanabilir ve pratik tavsiyelerle';

  @override
  String get preset08Prompt =>
      'Erteleme sorunu yaşıyorum. Bunu aşmak ve verimliliğimi artırmak için stratejiler önerebilir misin?';

  @override
  String get preset09Title => 'Bir görüşmeye hazırlan';

  @override
  String get preset09Subtitle => 'yaygın sorular ve ipuçlarıyla';

  @override
  String get preset09Prompt =>
      'Yazılım mühendisliği görüşmesine hazırlanmamda yardımcı olur musun? Kodlama soruları ve davranışsal sorular dahil.';

  @override
  String get preset10Title => 'Yazımını geliştir';

  @override
  String get preset10Subtitle => 'metni iyileştirecek önerilerle';

  @override
  String get preset10Prompt =>
      'Hocama yazdığım bir e-posta taslağım var. Tonunu ve anlaşılırlığını iyileştirmeme yardımcı olur musun?';

  @override
  String get preset11Title => 'Bir konuyu öğren';

  @override
  String get preset11Subtitle => 'anlaşılır ve öz bilgilerle';

  @override
  String get preset11Prompt =>
      'Yapay zekanın temellerini ve günlük hayattaki uygulamalarını bana öğret.';

  @override
  String get preset12Title => 'Bir tablo oluştur';

  @override
  String get preset12Subtitle => 'bilgileri düzenli biçimde toplamak için';

  @override
  String get preset12Prompt =>
      'Üç akıllı telefon için karşılaştırma tablosu oluştur: iPhone 15, Samsung Galaxy S23 ve Google Pixel 8. Özellik, fiyat ve pil ömrü sütunlarını dahil et.';

  @override
  String get preset13Title => 'Bir yemek planı hazırla';

  @override
  String get preset13Subtitle => 'belirli beslenme ihtiyaçlarına uygun';

  @override
  String get preset13Prompt =>
      'Kahvaltı, öğle ve akşam yemeklerini içeren 5 günlük bir vegan yemek planına ihtiyacım var. Lütfen besleyici ve kolay hazırlanabilir olsun.';

  @override
  String get preset14Title => 'İlham bul';

  @override
  String get preset14Subtitle => 'yaratıcı tıkanıklığı aşmak için';

  @override
  String get preset14Prompt =>
      'Sürdürülebilir yaşam ve çevre dostu alışkanlıklar hakkında bir blog yazısı için 5 özgün fikir ver.';

  @override
  String get preset15Title => 'Veriyi analiz et';

  @override
  String get preset15Subtitle => 'içgörü ve eğilimleri çıkarmak için';

  @override
  String get preset15Prompt =>
      'Aşağıdaki aylık satış verilerine bakarak eğilimleri belirlememe ve iyileştirme önerileri sunmana yardımcı olur musun?';

  @override
  String get preset16Title => 'Bir şiir yaz';

  @override
  String get preset16Subtitle => 'duyguyu ve derinliği yansıtan bir anlatımla';

  @override
  String get preset16Prompt =>
      'Beklenmedik bir yerde aşk bulmak üzerine romantik bir şiir yaz.';

  @override
  String get preset17Title => 'Bir liste oluştur';

  @override
  String get preset17Subtitle => 'bir konuyla ilgili öğelerden';

  @override
  String get preset17Prompt =>
      'Konuşma becerilerini geliştirmek için okunacak 10 kitap öner.';

  @override
  String get preset18Title => 'Bir konuşma hazırla';

  @override
  String get preset18Subtitle => 'özel bir vesile için';

  @override
  String get preset18Prompt =>
      'En yakın arkadaşımın düğünü için duygu dolu bir konuşma yazmamda yardımcı olur musun? Anıları ve iyi dilekleri de ekle.';

  @override
  String get preset19Title => 'Bütçe hazırla';

  @override
  String get preset19Subtitle => 'harcamaları etkili biçimde yönetmek için';

  @override
  String get preset19Prompt =>
      'Ayda 3.000 dolar kazanıyorum. Birikim, kira, market ve eğlence için aylık bir bütçe hazırlamamda yardımcı olur musun?';

  @override
  String get preset20Title => 'Bir dil öğren';

  @override
  String get preset20Subtitle => 'temel ifadeler ve ipuçlarıyla';

  @override
  String get preset20Prompt =>
      'İspanya seyahati için bana 10 temel İspanyolca ifade öğret.';

  @override
  String get preset21Title => 'Bir etkinlik planla';

  @override
  String get preset21Subtitle => 'gereken tüm ayrıntılarla';

  @override
  String get preset21Prompt =>
      'Sevgilim için sürpriz bir doğum günü partisi düzenlemek istiyorum. Tema, mekan ve etkinlikleri içeren bir plan için yardımcı olur musun?';

  @override
  String get preset22Title => 'Bir ön yazı yaz';

  @override
  String get preset22Subtitle => 'güçlü yanlarınızı ortaya koyan bir anlatımla';

  @override
  String get preset22Prompt =>
      'Bir yazılım mühendisliği iş başvurusu için ön yazı yazmamda yardımcı olur musun? Kodlama becerilerimi ve proje deneyimimi vurgula.';

  @override
  String get preset23Title => 'Bir etkinlik listesi oluştur';

  @override
  String get preset23Subtitle => 'denenecek eğlenceli etkinliklerden';

  @override
  String get preset23Prompt =>
      'Şehirde bir arkadaş grubu için 10 eğlenceli hafta sonu etkinliği öner.';

  @override
  String get preset24Title => 'Bir kitabı özetle';

  @override
  String get preset24Subtitle => 'temel noktalara ve çıkarımlara dönüştürerek';

  @override
  String get preset24Prompt =>
      'James Clear\'ın \'Atomic Habits\' kitabını özetle ve temel ilkelerine odaklan.';

  @override
  String get preset25Title => 'Bir bahçe planla';

  @override
  String get preset25Subtitle => 'yerleşim ve bitki önerileriyle';

  @override
  String get preset25Prompt =>
      'Küçük bir arka bahçem var. Yeni başlayanlara uygun bitkilerle bir bahçe yerleşimi önerebilir misin?';

  @override
  String get preset26Title => 'Bir değerlendirme yaz';

  @override
  String get preset26Subtitle => 'açık ve dürüst geri bildirim sunmak için';

  @override
  String get preset26Prompt =>
      'En son Marvel filminin değerlendirmesini yazmamda yardımcı olur musun? Güçlü yönleri ve geliştirilebilecek noktaları da ekle.';

  @override
  String get preset27Title => 'Bir bulmaca çöz';

  @override
  String get preset27Subtitle => 'problem çözme becerini test etmek için';

  @override
  String get preset27Prompt =>
      'Bu sudoku bulmacasını çözmeme yardımcı olur musun? İşte mevcut tablo: [tabloyu ver].';

  @override
  String get preset28Title => 'Seyahat ipuçları al';

  @override
  String get preset28Subtitle => 'belirli bir destek için';

  @override
  String get preset28Prompt =>
      'Gelecek ay İtalya, Roma\'yı ziyaret edeceğim. Yerel gelenekler ve ulaşım dahil seyahat önerileri verebilir misin?';

  @override
  String get preset29Title => 'Gizli cevherleri keşfet';

  @override
  String get preset29Subtitle => 'benzersiz destekleri keşfetmek için';

  @override
  String get preset29Prompt =>
      'Turistlerin genellikle kaçırdığı Tokyo\'daki 5 gizli ve neden ziyaret edilmeye değer oldukları açıklamalı yerler öner.';

  @override
  String get preset30Title => 'Bir ders programı hazırla';

  @override
  String get preset30Subtitle => 'sınavlara etkili hazırlanmak için';

  @override
  String get preset30Prompt =>
      'Yaklaşan biyoloji sınavım için 2 haftalık bir ders planı hazırlamamda yardımcı olur musun? Ana konuları kapsasın ve molalar da olsun.';

  @override
  String get preset31Title => 'Bir süreci anla';

  @override
  String get preset31Subtitle => 'adım adım rehberlikle';

  @override
  String get preset31Prompt =>
      'Bitkilerde fotosentez sürecini basit ve öz bir şekilde, adım adım açıkla.';

  @override
  String get preset32Title => 'Verimliliğini artır';

  @override
  String get preset32Subtitle => 'uygulanabilir stratejilerle';

  @override
  String get preset32Prompt =>
      'İş, çalışma ve kişisel hayatı dengelemek için etkili zaman yönetimi teknikleri nelerdir?';

  @override
  String get preset33Title => 'İlişki tavsiyesi al';

  @override
  String get preset33Subtitle => 'zorlukları etkili biçimde aşmak için';

  @override
  String get preset33Prompt =>
      'Bir arkadaşımla aramızda bir anlaşmazlık oldu. Sorunu çözmek ve güveni yeniden kurmak için nasıl yaklaşmalıyım?';

  @override
  String get preset34Title => 'Kariyer seçeneklerini keşfet';

  @override
  String get preset34Subtitle =>
      'becerilerin ve ilgi alanlarınla uyumlu olanlar';

  @override
  String get preset34Prompt =>
      'Grafik tasarımda yetenekliyim ve hikaye anlatmayı seviyorum. Hangi kariyer yolları bana uygun olur?';

  @override
  String get preset35Title => 'Bir paketleme listesi oluştur';

  @override
  String get preset35Subtitle => 'seyahat destekene uygun';

  @override
  String get preset35Prompt =>
      'Kışın 10 günlük bir İzlanda seyahatine gidiyorum. Rahat ve hazırlıklı olmak için neler götürmeliyim?';

  @override
  String get preset36Title => 'Hediye fikirleri al';

  @override
  String get preset36Subtitle => 'her vesile için';

  @override
  String get preset36Prompt =>
      'Bilimi ve bulmacaları seven 10 yaşındaki yeğenim için doğum günü hediyesi arıyorum. Bana birkaç fikir verebilir misin?';

  @override
  String get preset37Title => 'Bir meditasyon rehberi oluştur';

  @override
  String get preset37Subtitle => 'gevşeme ve farkındalık için';

  @override
  String get preset37Prompt =>
      'Stresi azaltmaya ve konsantrasyonu artırmaya yardımcı olacak 10 dakikalık bir rehberli meditasyon metni hazırla.';

  @override
  String get preset38Title => 'Eğlenceli bir bilgi öğren';

  @override
  String get preset38Subtitle => 'şaşırtmak ve ilgi çekmek için';

  @override
  String get preset38Prompt =>
      'Uzay keşfi hakkında eğlenceli ve şaşırtıcı bir bilgi anlat.';

  @override
  String get preset39Title => 'Bir bilgi yarışması gecesi düzenle';

  @override
  String get preset39Subtitle => 'ilgi çekici sorularla';

  @override
  String get preset39Prompt =>
      'Bir oyun gecesi için dünya tarihi hakkında 10 soruluk bir bilgi yarışması hazırla.';

  @override
  String get preset40Title => 'Bütçeye uygun bir seyahat planla';

  @override
  String get preset40Subtitle => 'deneyimden ödün vermeden';

  @override
  String get preset40Prompt =>
      '500 dolarlık bütçeyle New York\'a 3 günlük bir seyahat nasıl planlanır? Etkinlikler ve yeme-içme seçenekleriyle birlikte.';

  @override
  String get preset41Title => 'Bir teşekkür notu yaz';

  @override
  String get preset41Subtitle => 'içten bir minneti ifade etmek için';

  @override
  String get preset41Prompt =>
      'Stajım boyunca bana rehberlik eden mentoruma bir teşekkür e-postası taslağı hazırlamamda yardımcı olur musun?';

  @override
  String get preset42Title => 'Bir efsaneyi çürüt';

  @override
  String get preset42Subtitle => 'doğru bilgilerle';

  @override
  String get preset42Prompt =>
      'Parmakları kıtırdatmanın eklem iltihabına yol açtığı doğru mu? Kanıta dayalı bilgi ver.';

  @override
  String get preset43Title => 'Yaratıcı bir proje planla';

  @override
  String get preset43Subtitle => 'fikirden uygulamaya';

  @override
  String get preset43Prompt =>
      'Şehrimde günlük hayatı yakalayan bir fotoğraf serisi başlatmak istiyorum. Bu projeyi planlamamda yardımcı olur musun?';

  @override
  String get preset44Title => 'Ünlü yapıları öğren';

  @override
  String get preset44Subtitle => 'tarihî önemleriyle birlikte';

  @override
  String get preset44Prompt =>
      'Eiffel Kulesi\'nin inşasının arkasındaki hikâyeyi ve neden ikonik bir yapı olduğunu anlat.';

  @override
  String get preset45Title => 'Antrenman motivasyonu al';

  @override
  String get preset45Subtitle => 'fitness hedeflerine ulaşmak için';

  @override
  String get preset45Prompt =>
      'Antrenmanlarda tutarlılık konusunda zorlanıyorum. Motivasyon önerileri ve yeniden rayına oturmamı sağlayacak basit bir rutin verir misin?';

  @override
  String get preset46Title => 'Bir iş ilanı yaz';

  @override
  String get preset46Subtitle => 'ekibinizdeki yeni pozisyon için';

  @override
  String get preset46Prompt =>
      'Junior web geliştirici pozisyonu için bir iş ilanı taslağı hazırla; gereken becerilere ve iş sorumluluklarına odaklan.';

  @override
  String get preset47Title => 'Bir bucket list oluştur';

  @override
  String get preset47Subtitle => 'unutulmaz deneyimler için';

  @override
  String get preset47Prompt =>
      '40 yaşına gelmeden deneyeceğim 20 özgün etkinlikten oluşan bir bucket list oluşturmamda yardımcı olur musun?';

  @override
  String get preset48Title => 'Bir menü tasarla';

  @override
  String get preset48Subtitle => 'yaklaşan bir akşam yemeği için';

  @override
  String get preset48Prompt =>
      'Bir akşam yemeği için üç kürsülü bir menü önerebilir misin? Başlangıç, ana yemek ve tatlı dahil.';

  @override
  String get preset49Title => 'İkna edici bir mektup yaz';

  @override
  String get preset49Subtitle => 'mesajını etkili biçimde iletmek için';

  @override
  String get preset49Prompt =>
      'Bölgemizdeki toplu taşıma hizmetlerinin iyileştirilmesi için yerel meclise hitap eden bir mektup yazmamda yardımcı olur musun?';

  @override
  String get preset50Title => 'Mitoları ve efsaneleri keşfet';

  @override
  String get preset50Subtitle => 'dünya genelinden';

  @override
  String get preset50Prompt =>
      'Japon folklorundan ünlü bir mit ya da efsane ve kültürel anlamı hakkında bilgi paylaş.';

  @override
  String get preset51Title => 'Temalı bir parti düzenle';

  @override
  String get preset51Subtitle => 'yaratıcı fikirler ve detaylarla';

  @override
  String get preset51Prompt =>
      '1920\'lerin çılgınlığı temalı bir parti düzenlemek istiyorum. Dekorasyon, kostümler ve etkinlikler için öneriler verebilir misin?';

  @override
  String get preset52Title => 'Bir iş sunumu yaz';

  @override
  String get preset52Subtitle => 'yatırımcıları çekmek için';

  @override
  String get preset52Prompt =>
      'Karbon ayak izini takip etmeye ve azaltmaya yardımcı olan yeni bir uygulama için bir iş sunumu oluştur.';

  @override
  String get preset53Title => 'Hayır etkinliği planla';

  @override
  String get preset53Subtitle => 'bir amaca kaynak toplamak için';

  @override
  String get preset53Prompt =>
      'Hayvan barınakları için bağış toplamak amacıyla yerel bir yardım koşusu düzenlemek istiyorum. Ayrıntılı bir plan sunabilir misin?';

  @override
  String get preset54Title => 'Bir yaşam becerisi öğret';

  @override
  String get preset54Subtitle => 'kolay takip edilebilir bir şekilde';

  @override
  String get preset54Prompt =>
      'Kravatı nasıl bağlayacağını başlangıç yapan birine anlatır gibi, adım adım açıkla.';

  @override
  String get preset55Title => 'Bir yatmadan önce hikayesi yaz';

  @override
  String get preset55Subtitle => 'çocukları mutlu edip sakinleştirmek için';

  @override
  String get preset55Prompt =>
      'Ormanın hayvanlarının dileklerini gerçekleştiren büyülü bir ağaç hakkında kısa bir yatmadan önce hikayesi yaz.';

  @override
  String get preset56Title => 'Sürpriz bir buluşma planla';

  @override
  String get preset56Subtitle => 'romantik fikirlerle';

  @override
  String get preset56Prompt =>
      'Bu hafta sonu sevgilim için yaratıcı ve bütçeye uygun bir buluşma fikri öner.';

  @override
  String get chatThinkingIndicator => 'Düşünüyor';

  @override
  String get chatTitleGenerating => 'Başlık oluşturuluyor...';

  @override
  String get errorChatNotFound => 'Sohbet bulunamadı.';
}

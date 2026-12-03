import 'package:material_ui/material_ui.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('pt', 'PT'),
    Locale('pt', 'BR'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
    Locale('it'),
    Locale('ru'),
    Locale('zh'),
    Locale('ja'),
    Locale('ko'),
    Locale('ar'),
    Locale('hi'),
    Locale('tr'),
    Locale('vi'),
    Locale('id'),
    Locale('th'),
    Locale('pl'),
    Locale('nl'),
    Locale('el'),
    Locale('bn'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  String get _language => locale.languageCode == 'pt'
      ? (locale.countryCode == 'BR' ? 'pt-BR' : 'pt-PT')
      : locale.languageCode;

  String _value(Map<String, String> values) =>
      values[_language] ?? values['en']!;

  String get title => 'RoastNRizz';

  String get tagline => _value({
    'en': 'Make your mark.',
    'pt-PT': 'Deixa a tua marca.',
    'pt-BR': 'Deixe a sua marca.',
    'es': 'Deja tu marca.',
    'fr': 'Laisse ta marque.',
    'de': 'Setz dein Zeichen.',
    'it': 'Lascia il segno.',
    'ru': 'Оставь свой след.',
    'zh': '留下你的印记。',
    'ja': '爪痕を残せ。',
    'ko': '당신의 흔적을 남기세요.',
    'ar': 'اترك بصمتك.',
    'hi': 'अपनी छाप छोड़ें।',
    'tr': 'İzini bırak.',
    'vi': 'Tạo dấu ấn của bạn.',
    'id': 'Tunjukkan pesonamu.',
    'th': 'สร้างตัวตนของคุณ',
    'pl': 'Zostaw swój ślad.',
    'nl': 'Maak je kenbaar.',
    'el': 'Άφησε το στίγμα σου.',
    'bn': 'নিজের ছাপ রাখুন।',
  });

  String get subtitle => _value({
    'en': 'Never be at a loss for words.',
    'pt-PT': 'Nunca fiques sem saber o que dizer.',
    'pt-BR': 'Nunca fique sem saber o que dizer.',
    'es': 'Nunca te quedes sin palabras.',
    'fr': 'Ne sois jamais à court de mots.',
    'de': 'Niemals um Worte verlegen.',
    'it': 'Mai senza parole.',
    'ru': 'Всегда найдется, что сказать.',
    'zh': '永远不会词穷。',
    'ja': '言葉に詰まることはもうありません。',
    'ko': '더 이상 할 말을 잃지 마세요.',
    'ar': 'لن تعجز عن الكلام أبداً.',
    'hi': 'शब्दों की कमी कभी न होने दें।',
    'tr': 'Asla sözsüz kalma.',
    'vi': 'Không bao giờ cạn lời.',
    'id': 'Jangan pernah kehabisan kata-kata.',
    'th': 'ไม่เคยขาดคำพูด',
    'pl': 'Nigdy nie braknie Ci słów.',
    'nl': 'Nooit meer om woorden verlegen.',
    'el': 'Ποτέ ξανά χωρίς λόγια.',
    'bn': 'কথার অভাব হবে না আর কোনোদিন।',
  });

  String get persona => _value({
    'en': 'Celebrity',
    'pt-PT': 'Celebridade',
    'pt-BR': 'Celebridade',
    'es': 'Celebridad',
    'fr': 'Célébrité',
    'de': 'Promi',
    'it': 'Celebrità',
    'ru': 'Знаменитость',
    'zh': '名人',
    'ja': '有名人',
    'ko': '연예인',
    'ar': 'شخصية مشهورة',
    'hi': 'सेलिब्रिटी',
    'tr': 'Ünlü',
    'vi': 'Người nổi tiếng',
    'id': 'Selebriti',
    'th': 'คนดัง',
    'pl': 'Celebryta',
    'nl': 'Beroemdheid',
    'el': 'Διασημότητα',
    'bn': 'সেলিব্রিটি',
  });

  String get language => _value({
    'en': 'Celebrity Language',
    'pt-PT': 'Língua da celebridade',
    'pt-BR': 'Idioma da celebridade',
    'es': 'Idioma de la celebridad',
    'fr': 'Langue de la célébrité',
    'de': 'Sprache des Promis',
    'it': 'Lingua della celebrità',
    'ru': 'Язык знаменитости',
    'zh': '名人语言',
    'ja': '有名人の言語',
    'ko': '연예인 언어',
    'ar': 'لغة الشخصية',
    'hi': 'सेलिब्रिटी की भाषा',
    'tr': 'Ünlü Dili',
    'vi': 'Ngôn ngữ của người nổi tiếng',
    'id': 'Bahasa Selebriti',
    'th': 'ภาษาคนดัง',
    'pl': 'Język celebryty',
    'nl': 'Taal van beroemdheid',
    'el': 'Γλώσσα διασημότητας',
    'bn': 'সেলিব্রিটির ভাষা',
  });

  String get autoFromPersona => _value({
    'en': 'Auto (From Persona)',
    'pt-PT': 'Automático (pela persona)',
    'pt-BR': 'Automático (pela persona)',
    'es': 'Automático (según la persona)',
    'fr': 'Automatique (selon le personnage)',
    'de': 'Automatisch (nach Persona)',
    'it': 'Automatico (in base alla persona)',
    'ru': 'Авто (по персонажу)',
    'zh': '自动（根据角色）',
    'ja': '自動（ペルソナに合わせる）',
    'ko': '자동 (페르소나 기준)',
    'ar': 'تلقائي (حسب الشخصية)',
    'hi': 'ऑटो (पर्सोना के अनुसार)',
    'tr': 'Otomatik (kişiliğe göre)',
    'vi': 'Tự động (theo nhân vật)',
    'id': 'Otomatis (sesuai persona)',
    'th': 'อัตโนมัติ (ตามบุคลิก)',
    'pl': 'Automatycznie (według persony)',
    'nl': 'Automatisch (op basis van persona)',
    'el': 'Αυτόματα (με βάση την περσόνα)',
    'bn': 'স্বয়ংক্রিয় (পারসোনা অনুযায়ী)',
  });

  String get rizz => _value({
    'en': 'Rizz',
    'pt-PT': 'Charme',
    'pt-BR': 'Charme',
    'es': 'Encanto',
    'fr': 'Charme',
    'de': 'Rizz',
    'it': 'Fascino',
    'ru': 'Харизма',
    'zh': '魅力',
    'ja': 'リズ',
    'ko': '플러팅',
    'ar': 'جاذبية',
    'hi': 'रिज़',
    'tr': 'Karizma',
    'vi': 'Sức hút',
    'id': 'Rizz',
    'th': 'ริซซ์',
    'pl': 'Urok',
    'nl': 'Charme',
    'el': 'Γοητεία',
    'bn': 'রিজ',
  });

  String get roast => _value({
    'en': 'Roast',
    'pt-PT': 'Roast',
    'pt-BR': 'Roast',
    'es': 'Roast',
    'fr': 'Roast',
    'de': 'Roast',
    'it': 'Roast',
    'ru': 'Прожарка',
    'zh': '吐槽',
    'ja': 'ロースト',
    'ko': '디스',
    'ar': 'قصف جبهة',
    'hi': 'रोस्ट',
    'tr': 'Laf sokma',
    'vi': 'Cà khịa',
    'id': 'Roast',
    'th': 'โรสต์',
    'pl': 'Pocisk',
    'nl': 'Roast',
    'el': 'Κράξιμο',
    'bn': 'রোস্ট',
  });

  String get english => 'English';
  String get portuguesePortugal => 'Português (Portugal)';
  String get portugueseBrazil => 'Português (Brasil)';
  String get spanish => 'Español';
  String get french => 'Français';
  String get german => 'Deutsch';
  String get italian => 'Italiano';
  String get russian => 'Русский';
  String get chinese => '中文';
  String get japanese => '日本語';
  String get korean => '한국어';
  String get arabic => 'العربية';
  String get hindi => 'हिन्दी';
  String get turkish => 'Türkçe';
  String get vietnamese => 'Tiếng Việt';
  String get indonesian => 'Bahasa Indonesia';
  String get thai => 'ไทย';
  String get polish => 'Polski';
  String get dutch => 'Nederlands';
  String get greek => 'Ελληνικά';
  String get bengali => 'বাংলা';

  String get watchAdToUnlock => _value({
    'en': 'Watch an ad to unlock',
    'pt-PT': 'Ver anúncio para desbloquear',
    'pt-BR': 'Assistir a um anúncio para desbloquear',
    'es': 'Ver un anuncio para desbloquear',
    'fr': 'Regarder une annonce pour débloquer',
    'de': 'Werbung ansehen zum Freischalten',
    'it': 'Guarda un annuncio per sbloccare',
    'ru': 'Посмотрите рекламу для разблокировки',
    'zh': '观看广告解锁',
    'ja': '動画を見てアンロック',
    'ko': '광고 보고 잠금 해제',
    'ar': 'شاهد إعلاناً لفتح القفل',
    'hi': 'अनलॉक करने के लिए विज्ञापन देखें',
    'tr': 'Kilidi açmak için reklam izle',
    'vi': 'Xem quảng cáo để mở khóa',
    'id': 'Tonton iklan untuk membuka',
    'th': 'ดูโฆษณาเพื่อปลดล็อก',
    'pl': 'Obejrzyj reklamę, aby odblokować',
    'nl': 'Bekijk een advertentie om te ontgrendelen',
    'el': 'Δες μια διαφήμιση για ξεκλείδωμα',
    'bn': 'আনলক করতে একটি বিজ্ঞাপন দেখুন',
  });

  String get adUnavailable => _value({
    'en': 'The rewarded ad is not available. Please try again.',
    'pt-PT': 'O anúncio com recompensa não está disponível. Tente novamente.',
    'pt-BR': 'O anúncio com recompensa não está disponível. Tente novamente.',
    'es': 'El anuncio con recompensa no está disponible. Inténtalo de nuevo.',
    'fr': 'La publicité avec récompense est indisponible. Réessayez.',
    'de':
        'Die Belohnungswerbung ist nicht verfügbar. Bitte versuchen Sie es erneut.',
    'it': 'L\'annuncio premiato non è disponibile. Riprova.',
    'ru': 'Реклама с вознаграждением недоступна. Попробуйте снова.',
    'zh': '奖励广告不可用。请重试。',
    'ja': '動画広告が利用できません。もう一度お試しください。',
    'ko': '보상형 광고를 사용할 수 없습니다. 다시 시도해 주세요.',
    'ar': 'الإعلان المكافئ غير متوفر. يرجى المحاولة مرة أخرى.',
    'hi': 'पुरस्कृत विज्ञापन उपलब्ध नहीं है। कृपया पुन: प्रयास करें।',
    'tr': 'Ödüllü reklam mevcut değil. Lütfen tekrar deneyin.',
    'vi': 'Quảng cáo phần thưởng không khả dụng. Vui lòng thử lại.',
    'id': 'Iklan tidak tersedia. Silakan coba lagi.',
    'th': 'โฆษณาไม่พร้อมใช้งาน โปรดลองอีกครั้ง',
    'pl': 'Reklama z nagrodą jest niedostępna. Spróbuj ponownie.',
    'nl': 'De advertentie is niet beschikbaar. Probeer het opnieuw.',
    'el': 'Η διαφήμιση δεν είναι διαθέσιμη. Δοκιμάστε ξανά.',
    'bn': 'পুরস্কৃত বিজ্ঞাপনটি উপলব্ধ নেই। আবার চেষ্টা করুন।',
  });

  String get rewardNotEarned => _value({
    'en': 'Watch the complete ad to unlock more roasts and rizz.',
    'pt-PT': 'Veja o anúncio completo para desbloquear mais roasts e rizz.',
    'pt-BR': 'Assista ao anúncio completo para desbloquear mais roasts e rizz.',
    'es': 'Mira el anuncio completo para desbloquear más roasts y rizz.',
    'fr':
        'Regardez toute la publicité pour débloquer plus de roasts et de rizz.',
    'de': 'Schau die ganze Werbung an, um mehr Roasts und Rizz freizuschalten.',
    'it': 'Guarda l\'annuncio completo per sbloccare altri roast e rizz.',
    'ru': 'Посмотрите рекламу до конца для получения наград.',
    'zh': '观看完整广告以解锁更多吐槽和魅力。',
    'ja': '動画を最後まで見て、ローストとリズを増やしましょう。',
    'ko': '광고를 끝까지 시청하고 더 많은 디스와 플러팅을 받으세요.',
    'ar': 'شاهد الإعلان بالكامل للحصول على المزيد.',
    'hi': 'अधिक रोस्ट और रिज़ के लिए पूरा विज्ञापन देखें।',
    'tr': 'Daha fazla içerik için reklamı sonuna kadar izle.',
    'vi': 'Xem hết quảng cáo để mở khóa thêm cà khịa và sức hút.',
    'id': 'Tonton iklan sampai habis untuk membuka lebih banyak.',
    'th': 'ดูโฆษณาให้จบเพื่อปลดล็อกเพิ่มเติม',
    'pl': 'Obejrzyj całą reklamę, aby odblokować więcej treści.',
    'nl': 'Bekijk de volledige advertentie om meer vrij te spelen.',
    'el': 'Δες ολόκληρη τη διαφήμιση για περισσότερα.',
    'bn': 'আরও রোস্ট এবং রিজ আনলক করতে সম্পূর্ণ বিজ্ঞাপনটি দেখুন।',
  });

  String get creditsLoading => _value({
    'en': 'Preparing your daily credits. Please try again.',
    'pt-PT': 'A preparar os seus créditos diários. Tente novamente.',
    'pt-BR': 'Preparando seus créditos diários. Tente novamente.',
    'es': 'Preparando tus créditos diarios. Inténtalo de nuevo.',
    'fr': 'Préparation de vos crédits quotidiens. Réessayez.',
    'de': 'Bereite tägliche Credits vor. Bitte erneut versuchen.',
    'it': 'Preparazione dei crediti giornalieri. Riprova.',
    'ru': 'Подготовка ежедневных кредитов. Попробуйте снова.',
    'zh': '正在准备您的每日额度。请重试。',
    'ja': 'デイリークレジットを準備中です。もう一度お試しください。',
    'ko': '일일 크레딧을 준비 중입니다. 다시 시도해 주세요.',
    'ar': 'جاري تحضير رصيدك اليومي. حاول مرة أخرى.',
    'hi': 'आपके दैनिक क्रेडिट तैयार किए जा रहे हैं। कृपया पुन: प्रयास करें।',
    'tr': 'Günlük kredilerin hazırlanıyor. Lütfen tekrar dene.',
    'vi': 'Đang chuẩn bị tín dụng hàng ngày. Vui lòng thử lại.',
    'id': 'Menyiapkan kredit harian Anda. Silakan coba lagi.',
    'th': 'กำลังเตรียมเครดิตรายวันของคุณ โปรดลองอีกครั้ง',
    'pl': 'Przygotowywanie dziennych kredytów. Spróbuj ponownie.',
    'nl': 'Je dagelijkse credits worden voorbereid. Probeer het opnieuw.',
    'el': 'Προετοιμασία των ημερήσιων πόντων. Δοκιμάστε ξανά.',
    'bn': 'আপনার দৈনিক ক্রেডিট প্রস্তুত করা হচ্ছে। আবার চেষ্টা করুন।',
  });

  String get insufficientCredits => _value({
    'en': 'Watch the rewarded ad to continue.',
    'pt-PT': 'Veja o anúncio com recompensa para continuar.',
    'pt-BR': 'Assista ao anúncio com recompensa para continuar.',
    'es': 'Mira el anuncio con recompensa para continuar.',
    'fr': 'Regardez la publicité avec récompense pour continuer.',
    'de': 'Schau die Belohnungswerbung an, um fortzufahren.',
    'it': 'Guarda l\'annuncio con premio per continuare.',
    'ru': 'Посмотрите рекламу, чтобы продолжить.',
    'zh': '观看奖励广告以继续。',
    'ja': '動画を見て続きを楽しみましょう。',
    'ko': '계속하려면 광고를 시청하세요.',
    'ar': 'شاهد إعلاناً للمتابعة.',
    'hi': 'जारी रखने के लिए पुरस्कृत विज्ञापन देखें।',
    'tr': 'Devam etmek için ödüllü reklamı izle.',
    'vi': 'Xem quảng cáo phần thưởng để tiếp tục.',
    'id': 'Tonton iklan untuk melanjutkan.',
    'th': 'ดูโฆษณาเพื่อดำเนินการต่อ',
    'pl': 'Obejrzyj reklamę z nagrodą, aby kontynuować.',
    'nl': 'Bekijk de advertentie om verder te gaan.',
    'el': 'Δες τη διαφήμιση για να συνεχίσεις.',
    'bn': 'চালিয়ে যেতে পুরস্কৃত বিজ্ঞাপনটি দেখুন।',
  });

  String get choosePhoto => _value({
    'en': 'Choose a photo',
    'pt-PT': 'Escolher uma fotografia',
    'pt-BR': 'Escolher uma foto',
    'es': 'Elegir una foto',
    'fr': 'Choisir une photo',
    'de': 'Foto auswählen',
    'it': 'Scegli una foto',
    'ru': 'Выбрать фото',
    'zh': '选择照片',
    'ja': '写真を選択',
    'ko': '사진 선택',
    'ar': 'اختر صورة',
    'hi': 'एक फोटो चुनें',
    'tr': 'Bir fotoğraf seç',
    'vi': 'Chọn một bức ảnh',
    'id': 'Pilih foto',
    'th': 'เลือกรูปภาพ',
    'pl': 'Wybierz zdjęcie',
    'nl': 'Kies een foto',
    'el': 'Επίλεξε φωτογραφία',
    'bn': 'একটি ছবি চয়ন করুন',
  });

  String get changePhoto => _value({
    'en': 'Change photo',
    'pt-PT': 'Alterar fotografia',
    'pt-BR': 'Trocar foto',
    'es': 'Cambiar foto',
    'fr': 'Changer la photo',
    'de': 'Foto ändern',
    'it': 'Cambia foto',
    'ru': 'Изменить фото',
    'zh': '更改照片',
    'ja': '写真を変更',
    'ko': '사진 변경',
    'ar': 'تغيير الصورة',
    'hi': 'फोटो बदलें',
    'tr': 'Fotoğrafı değiştir',
    'vi': 'Thay đổi ảnh',
    'id': 'Ganti foto',
    'th': 'เปลี่ยนรูปภาพ',
    'pl': 'Zmień zdjęcie',
    'nl': 'Wijzig foto',
    'el': 'Αλλαγή φωτογραφίας',
    'bn': 'ছবি পরিবর্তন করুন',
  });

  String get rizzMeUp => _value({
    'en': 'Rizz me up',
    'pt-PT': 'Dê-me charme',
    'pt-BR': 'Manda o charme',
    'es': 'Échame el rizz',
    'fr': 'Séduisez-moi',
    'de': 'Gib mir Rizz',
    'it': 'Fammi il fascino',
    'ru': 'Добавь харизмы',
    'zh': '给我魅力',
    'ja': 'リズをちょうだい',
    'ko': '플러팅해줘',
    'ar': 'أبهرني',
    'hi': 'मेरा रिज़ बढ़ाएँ',
    'tr': 'Karizmamı konuştur',
    'vi': 'Tăng sức hút cho tôi',
    'id': 'Beri aku rizz',
    'th': 'ริซซ์ฉันหน่อย',
    'pl': 'Oczaruj mnie',
    'nl': 'Geef me rizz',
    'el': 'Δώσε μου γοητεία',
    'bn': 'আমার রিজ বাড়িয়ে দিন',
  });

  String get roastMeDown => _value({
    'en': 'Roast me down',
    'pt-PT': 'Arrase comigo',
    'pt-BR': 'Manda o roast',
    'es': 'Hazme un roast',
    'fr': 'Roastez-moi',
    'de': 'Roast mich',
    'it': 'Fai un roast',
    'ru': 'Прожарь меня',
    'zh': '吐槽我',
    'ja': 'ローストして',
    'ko': '나를 디스해줘',
    'ar': 'اقصف جبهتي',
    'hi': 'मुझे रोस्ट करें',
    'tr': 'Beni yerin dibine sok',
    'vi': 'Cà khịa tôi đi',
    'id': 'Roast aku',
    'th': 'โรสต์ฉันหน่อย',
    'pl': 'Dojedź mnie',
    'nl': 'Roast me',
    'el': 'Κράξε με',
    'bn': 'আমাকে রোস্ট করুন',
  });

  String get photoRequired => _value({
    'en': 'Please select a photo first.',
    'pt-PT': 'Selecione primeiro uma fotografia.',
    'pt-BR': 'Selecione uma foto primeiro.',
    'es': 'Selecciona una foto primero.',
    'fr': 'Sélectionnez d’abord une photo.',
    'de': 'Bitte zuerst ein Foto auswählen.',
    'it': 'Per favore seleziona prima una foto.',
    'ru': 'Сначала выберите фото.',
    'zh': '请先选择照片。',
    'ja': 'まず写真を選んでください。',
    'ko': '먼저 사진을 선택해 주세요.',
    'ar': 'يرجى اختيار صورة أولاً.',
    'hi': 'कृपया पहले एक फोटो चुनें।',
    'tr': 'Lütfen önce bir fotoğraf seç.',
    'vi': 'Vui lòng chọn ảnh trước.',
    'id': 'Silakan pilih foto terlebih dahulu.',
    'th': 'โปรดเลือกรูปภาพก่อน',
    'pl': 'Najpierw wybierz zdjęcie.',
    'nl': 'Selecteer eerst een foto.',
    'el': 'Παρακαλώ επίλεξε πρώτα μια φωτογραφία.',
    'bn': 'অনুগ্রহ করে প্রথমে একটি ছবি নির্বাচন করুন।',
  });

  String get apiUnavailable => _value({
    'en': 'The AI service is unavailable. Showing a local result.',
    'pt-PT': 'O serviço de IA está indisponível. A mostrar um resultado local.',
    'pt-BR': 'O serviço de IA está indisponível. Exibindo um resultado local.',
    'es': 'El servicio de IA no está disponible. Mostrando un resultado local.',
    'fr': 'Le service IA est indisponible. Affichage d’un résultat local.',
    'de': 'KI-Dienst nicht verfügbar. Zeige lokales Ergebnis.',
    'it': 'Servizio IA non disponibile. Mostro un risultato locale.',
    'ru': 'Сервис ИИ недоступен. Показываем локальный результат.',
    'zh': 'AI服务不可用。显示本地结果。',
    'ja': 'AIサービスが利用できません。ローカルの結果を表示します。',
    'ko': 'AI 서비스를 사용할 수 없습니다. 로컬 결과를 표시합니다.',
    'ar': 'خدمة الذكاء الاصطناعي غير متوفرة. عرض نتيجة محلية.',
    'hi': 'एआई सेवा अनुपलब्ध है। स्थानीय परिणाम दिखा रहा है।',
    'tr': 'AI hizmeti kullanılamıyor. Yerel bir sonuç gösteriliyor.',
    'vi': 'Dịch vụ AI không khả dụng. Đang hiển thị kết quả cục bộ.',
    'id': 'Layanan AI tidak tersedia. Menampilkan hasil lokal.',
    'th': 'บริการ AI ไม่พร้อมใช้งาน แสดงผลลัพธ์ในเครื่อง',
    'pl': 'Usługa AI niedostępna. Pokazywanie wyniku lokalnego.',
    'nl': 'De AI-service is niet beschikbaar. Lokaal resultaat wordt getoond.',
    'el': 'Η υπηρεσία AI δεν είναι διαθέσιμη. Εμφάνιση τοπικού αποτελέσματος.',
    'bn': 'AI পরিষেবাটি উপলব্ধ নেই। একটি স্থানীয় ফলাফল দেখানো হচ্ছে।',
  });

  String get imageLoadError => _value({
    'en': 'Unable to load that image. Please try another photo.',
    'pt-PT': 'Não foi possível carregar a fotografia. Tente outra.',
    'pt-BR': 'Não foi possível carregar a foto. Tente outra.',
    'es': 'No se pudo cargar la imagen. Prueba otra.',
    'fr': 'Impossible de charger cette image. Essayez-en une autre.',
    'de': 'Bild konnte nicht geladen werden. Bitte anderes Foto versuchen.',
    'it': 'Impossibile caricare l\'immagine. Prova con un\'altra foto.',
    'ru': 'Не удалось загрузить изображение. Попробуйте другое фото.',
    'zh': '无法加载该图像。请尝试其他照片。',
    'ja': '画像を読み込めません。別の写真をお試しください。',
    'ko': '이미지를 불러올 수 없습니다. 다른 사진을 시청하세요.',
    'ar': 'تعذر تحميل الصورة. يرجى تجربة صورة أخرى.',
    'hi': 'छवि लोड करने में असमर्थ। कृपया दूसरी फोटो आजमाएं।',
    'tr': 'Görüntü yüklenemedi. Lütfen başka bir fotoğraf dene.',
    'vi': 'Không thể tải hình ảnh đó. Vui lòng thử ảnh khác.',
    'id': 'Gagal memuat gambar. Silakan coba foto lain.',
    'th': 'ไม่สามารถโหลดรูปภาพนั้นได้ โปรดลองรูปภาพอื่น',
    'pl': 'Nie można załadować obrazu. Spróbuj innego zdjęcia.',
    'nl': 'Afbeelding kan niet worden geladen. Probeer een andere foto.',
    'el': 'Αδυναμία φόρτωσης εικόνας. Δοκίμασε άλλη.',
    'bn': 'ছবিটি লোড করতে পারছি না। অন্য একটি ছবি চেষ্টা করুন।',
  });

  String get imageRecoverError => _value({
    'en': 'Unable to recover the selected image.',
    'pt-PT': 'Não foi possível recuperar a fotografia selecionada.',
    'pt-BR': 'Não foi possível recuperar a foto selecionada.',
    'es': 'No se pudo recuperar la imagen seleccionada.',
    'fr': 'Impossible de récupérer l’image sélectionnée.',
    'de': 'Ausgewähltes Bild konnte nicht wiederhergestellt werden.',
    'it': 'Impossibile recuperare l\'immagine selezionata.',
    'ru': 'Не удалось восстановить выбранное изображение.',
    'zh': '无法恢复所选图像。',
    'ja': '選択した写真を復元できません。',
    'ko': '선택한 이미지를 복구할 수 없습니다.',
    'ar': 'تعذر استعادة الصورة المختارة.',
    'hi': 'चयनित छवि को पुनः प्राप्त करने में असमर्थ।',
    'tr': 'Seçilen görüntü kurtarılamadı.',
    'vi': 'Không thể khôi phục ảnh đã chọn.',
    'id': 'Gagal memulihkan gambar yang dipilih.',
    'th': 'ไม่สามารถกู้คืนรูปภาพที่เลือกได้',
    'pl': 'Nie można odzyskać wybranego obrazu.',
    'nl': 'Geselecteerde afbeelding kan niet worden hersteld.',
    'el': 'Αδυναμία ανάκτησης της επιλεγμένης εικόνας.',
    'bn': 'নির্বাচিত ছবি পুনরুদ্ধার করতে পারছি না।',
  });

  String imageTooLarge(int megabytes) => _value({
    'en': 'Please choose an image smaller than $megabytes MB.',
    'pt-PT': 'Escolha uma imagem com menos de $megabytes MB.',
    'pt-BR': 'Escolha uma imagem menor que $megabytes MB.',
    'es': 'Elige una imagen de menos de $megabytes MB.',
    'fr': 'Choisissez une image de moins de $megabytes Mo.',
    'de': 'Bitte Bild kleiner als $megabytes MB wählen.',
    'it': 'Scegli un\'immagine più piccola di $megabytes MB.',
    'ru': 'Выберите фото меньше $megabytes МБ.',
    'zh': '请选择小于 $megabytes MB 的图片。',
    'ja': '$megabytes MB 未満の画像を選んでください。',
    'ko': '$megabytes MB보다 작은 이미지를 선택해 주세요.',
    'ar': 'يرجى اختيار صورة أصغر من $megabytes ميجابايت.',
    'hi': 'कृपया $megabytes एमबी से छोटी छवि चुनें।',
    'tr': 'Lütfen $megabytes MB\'den küçük bir resim seç.',
    'vi': 'Vui lòng chọn ảnh nhỏ hơn $megabytes MB.',
    'id': 'Pilih gambar yang lebih kecil dari $megabytes MB.',
    'th': 'โปรดเลือกรูปภาพที่มีขนาดเล็กกว่า $megabytes MB',
    'pl': 'Wybierz obraz mniejszy niż $megabytes MB.',
    'nl': 'Kies een afbeelding kleiner dan $megabytes MB.',
    'el': 'Επίλεξε εικόνα μικρότερη από $megabytes MB.',
    'bn': 'অনুগ্রহ করে $megabytes MB-এর চেয়ে ছোট একটি ছবি চয়ন করুন।',
  });

  String personaTooLong(int length) => _value({
    'en': 'Celebrity name must be $length characters or fewer.',
    'pt-PT': 'A celebridade deve ter no máximo $length caracteres.',
    'pt-BR': 'A celebridade deve ter no máximo $length caracteres.',
    'es': 'La celebridad debe tener $length caracteres o menos.',
    'fr': 'La célébrité doit comporter $length caractères ou moins.',
    'de': 'Prominame darf maximal $length Zeichen haben.',
    'it': 'Il nome deve essere di $length caratteri o meno.',
    'ru': 'Имя знаменитости должно быть не более $length символов.',
    'zh': '名人姓名不得超过 $length 个字符。',
    'ja': '名前は $length 文字以内で入力してください。',
    'ko': '이름은 $length자 이하여야 합니다.',
    'ar': 'يجب أن يكون الاسم $length حرفاً أو أقل.',
    'hi': 'नाम $length वर्ण या उससे कम होना चाहिए।',
    'tr': 'Ünlü adı $length karakterden az olmalıdır.',
    'vi': 'Tên phải có từ $length ký tự trở xuống.',
    'id': 'Nama selebriti maksimal $length karakter.',
    'th': 'ชื่อต้องมีไม่เกิน $length ตัวอักษร',
    'pl': 'Nazwa musi mieć maksymalnie $length znaków.',
    'nl': 'Naam mag maximaal $length tekens zijn.',
    'el': 'Το όνομα πρέπει να είναι $length χαρακτήρες ή λιγότερο.',
    'bn': 'নামটি অবশ্যই $length অক্ষরের বা তার কম হতে হবে।',
  });

  // --- Mock Rewarded Ad ---
  String get mockAdTitle => _value({
    'en': 'Test Ad',
    'pt-PT': 'Anúncio de teste',
    'pt-BR': 'Anúncio de teste',
    'es': 'Anuncio de prueba',
    'fr': 'Publicité test',
    'de': 'Test-Werbung',
    'it': 'Annuncio di prova',
    'ru': 'Тестовая реклама',
    'zh': '测试广告',
    'ja': 'テスト広告',
    'ko': '테스트 광고',
    'ar': 'إعلان تجريبي',
    'hi': 'परीक्षण विज्ञापन',
    'tr': 'Test Reklamı',
    'vi': 'Quảng cáo thử nghiệm',
    'id': 'Iklan Uji Coba',
    'th': 'โฆษณาทดสอบ',
    'pl': 'Reklama testowa',
    'nl': 'Test advertentie',
    'el': 'Δοκιμαστική διαφήμιση',
    'bn': 'পরীক্ষামূলক বিজ্ঞাপন',
  });

  String get mockAdBody => _value({
    'en': 'This screen simulates a rewarded video ad.',
    'pt-PT': 'Este ecrã simula um vídeo recompensado.',
    'pt-BR': 'Esta tela simula um vídeo recompensado.',
    'es': 'Esta pantalla simula un anuncio de vídeo recompensado.',
    'fr': 'Cet écran simule une publicité vidéo récompensée.',
    'de': 'Dies simuliert eine Belohnungswerbung.',
    'it': 'Questa schermata simula un annuncio video.',
    'ru': 'Экран симулирует видеорекламу с наградой.',
    'zh': '此屏幕模拟奖励视频广告。',
    'ja': 'この画面は動画広告のシミュレーションです。',
    'ko': '이 화면은 보상형 광고 시뮬레이션입니다.',
    'ar': 'هذه الشاشة تحاكي إعلاناً مكافئاً.',
    'hi': 'यह स्क्रीन एक पुरस्कृत विज्ञापन का अनुकरण करती है।',
    'tr': 'Bu ekran bir ödüllü video reklamını simüle eder.',
    'vi': 'Màn hình này mô phỏng quảng cáo video phần thưởng.',
    'id': 'Layar ini mensimulasikan iklan video.',
    'th': 'หน้าจอนี้จำลองโฆษณาวิดีโอที่ได้รับรางวัล',
    'pl': 'Ten ekran symuluje reklamę wideo.',
    'nl': 'Dit scherm simuleert een advertentie.',
    'el': 'Αυτή η οθόνη προσομοιώνει μια διαφήμιση βίντεο.',
    'bn': 'এই স্ক্রিনটি একটি পুরস্কৃত ভিডিও বিজ্ঞাপনের অনুকরণ করে।',
  });

  String mockAdWaiting(int seconds) => _value({
    'en': 'Please wait $seconds second${seconds == 1 ? '' : 's'}...',
    'pt-PT': 'Por favor aguarde $seconds segundo${seconds == 1 ? '' : 's'}...',
    'pt-BR': 'Por favor aguarde $seconds segundo${seconds == 1 ? '' : 's'}...',
    'es': 'Por favor espera $seconds segundo${seconds == 1 ? '' : 's'}...',
    'fr': 'Veuillez patienter $seconds seconde${seconds == 1 ? '' : 's'}...',
    'de': 'Bitte $seconds Sekunde${seconds == 1 ? '' : 'n'} warten...',
    'it': 'Attendi $seconds second${seconds == 1 ? 'o' : 'i'}...',
    'ru': 'Подождите $seconds сек...',
    'zh': '请等待 $seconds 秒...',
    'ja': 'あと $seconds 秒お待ちください...',
    'ko': '$seconds초간 기다려 주세요...',
    'ar': 'يرجى الانتظار $seconds ثانية...',
    'hi': 'कृपया $seconds सेकंड प्रतीक्षा करें...',
    'tr': 'Lütfen $seconds saniye bekle...',
    'vi': 'Vui lòng chờ $seconds giây...',
    'id': 'Tunggu $seconds detik...',
    'th': 'โปรดรอ $seconds วินาที...',
    'pl': 'Czekaj $seconds sekund...',
    'nl': 'Wacht $seconds seconden...',
    'el': 'Περίμενε $seconds δευτερόλεπτ${seconds == 1 ? 'ο' : 'α'}...',
    'bn': 'অনুগ্রহ করে $seconds সেকেন্ড অপেক্ষা করুন...',
  });

  String get mockAdReady => _value({
    'en': 'Ad complete — ready to collect! (0s)',
    'pt-PT': 'Anúncio concluído — pode receber! (0s)',
    'pt-BR': 'Anúncio concluído — pode receber! (0s)',
    'es': 'Anuncio completado — ¡listo para cobrar! (0s)',
    'fr': 'Publicité terminée — prêt à recevoir ! (0s)',
    'de': 'Werbung fertig — bereit zum Abholen! (0s)',
    'it': 'Annuncio completato! (0s)',
    'ru': 'Реклама завершена — можно забирать! (0s)',
    'zh': '广告完成 — 准备领取！(0s)',
    'ja': '再生完了 — クレジットを獲得！(0s)',
    'ko': '시청 완료 — 보상을 받으세요! (0s)',
    'ar': 'اكتمل الإعلان — جاهز للاستلام! (0s)',
    'hi': 'विज्ञापन पूर्ण — प्राप्त करने के लिए तैयार! (0s)',
    'tr': 'Reklam tamamlandı — almaya hazır! (0s)',
    'vi': 'Quảng cáo hoàn tất — sẵn sàng nhận thưởng! (0s)',
    'id': 'Iklan selesai — siap diambil! (0s)',
    'th': 'โฆษณาเสร็จสิ้น — พร้อมรับรางวัล! (0s)',
    'pl': 'Reklama zakończona — gotowa do odebrania! (0s)',
    'nl': 'Klaar om te innen! (0s)',
    'el': 'Η διαφήμιση ολοκληρώθηκε! (0s)',
    'bn': 'বিজ্ঞাপন সম্পূর্ণ — সংগ্রহের জন্য প্রস্তুত! (0s)',
  });

  String get mockAdButton => _value({
    'en': 'Collect credits',
    'pt-PT': 'Receber créditos',
    'pt-BR': 'Receber créditos',
    'es': 'Recibir créditos',
    'fr': 'Recevoir les crédits',
    'de': 'Credits abholen',
    'it': 'Riscorda i crediti',
    'ru': 'Забрать кредиты',
    'zh': '领取额度',
    'ja': 'クレジットを獲得',
    'ko': '크레딧 받기',
    'ar': 'استلام الرصيد',
    'hi': 'क्रेडिट प्राप्त करें',
    'tr': 'Kredileri topla',
    'vi': 'Nhận tín dụng',
    'id': 'Ambil kredit',
    'th': 'รับเครดิต',
    'pl': 'Odbierz kredyty',
    'nl': 'Credits innen',
    'el': 'Λήψη πόντων',
    'bn': 'ক্রেডিট সংগ্রহ করুন',
  });

  String get shareUnableToShare => _value({
    'en': 'Unable to prepare the image for sharing.',
    'pt-PT': 'Não foi possível preparar a imagem para partilhar.',
    'pt-BR': 'Não foi possível preparar a imagem para compartilhar.',
    'es': 'No se pudo preparar la imagen para compartir.',
    'fr': 'Impossible de préparer l\'image pour le partage.',
    'de': 'Bild konnte nicht zum Teilen vorbereitet werden.',
    'it': 'Impossibile preparare l\'immagine per la condivisione.',
    'ru': 'Не удалось подготовить изображение для отправки.',
    'zh': '无法准备用于分享的图像。',
    'ja': 'シェアする画像の準備ができません。',
    'ko': '공유할 이미지를 준비할 수 없습니다.',
    'ar': 'تعذر تحضير الصورة للمشاركة.',
    'hi': 'साझा करने के लिए छवि तैयार करने में असमर्थ।',
    'tr': 'Görüntü paylaşım için hazırlanamadı.',
    'vi': 'Không thể chuẩn bị hình ảnh để chia sẻ.',
    'id': 'Gagal menyiapkan gambar untuk dibagikan.',
    'th': 'ไม่สามารถเตรียมรูปภาพสำหรับการแชร์ได้',
    'pl': 'Nie można przygotować obrazu do udostępnienia.',
    'nl': 'Afbeelding kan niet worden gedeeld.',
    'el': 'Αδυναμία προετοιμασίας εικόνας για κοινοποίηση.',
    'bn': 'শেয়ার করার জন্য ছবিটি প্রস্তুত করতে পারছি না।',
  });

  String get privacyPolicy => _value({
    'en': 'Privacy Policy',
    'pt-PT': 'Política de Privacidade',
    'pt-BR': 'Política de Privacidade',
    'es': 'Política de Privacidad',
    'fr': 'Politique de Confidentialité',
    'de': 'Datenschutzrichtlinie',
    'it': 'Informativa sulla Privacy',
    'ru': 'Политика конфиденциальности',
    'zh': '隐私政策',
    'ja': 'プライバシーポリシー',
    'ko': '개인정보 처리방침',
    'ar': 'سياسة الخصوصية',
    'hi': 'गोपनीयता नीति',
    'tr': 'Gizlilik Politikası',
    'vi': 'Chính sách Bảo mật',
    'id': 'Kebijakan Privasi',
    'th': 'นโยบายความเป็นส่วนตัว',
    'pl': 'Polityka prywatności',
    'nl': 'Privacybeleid',
    'el': 'Πολιτική Απορρήτου',
    'bn': 'গোপনীয়তা নীতি',
  });

  String get privacyPolicyBody => _value({
    'en':
        'RoastNRizz processes your photo only to create a temporary roast or rizz. Photos are sent to our API and are not stored permanently.',
    'pt-PT':
        'A RoastNRizz processa a sua fotografia apenas para criar um roast ou rizz temporário. As fotografias são enviadas para a nossa API e não são guardadas permanentemente.',
    'pt-BR':
        'A RoastNRizz processa sua foto apenas para criar um roast ou rizz temporário. As fotos são enviadas à nossa API e não são armazenadas permanentemente.',
    'es':
        'RoastNRizz procesa tu foto solo para crear un roast o rizz temporal. Las fotos se envían a nuestra API y no se almacenan permanentemente.',
    'fr':
        'RoastNRizz traite votre photo uniquement pour créer un roast ou un rizz temporaire. Les photos sont envoyées à notre API et ne sont pas conservées de façon permanente.',
    'de':
        'RoastNRizz verarbeitet dein Foto nur, um einen vorübergehenden Roast oder Rizz zu erstellen. Fotos werden an unsere API gesendet und nicht dauerhaft gespeichert.',
    'it':
        'RoastNRizz elabora la tua foto solo per creare un roast o rizz temporaneo. Le foto vengono inviate alla nostra API e non vengono conservate in modo permanente.',
    'ru':
        'RoastNRizz обрабатывает ваше фото только для создания временного roast или rizz. Фото отправляются в наш API и не хранятся постоянно.',
    'zh': 'RoastNRizz 仅处理您的照片以生成临时吐槽或魅力文案。照片会发送到我们的 API，不会永久保存。',
    'ja':
        'RoastNRizz は、一時的なローストやリズを作成する目的でのみ写真を処理します。写真は API に送信され、永続的には保存されません。',
    'ko':
        'RoastNRizz는 일회성 로스트나 매력 문구를 만들기 위해서만 사진을 처리합니다. 사진은 API로 전송되며 영구 저장되지 않습니다.',
    'ar':
        'يعالج RoastNRizz صورتك فقط لإنشاء roast أو rizz مؤقت. تُرسل الصور إلى واجهة API الخاصة بنا ولا تُخزَّن بشكل دائم.',
    'hi':
        'RoastNRizz आपकी फ़ोटो को केवल अस्थायी रोस्ट या रिज़ बनाने के लिए संसाधित करता है। फ़ोटो हमारे API पर भेजी जाती हैं और स्थायी रूप से संग्रहीत नहीं होतीं।',
    'tr':
        'RoastNRizz fotoğrafınızı yalnızca geçici bir roast veya rizz oluşturmak için işler. Fotoğraflar API\'mize gönderilir ve kalıcı olarak saklanmaz.',
    'vi':
        'RoastNRizz chỉ xử lý ảnh của bạn để tạo roast hoặc rizz tạm thời. Ảnh được gửi đến API và không được lưu trữ lâu dài.',
    'id':
        'RoastNRizz memproses foto Anda hanya untuk membuat roast atau rizz sementara. Foto dikirim ke API kami dan tidak disimpan secara permanen.',
    'th':
        'RoastNRizz ประมวลผลรูปภาพของคุณเพื่อสร้าง roast หรือ rizz ชั่วคราวเท่านั้น รูปภาพจะถูกส่งไปยัง API และไม่จัดเก็บไว้อย่างถาวร',
    'pl':
        'RoastNRizz przetwarza zdjęcie wyłącznie w celu utworzenia tymczasowego roastu lub rizz. Zdjęcia są wysyłane do naszego API i nie są przechowywane na stałe.',
    'nl':
        'RoastNRizz verwerkt je foto alleen om een tijdelijke roast of rizz te maken. Foto\'s worden naar onze API verzonden en niet permanent opgeslagen.',
    'el':
        'Το RoastNRizz επεξεργάζεται τη φωτογραφία σας μόνο για να δημιουργήσει ένα προσωρινό roast ή rizz. Οι φωτογραφίες αποστέλλονται στο API μας και δεν αποθηκεύονται μόνιμα.',
    'bn':
        'RoastNRizz আপনার ছবিটি শুধু একটি অস্থায়ী রোস্ট বা রিজ তৈরি করতে প্রক্রিয়া করে। ছবিগুলো আমাদের API-তে পাঠানো হয় এবং স্থায়ীভাবে সংরক্ষণ করা হয় না।',
  });

  String get privacyPolicyLinkIntro => _value({
    'en': 'For the full policy, visit:',
    'pt-PT': 'Para consultar a política completa, visite:',
    'pt-BR': 'Para ver a política completa, acesse:',
    'es': 'Para consultar la política completa, visita:',
    'fr': 'Pour consulter la politique complète, visitez :',
    'de': 'Die vollständige Richtlinie findest du hier:',
    'it': 'Per consultare l’informativa completa, visita:',
    'ru': 'Полный текст политики доступен здесь:',
    'zh': '完整政策请访问：',
    'ja': 'プライバシーポリシー全文はこちら：',
    'ko': '전체 개인정보 처리방침:',
    'ar': 'للاطلاع على السياسة كاملة، تفضل بزيارة:',
    'hi': 'पूरी नीति के लिए यहाँ जाएँ:',
    'tr': 'Gizlilik politikasının tamamı için:',
    'vi': 'Xem toàn bộ chính sách tại:',
    'id': 'Untuk kebijakan lengkap, kunjungi:',
    'th': 'ดูนโยบายฉบับเต็มได้ที่:',
    'pl': 'Pełna treść polityki:',
    'nl': 'Bekijk het volledige beleid op:',
    'el': 'Για την πλήρη πολιτική, επισκεφθείτε:',
    'bn': 'সম্পূর্ণ নীতির জন্য এখানে যান:',
  });

  String get ok => _value({
    'en': 'OK',
    'pt-PT': 'OK',
    'pt-BR': 'OK',
    'es': 'Aceptar',
    'fr': 'OK',
    'de': 'OK',
    'it': 'OK',
    'ru': 'ОК',
    'zh': '确定',
    'ja': 'OK',
    'ko': '확인',
    'ar': 'حسنًا',
    'hi': 'ठीक है',
    'tr': 'Tamam',
    'vi': 'Đồng ý',
    'id': 'Oke',
    'th': 'ตกลง',
    'pl': 'OK',
    'nl': 'OK',
    'el': 'OK',
    'bn': 'ঠিক আছে',
  });

  String get closeResult => _value({
    'en': 'Close result',
    'pt-PT': 'Fechar resultado',
    'pt-BR': 'Fechar resultado',
    'es': 'Cerrar resultado',
    'fr': 'Fermer le résultat',
    'de': 'Ergebnis schließen',
    'it': 'Chiudi risultato',
    'ru': 'Закрыть результат',
    'zh': '关闭结果',
    'ja': '結果を閉じる',
    'ko': '결과 닫기',
    'ar': 'إغلاق النتيجة',
    'hi': 'नतीजा बंद करें',
    'tr': 'Sonucu kapat',
    'vi': 'Đóng kết quả',
    'id': 'Tutup hasil',
    'th': 'ปิดผลลัพธ์',
    'pl': 'Zamknij wynik',
    'nl': 'Resultaat sluiten',
    'el': 'Κλείσιμο αποτελέσματος',
    'bn': 'ফলাফল বন্ধ করুন',
  });

  String get shareResult => _value({
    'en': 'Share result',
    'pt-PT': 'Partilhar resultado',
    'pt-BR': 'Compartilhar resultado',
    'es': 'Compartir resultado',
    'fr': 'Partager le résultat',
    'de': 'Ergebnis teilen',
    'it': 'Condividi risultato',
    'ru': 'Поделиться результатом',
    'zh': '分享结果',
    'ja': '結果を共有',
    'ko': '결과 공유',
    'ar': 'مشاركة النتيجة',
    'hi': 'नतीजा साझा करें',
    'tr': 'Sonucu paylaş',
    'vi': 'Chia sẻ kết quả',
    'id': 'Bagikan hasil',
    'th': 'แชร์ผลลัพธ์',
    'pl': 'Udostępnij wynik',
    'nl': 'Resultaat delen',
    'el': 'Κοινοποίηση αποτελέσματος',
    'bn': 'ফলাফল শেয়ার করুন',
  });

  String get generatedResultImage => _value({
    'en': 'Generated result image',
    'pt-PT': 'Imagem do resultado gerado',
    'pt-BR': 'Imagem do resultado gerado',
    'es': 'Imagen del resultado generado',
    'fr': 'Image du résultat généré',
    'de': 'Bild des erstellten Ergebnisses',
    'it': 'Immagine del risultato generato',
    'ru': 'Изображение с результатом',
    'zh': '生成结果图片',
    'ja': '生成された結果画像',
    'ko': '생성된 결과 이미지',
    'ar': 'صورة النتيجة المُنشأة',
    'hi': 'जनरेट किए गए नतीजे की छवि',
    'tr': 'Oluşturulan sonuç görseli',
    'vi': 'Ảnh kết quả đã tạo',
    'id': 'Gambar hasil yang dibuat',
    'th': 'รูปภาพผลลัพธ์ที่สร้างขึ้น',
    'pl': 'Obraz wygenerowanego wyniku',
    'nl': 'Afbeelding van het gegenereerde resultaat',
    'el': 'Εικόνα του αποτελέσματος',
    'bn': 'তৈরি করা ফলাফলের ছবি',
  });

  String get offlineAviso => _value({
    'en': 'No internet connection. Please check your network.',
    'pt-PT': 'Sem ligação à internet. Por favor, verifique a sua rede.',
    'pt-BR': 'Sem conexão com a internet. Por favor, verifique sua rede.',
    'es': 'Sin conexión a internet. Por favor, compruebe su red.',
    'fr': 'Pas de connexion internet. Veuillez vérifier votre réseau.',
    'de': 'Keine Internetverbindung. Bitte Netzwerk prüfen.',
    'it': 'Nessuna connessione internet. Controlla la tua rete.',
    'ru': 'Нет подключения к интернету. Проверьте сеть.',
    'zh': '无网络连接。请检查您的网络。',
    'ja': 'インターネットに接続されていません。接続を確認してください。',
    'ko': '인터넷 연결이 없습니다. 네트워크를 확인해 주세요.',
    'ar': 'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة.',
    'hi': 'कोई इंटरनेट कनेक्शन नहीं। कृपया अपना नेटवर्क जांचें।',
    'tr': 'İnternet bağlantısı yok. Lütfen ağını kontrol et.',
    'vi': 'Không có kết nối internet. Vui lòng kiểm tra mạng.',
    'id': 'Tidak ada koneksi internet. Silakan periksa jaringan Anda.',
    'th': 'ไม่มีการเชื่อมต่ออินเทอร์เน็ต โปรดตรวจสอบเครือข่ายของคุณ',
    'pl': 'Brak połączenia z internetem. Sprawdź swoją sieć.',
    'nl': 'Geen internetverbinding. Controleer je netwerk.',
    'el': 'Δεν υπάρχει σύνδεση στο διαδίκτυο. Ελέγξτε το δίκτυό σας.',
    'bn': 'কোনো ইন্টারনেট সংযোগ নেই। আপনার নেটওয়ার্ক চেক করুন।',
  });
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async {
    // Return localized strings based on language and country code
    if (locale.languageCode == 'pt') {
      if (locale.countryCode == 'BR') {
        return const AppLocalizations(Locale('pt', 'BR'));
      }
      return const AppLocalizations(Locale('pt', 'PT'));
    }
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

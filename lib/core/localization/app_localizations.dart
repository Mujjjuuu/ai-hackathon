import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppLanguage { english, urdu, romanUrdu }

class AppLocalizations {
  final AppLanguage language;
  AppLocalizations(this.language);

  static final Map<AppLanguage, Map<String, String>> _localizedValues = {
    AppLanguage.english: {
      'choose_language': 'Choose Language',
      'choose_language_desc': 'Select your preferred language to continue with ServiceHub',
      'continue': 'Continue',
      'plumber': 'Plumber',
      'electrician': 'Electrician',
      'ac_repair': 'AC Repair',
      'mechanic': 'Mechanic',
      'cleaner': 'Cleaner',
      'carpenter': 'Carpenter',
      'describe_problem': 'Describe the Problem',
      'hold_to_record': 'HOLD TO RECORD',
      'voice_hint': 'Easier than typing. Explain the leak or noise you\'re hearing.',
      'photos': 'PHOTOS',
      'add_more': '+ ADD MORE',
      'how_fast': 'How fast?',
      'emergency': 'EMERGENCY',
      'scheduled': 'SCHEDULED',
      'your_budget': 'Your Budget',
      'low_budget': 'LOW',
      'high_quality': 'HIGH QUALITY',
      'find_workers': 'Find Nearby Workers',
      'finding_workers': 'Finding nearby workers...',
      'active_workers': 'professionals active in your area',
      'live_updates': 'Live Updates',
      'viewing': 'VIEWING',
      'boost_visibility': 'Boost Request Visibility',
      'nearby': 'Nearby',
      'offers': 'Offers',
      'accept': 'Accept',
      'negotiate': 'Negotiate',
      'best_value': 'BEST VALUE',
      'fastest': 'FASTEST',
      'verified': 'Verified',
      'expert': 'Expert',
      'service_completed': 'Service Completed',
      'total_amount': 'Total Amount Paid',
      'view_receipt': 'View Receipt',
      'rate_experience': 'Rate your experience',
      'add_comment': 'Add a comment (optional)...',
      'done': 'Done',
      'searching': 'Searching for nearby workers...',
      'worker_found': 'Worker Found & Assigned',
      'on_the_way': 'Worker is on the way',
      'working': 'Service is in progress',
      'completed': 'Service completed successfully',
      'help': 'Help',
      'voice_recorded': 'Voice Note Recorded',
      'tap_to_play': 'Tap to play recording',
      'active_requests': 'Active Requests',
      'suggested_for_you': 'Suggested for You',
    },
    AppLanguage.urdu: {
      'choose_language': 'زبان منتخب کریں',
      'choose_language_desc': 'سروس ہب کے ساتھ جاری رکھنے کے لیے اپنی پسندیدہ زبان منتخب کریں',
      'continue': 'آگے بڑھیں',
      'plumber': 'پلمبر',
      'electrician': 'الیکٹریشن',
      'ac_repair': 'اے سی ٹیکنیشن',
      'mechanic': 'مکینک',
      'cleaner': 'صفائی والا',
      'carpenter': 'بڑھئی (کارپینٹر)',
      'describe_problem': 'مسئلہ بیان کریں',
      'hold_to_record': 'ریکارڈ کرنے کے لیے دبائے رکھیں',
      'voice_hint': 'لکھنے سے زیادہ آسان۔ جو خرابی یا آواز آپ سن رہے ہیں اس کی وضاحت کریں۔',
      'photos': 'تصاویر',
      'add_more': '+ مزید شامل کریں',
      'how_fast': 'کتنی جلدی؟',
      'emergency': 'ہنگامی (فوری)',
      'scheduled': 'شیڈول کے مطابق',
      'your_budget': 'آپ کا بجٹ',
      'low_budget': 'کم قیمت',
      'high_quality': 'اعلی معیار',
      'find_workers': 'قریبی کاریگر تلاش کریں',
      'finding_workers': 'قریبی کاریگر تلاش کیے جا رہے ہیں...',
      'active_workers': 'آپ کے علاقے میں کاریگر فعال ہیں',
      'live_updates': 'لائیو اپ ڈیٹس',
      'viewing': 'دیکھ رہے ہیں',
      'boost_visibility': 'فوری ضرورت ظاہر کریں',
      'nearby': 'قریبی',
      'offers': 'آفرز / بولیاں',
      'accept': 'قبول کریں',
      'negotiate': 'بولی لگائیں',
      'best_value': 'بہترین ڈیل',
      'fastest': 'سب سے تیز',
      'verified': 'تصدیق شدہ',
      'expert': 'ماہر',
      'service_completed': 'سروس مکمل ہو گئی',
      'total_amount': 'کل ادا کی گئی رقم',
      'view_receipt': 'رسید دیکھیں',
      'rate_experience': 'اپنے تجربے کی درجہ بندی کریں',
      'add_comment': 'رائے دیں (اختیاری)...',
      'done': 'مکمل',
      'searching': 'قریبی کاریگروں کی تلاش جاری ہے...',
      'worker_found': 'کاریگر مل گیا اور تفویض کر دیا گیا',
      'on_the_way': 'کاریگر راستے میں ہے',
      'working': 'کام جاری ہے',
      'completed': 'سروس کامیابی سے مکمل ہو گئی',
      'help': 'مدد',
      'voice_recorded': 'آواز ریکارڈ ہو گئی',
      'tap_to_play': 'سننے کے لیے کلک کریں',
      'active_requests': 'فعال درخواستیں',
      'suggested_for_you': 'آپ کے لیے تجویز کردہ',
    },
    AppLanguage.romanUrdu: {
      'choose_language': 'Zubaan Chunein',
      'choose_language_desc': 'ServiceHub ko istemaal karne ke liye apni zubaan chunein',
      'continue': 'Aagay Barhein',
      'plumber': 'Plumber',
      'electrician': 'Electrician',
      'ac_repair': 'AC Technician',
      'mechanic': 'Mechanic',
      'cleaner': 'Cleaner',
      'carpenter': 'Carpenter',
      'describe_problem': 'Masla Bayan Karein',
      'hold_to_record': 'RECORD KARNE KE LIYE DABAYE RAKHEIN',
      'voice_hint': 'Likhne se zyada aasan hai. Jo masla ya aawaz aa rahi hai bayan karein.',
      'photos': 'PHOTOS',
      'add_more': '+ AUR ADD KAREIN',
      'how_fast': 'Kitni jaldi?',
      'emergency': 'EMERGENCY (Fauri)',
      'scheduled': 'SCHEDULED (Baad mein)',
      'your_budget': 'Aapka Budget',
      'low_budget': 'KAM BUGET',
      'high_quality': 'ACHA KAAM',
      'find_workers': 'Qareebi Karigar Dhundein',
      'finding_workers': 'Qareebi karigar dhund rahe hain...',
      'active_workers': 'karigar aapke ilaqay mein active hain',
      'live_updates': 'Live Updates',
      'viewing': 'DEKH RAHE HAIN',
      'boost_visibility': 'Jaldi Kaam Karwayen',
      'nearby': 'Qareeb',
      'offers': 'Offers / Bids',
      'accept': 'Qabool Karein',
      'negotiate': 'Boli Lagayein',
      'best_value': 'SABSE BEHTAR',
      'fastest': 'SABSE TEZ',
      'verified': 'Verified',
      'expert': 'Expert',
      'service_completed': 'Kaam Khatam Ho Gaya',
      'total_amount': 'Kul Ada Kiye Gaye Paise',
      'view_receipt': 'Receipt Dekhein',
      'rate_experience': 'Apna Tajurba Rate Karein',
      'add_comment': 'Raye likhein (optional)...',
      'done': 'Theek Hai',
      'searching': 'Qareebi karigaron ki talash...',
      'worker_found': 'Karigar mil gaya aur assign ho gaya',
      'on_the_way': 'Karigar raaste mein hai',
      'working': 'Kaam chal raha hai',
      'completed': 'Kaam mukammal ho gaya',
      'help': 'Madad',
      'voice_recorded': 'Aawaz Record Ho Gayi',
      'tap_to_play': 'Sunne ke liye click karein',
      'active_requests': 'Active Requests',
      'suggested_for_you': 'Aap ke liye tajveez',
    }
  };

  String translate(String key) {
    return _localizedValues[language]?[key] ?? key;
  }
}

// Riverpod provider to manage active language
class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.english);

  void setLanguage(AppLanguage lang) {
    state = lang;
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  return LanguageNotifier();
});

final localizationProvider = Provider<AppLocalizations>((ref) {
  final lang = ref.watch(languageProvider);
  return AppLocalizations(lang);
});

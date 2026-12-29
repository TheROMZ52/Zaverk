const Map<String, String> faToZv = {
  'سلام': 'Šævra', 'درود': 'Ðøren', 'خداحافظ': 'Krävul',
  'من': 'Në', 'تو': 'Vü', 'او': 'Ën', 'ما': 'Nëm', 'شما': 'Vën',
  'آنها': 'Ënra', 'آن‌ها': 'Ënra', 'دوست': 'Drøk', 'دوستان': 'Drøken',
  'خانه': 'Käv', 'شهر': 'Şevar', 'آب': 'Ulv', 'آتش': 'Røk',
  'زمین': 'Zæn', 'آسمان': 'Aşra', 'شب': 'Nøkt', 'روز': 'Ræva',
  'خوب': 'Mëla', 'بد': 'Durg', 'بزرگ': 'Grön', 'کوچک': 'Neli',
  'سریع': 'Sæva', 'کند': 'Toma', 'رفتن': 'Varn', 'رفتم': 'Varnë',
  'رفت': 'Varnø', 'رفتی': 'Varnï', 'رفتیم': 'Varnëm', 'رفتید': 'Varnët',
  'رفتند': 'Varnën', 'می‌روم': 'Varna', 'میروم': 'Varna', 'می‌روی': 'Varni',
  'میروی': 'Varni', 'می‌رود': 'Varnor', 'میرود': 'Varnor', 'می‌رویم': 'Varnem',
  'میرویم': 'Varnem', 'می‌روند': 'Varnen', 'میروند': 'Varnen',
  'خواهم رفت': 'Varnul', 'آمدن': 'Kelm', 'آمدم': 'Kelmë', 'آمد': 'Kelmø',
  'آمدی': 'Kelmi', 'می‌آیم': 'Kelmæ', 'میام': 'Kelmæ', 'دیدن': 'Dævr',
  'می‌بینم': 'Dævra', 'میبینم': 'Dævra', 'خوردن': 'Xøra', 'می‌خورم': 'Xøræ',
  'میخورم': 'Xøræ', 'نوشیدن': 'Nuvş', 'دوست داشتن': 'Drøklæv',
  'دوستت دارم': 'Në Vü Drøklæv', 'گفتن': 'Ƶær', 'هستم': 'Bë', 'هستی': 'Bë',
  'هست': 'Bë', 'بودن': 'Bë', 'هستیم': 'Bën', 'هستید': 'Bën', 'هستند': 'Bën',
  'نه': 'Næ', 'آره': 'Ära', 'بله': 'Bëla', 'بازی': 'VæƵ', 'بریم': 'Vrëm',
  'صبح بخیر': 'Ræva Mëla', 'شب بخیر': 'Nøkt Mëla', 'لطفا': 'Vëla',
  'لطفاً': 'Vëla', 'ممنون': 'Thëra', 'متشکرم': 'Thërava', 'ببخشید': 'Sërna',
  'دشمن': 'Varg', 'برادر': 'Brën', 'خواهر': 'Sëla', 'پدر': 'Fadar',
  'مادر': 'Madar', 'خانواده': 'Fämra', 'دنیا': 'Dæra', 'جهان': 'Dæran',
  'کشور': 'Kantar', 'روستا': 'Vila', 'مدرسه': 'Skola', 'اتاق': 'Ruma',
  'در': 'Dør', 'پنجره': 'Fenes', 'ماشین': 'Kar', 'غذا': 'Maraş',
  'نان': 'Brød', 'گوشت': 'Meza', 'ماهی': 'Fisk', 'میوه': 'Fräta',
  'سیب': 'Äpël', 'چای': 'Teva', 'قهوه': 'Kava', 'شیر': 'Mëlka',
  'امروز': 'Tæna', 'فردا': 'Tömra', 'دیروز': 'Yæra', 'الان': 'Nava',
  'اینجا': 'Hira', 'آنجا': 'Hëra', 'قرمز': 'Röda', 'آبی': 'Bläva',
  'سبز': 'Grëna', 'زرد': 'Gëla', 'سفید': 'Hvita', 'سیاه': 'Svarta',
};

const Map<String, String> enToZv = {
  'hello': 'Šævra', 'hi': 'Šævra', 'greetings': 'Ðøren', 'goodbye': 'Krävul',
  'bye': 'Krävul', 'please': 'Vëla', 'thanks': 'Thëra', 'thank you': 'Thërava',
  'sorry': 'Sërna', 'i': 'Në', 'me': 'Në', 'you': 'Vü', 'he': 'Ën', 'she': 'Ën',
  'they': 'Ënra', 'we': 'Nëm', 'friend': 'Drøk', 'friends': 'Drøken',
  'enemy': 'Varg', 'brother': 'Brën', 'sister': 'Sëla', 'father': 'Fadar',
  'mother': 'Madar', 'family': 'Fämra', 'home': 'Käv', 'house': 'Käv',
  'city': 'Şevar', 'village': 'Vila', 'country': 'Kantar', 'world': 'Dæra',
  'earth': 'Zæn', 'sky': 'Aşra', 'water': 'Ulv', 'fire': 'Røk', 'food': 'Maraş',
  'bread': 'Brød', 'meat': 'Meza', 'fish': 'Fisk', 'fruit': 'Fräta',
  'apple': 'Äpël', 'tea': 'Teva', 'coffee': 'Kava', 'milk': 'Mëlka',
  'good': 'Mëla', 'bad': 'Durg', 'big': 'Grön', 'small': 'Neli', 'fast': 'Sæva',
  'slow': 'Toma', 'today': 'Tæna', 'tomorrow': 'Tömra', 'yesterday': 'Yæra',
  'now': 'Nava', 'here': 'Hira', 'there': 'Hëra', 'go': 'Varn', 'come': 'Kelm',
  'see': 'Dævr', 'eat': 'Xøra', 'drink': 'Nuvş', 'love': 'Drøklæv', 'say': 'Ƶær',
  'be': 'Bë', 'game': 'VæƵ', 'red': 'Röda', 'blue': 'Bläva', 'green': 'Grëna',
  'yellow': 'Gëla', 'white': 'Hvita', 'black': 'Svarta', 'yes': 'Ära', 'no': 'Næ',
};

final Map<String, String> zvToFa = { for (final e in faToZv.entries) e.value: e.key };
final Map<String, String> zvToEn = { for (final e in enToZv.entries) e.value: e.key };

const List<String> specialChars = [
  'Æ', 'Ø', 'Ë', 'Ƶ', 'Š', 'Ž', 'Ð', 'æ', 'ø', 'ë', 'ä', 'ö', 'ü', 'ÿ'
];

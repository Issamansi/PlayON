part of '../main.dart';

typedef Data = Map<String, dynamic>;

abstract interface class Repository {
  Data read();
  Future<void> save(Data value);
}

class Local implements Repository {
  Local(this.prefs);
  final SharedPreferences prefs;
  @override
  Data read() => jsonDecode(prefs.getString('playon1') ?? '{}');
  @override
  Future<void> save(Data value) async {
    await prefs.setString('playon1', jsonEncode(value));
  }
}

late Repository repository;
final session = NotifierProvider<Session, Data>(Session.new);

class Session extends Notifier<Data> {
  @override
  Data build() => repository.read();
  void put(Data changes, [String? message, String route = 'home']) {
    final next = {...state, ...changes};
    if (message != null) {
      next['alerts'] = [
        {'text': message, 'route': route},
        ...?state['alerts'],
      ];
      next['read'] = false;
    }
    state = next;
    repository.save(next);
  }

  void reset() {
    state = {};
    repository.save(state);
  }
}

const roles = [
  'Athlete|رياضي',
  'Captain|قائد',
  'Coach|مدرب',
  'Referee|حكم',
  'Evaluator|مقيّم',
  'Scout|كشاف',
  'Club|نادٍ',
  'Academy|أكاديمية',
  'Venue owner|مالك منشأة',
  'Organizer|منظم',
  'Guardian|ولي الأمر',
  'Admin|الإدارة',
];
const towns = [
  'Amman|عمّان',
  'Irbid|إربد',
  'Zarqa|الزرقاء',
  'Aqaba|العقبة',
  'Salt|السلط',
  'Madaba|مادبا',
  'Jerash|جرش',
  'Karak|الكرك',
  'Ajloun|عجلون',
  'Mafraq|المفرق',
  'Tafilah|الطفيلة',
  'Ma’an|معان',
];
const sports = [
  'Football|كرة القدم',
  'Basketball|كرة السلة',
  'Volleyball|الكرة الطائرة',
  'Padel|بادل',
  'Tennis|تنس',
  'Table tennis|تنس الطاولة',
  'Swimming|سباحة',
  'Running|الجري',
  'Athletics|ألعاب القوى',
  'Boxing|ملاكمة',
  'Martial arts|فنون قتالية',
  'Handball|كرة اليد',
  'Badminton|ريشة طائرة',
  'Cycling|دراجات',
  'Fitness|لياقة',
  'Gymnastics|جمباز',
];
// disciplines, metrics, participants per side, format, equipment
const rules = [
  ('CAM GK LW CB ST RB LB', 'PAC SHO PAS DRI DEF PHY', 7, '7v7', 'Boots|حذاء'),
  ('PG SG SF PF C', '3PT AST REB STL BLK FT', 5, '5v5', 'Sneakers|حذاء رياضي'),
  ('SET LIB OH MB', 'SET DIG SRV BLK ATK REC', 6, '6v6', 'Pads|واقيات'),
  ('Left Right', 'LOB VOL SRV RET POS FIN', 2, '2v2', 'Racket|مضرب'),
  (
    'Singles Doubles',
    'ACE SRV FHD BHD NET RET',
    1,
    '3 sets|٣ مجموعات',
    'Racket|مضرب',
  ),
  (
    'Singles Doubles',
    'SPN SRV TOP BLK DRV ACC',
    1,
    '5 sets|٥ مجموعات',
    'Paddle|مضرب',
  ),
  ('Free Fly Back', 'DIV TRN STR END SPD BRH', 1, '100 m', 'Goggles|نظارات'),
  ('Sprint Road', 'ACC PAC END CAD STR FIN', 1, '5 km', 'Shoes|حذاء'),
  ('Jump Hurdles', 'SPD JMP PWR BAL TEC ACC', 1, '110 m', 'Spikes|حذاء مسامير'),
  (
    '60kg 75kg',
    'JAB DEF PWR SPD FTW END',
    1,
    '3 rounds|٣ جولات',
    'Gloves|قفازات',
  ),
  ('65kg 80kg', 'KCK TKN DEF GRP BAL TEC', 1, 'Bout|نزال', 'Guard|واقي'),
  ('GK LW RW CB', 'THR PAS JMP DEF SPD BLK', 7, '7v7', 'Ball|كرة'),
  (
    'Singles Doubles',
    'SMH CLR NET DRP SRV FTW',
    1,
    '3 sets|٣ مجموعات',
    'Racket|مضرب',
  ),
  ('Road Track', 'WAT CAD END CLB SPR COR', 1, '20 km', 'Helmet|خوذة'),
  ('Strength HIIT', 'PWR END MOB REP BAL STR', 1, 'AMRAP', 'Weights|أوزان'),
  ('Floor Rings', 'BAL FLEX EXE DIF PWR LAN', 1, 'Routine|عرض', 'Mat|حصيرة'),
];
String athlete(int i) => i == 0
    ? 'Issa Mansi|عيسى منسي'
    : i == 1
    ? 'Noor Raed|نور رائد'
    : i == 2
    ? 'Sami A.|سامي أ.'
    : '${['Omar', 'Yazan', 'Lina', 'Tariq', 'Zaid', 'Hala', 'Karam', 'Fadi', 'Leen', 'Jad'][i % 10]} ${['Hani', 'Nasser', 'Khalil', 'Salem', 'Amin', 'Sami'][i ~/ 10 % 6]}';
String team(int i) => [
  'Amman Falcons',
  'Khalda United',
  'Salt Lions',
  'Irbid Stars',
  'Aqaba Waves',
  'Jubeiha SC',
  'Capital XI',
  'Sweileh City',
  'Zarqa Foxes',
  'Jordan Peaks',
  'Madaba FC',
  'Karak Eagles',
  'Abdoun Athletic',
  'North Rovers',
  'Jerash Royals',
][i % 15];
String venue(int i) =>
    '${['Khalda', 'Al-Jubeiha', 'Sweileh', 'University Street', 'Tla’ Al-Ali', 'Abdoun', 'Ridge', 'Summit', 'Capital', 'Oasis'][i % 10]} ${i % 20 < 10 ? 'Arena' : 'Park'}';
String tier(int r) => switch (r) {
  >= 95 => 'Legend|أسطورة',
  >= 90 => 'Master|محترف',
  >= 80 => 'Elite|نخبة',
  >= 70 => 'Gold|ذهبي',
  >= 60 => 'Silver|فضي',
  >= 40 => 'Bronze|برونزي',
  _ => 'Unranked|غير مصنف',
};
int baseRating(int i, int sport) => i == 1 || i == 50
    ? 0
    : i == 0 && sport == 0
    ? 84
    : 44 + (i * 17 + sport * 11) % 52;
List<int> skills(int i, int sport) => i == 0 && sport == 0
    ? [87, 81, 90, 86, 58, 76]
    : List.generate(
        6,
        (k) => baseRating(i, sport) == 0
            ? 0
            : (baseRating(i, sport) + k * 3 - 8).clamp(1, 99),
      );
int assessedRating(List<int> values, int verified) =>
    verified < 5 ? 0 : (values.reduce((a, b) => a + b) / values.length).round();

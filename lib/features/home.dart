part of '../main.dart';

const shortcuts = [
  ('Create match|إنشاء مباراة', 'create', Icons.add_circle_outline),
  ('Find match|ابحث عن مباراة', 'matches', Icons.sports_soccer),
  ('Find player|ابحث عن لاعب', 'talent', Icons.person_search_outlined),
  ('Create team|إنشاء فريق', 'newteam', Icons.group_add_outlined),
  ('Challenge team|تحدي فريق', 'teams', Icons.bolt),
  ('Book venue|احجز ملعباً', 'venues', Icons.stadium_outlined),
  ('Join tournament|انضم لبطولة', 'events', Icons.emoji_events_outlined),
  ('Create post|أنشئ منشوراً', 'compose', Icons.edit_outlined),
  ('Free assessment|تقييم مجاني', 'match-0', Icons.verified_outlined),
];
const modules = [
  ('Matches|المباريات', 'matches', Icons.sports_soccer),
  ('Athletes • Radar|الرياضيون والرادار', 'talent', Icons.radar),
  ('Teams & challenges|الفرق والتحديات', 'teams', Icons.groups_outlined),
  ('Venues|الملاعب', 'venues', Icons.stadium_outlined),
  ('Opportunities|الفرص', 'jobs', Icons.work_outline),
  ('Community|المجتمع', 'feed', Icons.dynamic_feed_outlined),
  ('Coaches & officials|المدربون والحكام', 'pros', Icons.sports),
  ('Clubs & academies|الأندية والأكاديميات', 'clubs', Icons.shield_outlined),
  ('Scholarships|المنح', 'jobs-1', Icons.school_outlined),
  ('Schools & universities|المدارس والجامعات', 'campus', Icons.account_balance),
  ('PlayON Pro', 'pro', Icons.diamond_outlined),
  ('Coming soon|قريباً', 'future', Icons.videocam_outlined),
  ('My matches|مبارياتي', 'mine', Icons.calendar_month),
  ('My bookings|حجوزاتي', 'bookings', Icons.event_available),
  ('Invitations|الدعوات', 'trials', Icons.mail_outline),
  ('Settings|الإعدادات', 'settings', Icons.tune),
];

extension Home on Screen {
  void actions() => sheet('Let’s play|لنلعب', [
    for (final a in shortcuts)
      tile(a.$1, '', a.$3, () {
        Navigator.pop(context);
        open(a.$2);
      }),
  ]);
  Widget get selectors => flow([
    ActionChip(
      avatar: const Icon(Icons.sports, size: 18),
      label: Text('$sp ▾'),
      onPressed: () => pick('sport', 'Sport|الرياضة', sports),
    ),
    ActionChip(
      avatar: const Icon(Icons.place_outlined, size: 18),
      label: Text('$place ▾'),
      onPressed: () => pick('city', 'Location|الموقع', towns),
    ),
  ]);
  Widget home() {
    if (role != 0) return dashboard();
    final next = upcoming.where((m) => joined(m) && stage(m) < 3).firstOrNull;
    final hero = next ?? upcoming.first;
    return shell('', [
      selectors,
      txt(
        '${t('Welcome back,|أهلاً،')} ${name(me).split(' ').first}',
        26,
        null,
        FontWeight.w800,
      ),
      player(me, true),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final a in [
            shortcuts[1],
            shortcuts[2],
            shortcuts[5],
            modules[2],
          ])
            Expanded(
              child: InkWell(
                onTap: () => open(a.$2),
                child: Column(
                  spacing: 7,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.all(13),
                      child: Icon(a.$3, color: accent, size: 25),
                    ),
                    Text(
                      t(a.$1).split(RegExp(' [&•]')).first,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      title(
        next == null
            ? 'Up next nearby|قريباً منك'
            : 'Your next match|مباراتك القادمة',
        'matches',
      ),
      matchTile(hero, true),
      title('Open spots|أماكن شاغرة', 'matches'),
      for (final i in upcoming.where((i) => i != hero).take(2)) matchTile(i),
      title('Talent spotlight|مواهب مميزة', 'talent'),
      athleteTile(4),
      link('Team of the week|فريق الأسبوع', 'team-0', Icons.shield, team(0)),
      title('Discover|اكتشف', 'explore'),
      link(
        'PlayON Draft',
        'jobs-2',
        Icons.auto_awesome,
        'Free entry|مشاركة مجانية',
      ),
      link(venue(0), 'venue-0', Icons.stadium, place),
      link('Season cup|كأس الموسم', 'event-0', Icons.emoji_events, sp),
      title('Community|المجتمع', 'feed'),
      post(0),
      link('Investor demo|عرض المستثمر', 'demo', Icons.swap_horiz),
      link('Settings|إعدادات', 'settings', Icons.settings),
    ], root: true);
  }

  Widget directory() {
    if (page == 'demo') {
      final guide = [
        ('Create an athlete|إنشاء رياضي', 'edit-50', 0),
        ('Reveal your card|عرض البطاقة', 'card-50', 0),
        ('Find a verified match|مباراة موثقة', 'matches', 0),
        ('Select position & join|اختر مركزاً وانضم', 'match-0', 0),
        ('Check in & finish match|سجل حضورك وأنهِ المباراة', 'live-0', 3),
        ('Submit assessment|أرسل التقييم', 'evaluate-50', 4),
        ('See your upgrade|بطاقتك الجديدة', 'card-50', 0),
        ('Leaderboard|الترتيب', 'rank', 0),
        ('Scout the athlete|اكتشف الموهبة', 'talent', 5),
        ('Send a trial|دعوة للتجربة', 'profile-50', 5),
        ('Accept invitation|اقبل الدعوة', 'trials', 0),
      ];
      return shell('Demo mode|وضع التجربة', [
        sub(
          t(
            'Local fictional data • Switch roles anytime|بيانات وهمية محلية • بدّل الأدوار في أي وقت',
          ),
        ),
        options('role', roles, role, (i) {
          update({'role': i});
          go('home');
        }),
        title('Athlete account|حساب اللاعب'),
        options(
          'me',
          [name(0), 'New • Noor|جديد • نور', 'Junior|ناشئ', name(50)],
          me == 50 ? 3 : me,
          (i) {
            update({'role': 0, 'me': i == 3 ? 50 : i});
            go('home');
          },
        ),
        title('Guided demo|عرض تفاعلي'),
        sub(
          t(
            'Use ⇄ on Home to return after each step. The demo prospect has four prior observations.|استخدم ⇄ في الرئيسية للعودة بعد كل خطوة. لدى الموهبة أربع ملاحظات سابقة.',
          ),
        ),
        for (final (i, a) in guide.indexed)
          tile(
            '${i + 1}   ${t(a.$1)}',
            roles[a.$3],
            d['guided$i'] == true ? Icons.check_circle : Icons.play_arrow,
            () {
              update({'role': a.$3, 'me': 50, 'sport': 0, 'guided$i': true});
              go(a.$2);
            },
          ),
        link('Welcome & sign in|الترحيب والدخول', 'welcome'),
        link('Settings|الإعدادات', 'settings'),
      ]);
    }
    if (page == 'cup') {
      return shell(labels[3], [
        selectors,
        photo(1),
        title('Season 04  •  PlayON Jordan|الموسم الرابع • الأردن'),
        progress(68),
        sub(t('29 days left • Gold trophy|٢٩ يوماً متبقياً • الكأس الذهبي')),
        link('Leaderboard|الترتيب', 'rank', Icons.leaderboard_outlined),
        link('Tournaments|البطولات', 'events', Icons.emoji_events),
        link('PlayON Draft', 'jobs-2', Icons.auto_awesome),
        link('My matches|مبارياتي', 'mine', Icons.calendar_today),
        link(
          'Trophy cabinet|خزانة الإنجازات',
          'profile-$me',
          Icons.workspace_premium,
        ),
      ], root: true);
    }
    final q = (f['q'] ?? '').toString().toLowerCase();
    return shell(labels[1], [
      field(
        'q',
        'Search sports, people, venues…|ابحث عن رياضات ولاعبين وملاعب',
      ),
      selectors,
      for (final a in modules)
        if (a.$1.toLowerCase().contains(q)) link(a.$1, a.$2, a.$3),
      if (q.isNotEmpty) ...[
        for (int i = 0; i <= 50; i++)
          if (i != 2 && name(i).toLowerCase().contains(q)) athleteTile(i),
        for (int i = 0; i < 20; i++)
          if (venue(i).toLowerCase().contains(q)) link(venue(i), 'venue-$i'),
      ],
    ], root: true);
  }
}

part of '../main.dart';

extension Management on Screen {
  Widget dashboard() {
    final paths = [
      [],
      ['teams', 'create', 'trials', 'events'],
      ['talent', 'training', 'teams', 'work'],
      ['work', 'matches', 'mine'],
      ['work', 'talent', 'matches'],
      ['talent', 'trials', 'jobs'],
      ['clubs', 'talent', 'jobs', 'trials'],
      ['training', 'jobs', 'talent', 'clubs'],
      ['venues', 'bookings', 'owner'],
      ['events', 'create', 'teams'],
      ['guardian', 'trials'],
      ['admin', 'jobs', 'venues', 'events'],
    ][role];
    final tasks = {
      'training': 'Training plans|خطط التدريب',
      'work': 'Assignments|المهام',
      'owner': 'Pricing & maintenance|التسعير والصيانة',
      'admin': 'Review queue|طلبات المراجعة',
      'guardian': 'Child safety|سلامة الطفل',
      'create': 'Create match|إنشاء مباراة',
      'events': 'Tournaments|بطولات',
      for (final a in modules) a.$2: a.$1,
    };
    return shell('', [
      selectors,
      txt(t(roles[role]), 27),
      tile(
        role == 6 || role == 7 ? team(role) : name(role + 15),
        t('Verified • Demo account|موثق • حساب تجريبي'),
        Icons.verified,
        () => open('settings'),
      ),
      box([
        txt(
          t(
            [
              '',
              'Squad • 14|التشكيلة • ١٤',
              'Weekly training • 8 h|التدريب • ٨ ساعات',
              'Assigned games • 4|مباريات • ٤',
              'Assessments • 18|تقييمات • ١٨',
              'Verified prospects • 48|مواهب موثقة • ٤٨',
              'Recruitment|الاستقطاب',
              'Development|التطوير',
              'Occupancy • 76%|الإشغال • ٧٦٪',
              'Entries • 64|المشاركات • ٦٤',
              'Weekly progress|التقدم الأسبوعي',
              'Active accounts • 1,284|الحسابات النشطة • ١٢٨٤',
            ][role],
          ),
          18,
        ),
        chart([32, 54, 43, 71, 65, 82]),
        sub(t('6 months • Fictional data|٦ أشهر • بيانات وهمية')),
      ]),
      if (role == 11)
        flow([
          for (final a in [
            'Athletes  860',
            'Completed  394',
            'Bookings  205',
            'Evaluations  176',
            'JOD  2,305',
          ])
            Chip(label: Text(a)),
        ]),
      for (final p in paths) link(tasks[p]!, p, Icons.arrow_outward),
      if (role == 8)
        txt(
          'JOD  ${list('bookings').where((b) => b['state'] != 2).fold<int>(0, (v, b) => v + b['price'] as int)}',
        ),
      if ([2, 4, 5, 6, 7].contains(role)) ...[
        title('Watchlist|المفضلة'),
        for (int i = 0; i <= 50; i++)
          if (d['watch$role.$i'] == true) athleteTile(i),
      ],
      if ([6, 7].contains(role))
        for (final app in list('apps'))
          box([
            txt(app),
            options(
              '$app',
              [
                'Submitted|تم التقديم',
                'Review|مراجعة',
                'Shortlisted|مرشح',
                'Accepted|مقبول',
                'Rejected|مرفوض',
              ],
              0,
              (a) => update({
                app: [
                  'Submitted|تم التقديم',
                  'Review|مراجعة',
                  'Shortlisted|مرشح',
                  'Accepted|مقبول',
                  'Rejected|مرفوض',
                ][a],
              }),
            ),
            sub(t(d[app])),
          ]),
      link('Demo mode|وضع التجربة', 'demo', Icons.swap_horiz),
    ], root: true);
  }

  Widget management() {
    final i = id;
    final bookings = list('bookings');
    final venues = [...List.generate(20, venue), ...list('venues')];
    final teams = [...List.generate(15, team), ...list('teams')];
    if (page == 'venues' || page == 'teams') {
      final isTeam = page == 'teams', items = isTeam ? teams : venues;
      final rows = [
        for (int j = 0; j < items.length; j++)
          if (items[j].toString().toLowerCase().contains(
                (f['q'] ?? '').toString().toLowerCase(),
              ) &&
              (f['fav'] != true || d['fav$j'] == true))
            j,
      ];
      return shell(isTeam ? 'Teams|الفرق' : 'Venues|الملاعب', [
        selectors,
        field('q', 'Search|بحث'),
        if (isTeam)
          link('Create team|تأسيس فريق', 'newteam', Icons.add)
        else ...[
          link('My bookings|حجوزاتي', 'bookings', Icons.calendar_today),
          check('fav', 'Favorites|المفضلة'),
          options('view', ['List|قائمة', 'Map|خريطة']),
          if (f['view'] == 1)
            mapView(rows.length, (a) => open('venue-${rows[a]}')),
        ],
        for (final j in rows)
          if (isTeam)
            link(
              items[j],
              'team-$j',
              Icons.shield,
              '$place  •  ${89 - j % 20}  •  $sp',
            )
          else
            box([
              photo(2, 125),
              txt(items[j], 19),
              sub(
                '$place   •   ★ 4.${9 - j % 5}   •   ${d['price$j'] ?? 20 + j} JOD/h',
              ),
            ], tap: () => open('venue-$j')),
      ]);
    }
    if (page == 'venue') {
      final cost = int.tryParse('${d['price$i'] ?? 20 + i}') ?? 20;
      final price =
          cost * ((f['length'] ?? 0) + 1) + (f['extra'] == true ? 5 : 0);
      final day = date((f['day'] ?? 0) + 1),
          hour = 16 + (f['hour'] ?? 0),
          court = f['court'] ?? 0;
      return shell('Reserve|احجز', [
        photo(2),
        txt(venues[i], 23),
        sub('$place  •  08:00 – 23:00   ★ 4.8'),
        sub(
          t(
            'Lights • Showers • Parking • Free cancellation up to 24 h|إضاءة • استحمام • مواقف • إلغاء مجاني قبل ٢٤ ساعة',
          ),
        ),
        toggle('fav$i', 'Favorite|المفضلة'),
        options('court', ['Court A|ملعب أ', 'Court B|ملعب ب']),
        options('day', List.generate(7, (j) => date(j + 1))),
        options('hour', List.generate(6, (j) => '${16 + j}:00')),
        options('length', ['1 h', '2 h']),
        check('extra', 'Equipment +5 JOD|معدات +٥ دنانير'),
        options('pay', ['At venue|في الملعب', 'Deposit|عربون', 'Split|تقسيم']),
        title('$price JOD'),
        btn('Review booking|مراجعة الحجز', () {
          if (minor && d['allowBooking'] != true) {
            request('Booking');
            return;
          }
          final end = hour + 1 + (f['length'] ?? 0);
          if (bookings.any(
            (b) =>
                b['state'] != 2 &&
                b['venue'] == i &&
                b['court'] == court &&
                b['day'] == day &&
                b['hour'] < end &&
                b['end'] > hour,
          )) {
            toast(t('Slot taken|محجوز'));
            return;
          }
          confirm('${venues[i]} • $day $hour:00 • $price JOD', () {
            update(
              {
                'bookings': [
                  ...bookings,
                  {
                    'owner': me,
                    'venue': i,
                    'court': court,
                    'day': day,
                    'hour': hour,
                    'end': end,
                    'price': price,
                    'state': 0,
                    'pay': f['pay'] ?? 0,
                  },
                ],
              },
              t('Booking confirmed|تم تأكيد الحجز'),
              'bookings',
            );
            go('bookings');
          });
        }),
      ]);
    }
    if (page == 'bookings') {
      return shell('Bookings|الحجوزات', [
        link('Book venue|حجز ملعب', 'venues'),
        for (final (j, b) in bookings.indexed)
          if (b['owner'] == me || role == 8)
            box([
              txt(venues[b['venue']], 18),
              txt(
                '${b['day']} • ${b['hour']}:00 – ${b['end']}:00  /  ${b['price']} JOD',
              ),
              sub(
                t(
                  [
                    'Reserved|محجوز',
                    'Approved|موافق',
                    'Cancelled|ملغى',
                    'Refund requested|طلب استرداد',
                  ][b['state']],
                ),
              ),
              if (b['state'] != 2) ...[
                Center(
                  child: QrImageView(
                    data: 'PlayON-$j-${b['day']}',
                    size: 138,
                    backgroundColor: Colors.white,
                  ),
                ),
                for (int a in [if (role == 8) 1, 2, if (role != 8) 3])
                  btn(
                    [
                      '',
                      'Approve|موافقة',
                      'Cancel booking|إلغاء الحجز',
                      'Refund|استرداد',
                    ][a],
                    () => confirm('${venues[b['venue']]} • ${b['day']}', () {
                      final copy = [...bookings];
                      copy[j] = {...b, 'state': a};
                      update(
                        {'bookings': copy},
                        t('Booking updated|تم تحديث الحجز'),
                        'bookings',
                      );
                    }),
                    false,
                  ),
              ],
            ]),
      ]);
    }
    if (page == 'owner' && role == 8) {
      return shell('Venue manager|إدارة الملعب', [
        field('name', 'New venue|ملعب جديد'),
        btn('Add venue|إضافة ملعب', () {
          if ((f['name'] ?? '').isNotEmpty) {
            update({
              'venues': [...list('venues'), f['name']],
            }, t('Added|تمت الإضافة'));
          }
        }),
        options('site', venues.cast<String>()),
        field('rate', 'JOD/h'),
        field('service', 'Maintenance date|موعد الصيانة'),
        btn(
          'Save|حفظ',
          () => update({
            'price${f['site'] ?? 0}': f['rate'],
            'service${f['site'] ?? 0}': f['service'],
          }, t('Saved|تم الحفظ')),
        ),
      ]);
    }
    if (page == 'newteam') {
      return shell('Create team|تأسيس فريق', [
        field('name', 'Name|الاسم'),
        field('bio', 'Description|الوصف'),
        selectors,
        options('color', ['Lime|ليموني', 'Blue|أزرق', 'Gold|ذهبي']),
        options('size', ['5', '7', '11']),
        check('hiring', 'Recruiting|نستقطب لاعبين'),
        btn('Create team|تأسيس فريق', () {
          if ((f['name'] ?? '').trim().isEmpty) {
            toast(t('Name required|الاسم مطلوب'));
            return;
          }
          update(
            {
              'teams': [...list('teams'), f['name']],
              'team${teams.length}': {...f, 'owner': me},
            },
            t('Team created|تم التأسيس'),
            'teams',
          );
          go('team-${teams.length}');
        }),
      ]);
    }
    if (page == 'team') {
      final data = d['team$i'] ?? {};
      return shell(teams[i], [
        photo(2),
        Icon(
          Icons.shield,
          size: 54,
          color: [accent, Colors.blue, Colors.amber][data['color'] ?? 0],
        ),
        txt(teams[i], 22),
        sub(data['bio'] ?? 'W 14   D 3   L 2   •   ${89 - i % 20} OVR'),
        title('Head to head|المواجهات'),
        chart([84, 89 - i % 20]),
        options('type', ['Friendly|ودية', 'Ranked|مصنفة']),
        options('day', List.generate(4, (j) => date(j + 1))),
        btn('Challenge team|تحدي الفريق', () => invite(me, 'challenge')),
        link('Group chat|دردشة الفريق', 'chat-${500 + i}'),
        link('Invite players|دعوة لاعبين', 'talent'),
        link('Schedule match|جدولة مباراة', 'create'),
        link('Training|تدريب', 'training'),
        title('Squad|التشكيلة'),
        if (sport == 0)
          options(
            'formation',
            ['4-3-3', '4-4-2', '3-5-2'],
            d['formation$i'] ?? 0,
            (a) => update({'formation$i': a}),
          ),
        for (int j in [
          data['owner'] ?? 0,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
          12,
          if (d['member1'] == true) 1,
        ])
          if (d['remove$i.$j'] != true)
            box([
              athleteTile(j),
              if (role == 1 || data['owner'] == me)
                flow([
                  btn(
                    d['captain$i'] == j ? 'Captain ✓|القائد ✓' : 'Captain|قائد',
                    () => update({'captain$i': j}),
                    false,
                  ),
                  btn(
                    'Remove|إزالة',
                    () => update({'remove$i.$j': true}),
                    false,
                  ),
                ]),
            ]),
      ]);
    }
    if (page == 'guardian' && role == 10) {
      return shell('Guardian|ولي الأمر', [
        athleteTile(2),
        toggle('verifiedGuardian', 'Guardian verified|توثيق الولي'),
        for (final a in ['Match', 'Booking', 'Trial', 'Media'])
          toggle(
            'allow$a',
            '$a ${d['request$a'] == true ? ' • Requested' : ''}',
          ),
        field('number', 'Emergency contact|رقم الطوارئ', d['emergency'] ?? ''),
        btn(
          'Save|حفظ',
          () => update({'emergency': f['number']}, t('Saved|حفظ')),
        ),
        link('Coach|المدرب', 'chat-15'),
      ]);
    }
    if (page == 'admin' && role == 11) {
      final records = [
        ...list('issues'),
        'Evaluator • Ahmad',
        'Venue • Khalda',
        'Club • Falcons',
        'Scholarship • Salt',
        'Rating • PO-4100',
        'Identity • Noor',
        'Tournament • Open',
        'Subscription • Pro',
        for (int j = 0; j < 50; j++) name(j),
      ];
      return shell('Administration|الإدارة', [
        field('q', 'Filter|تصفية'),
        options('status', [
          'All|الكل',
          'Pending|معلّق',
          'Approved|مقبول',
          'Rejected|مرفوض',
        ]),
        for (final a in records)
          if (a.toLowerCase().contains(
                (f['q'] ?? '').toString().toLowerCase(),
              ) &&
              ((f['status'] ?? 0) == 0 || (d['review$a'] ?? 1) == f['status']))
            tile(
              a,
              [
                '',
                'Pending|معلّق',
                'Approved|مقبول',
                'Rejected|مرفوض',
              ][d['review$a'] ?? 1],
              Icons.policy,
              () => sheet(a, [
                for (int j in [2, 3])
                  btn(j == 2 ? 'Approve|قبول' : 'Reject|رفض', () {
                    Navigator.pop(context);
                    update({'review$a': j}, t('Updated|تم التحديث'));
                  }, j == 2),
              ]),
            ),
      ]);
    }
    if (page == 'pro') {
      return shell('PlayON Pro', [
        const Icon(Icons.diamond_outlined, size: 72, color: Colors.amber),
        txt(
          t(
            'Pay for services. Never pay for talent.|ادفع للخدمات فقط. الموهبة لا تُشترى.',
          ),
          24,
        ),
        box([
          txt(
            t(
              'Free • Cards, ratings, trials & discovery|مجاناً • البطاقات والتقييمات والفرص',
            ),
          ),
        ]),
        box([
          txt('Pro  •  4.99 JOD'),
          sub(t('Monthly • Card cosmetics|شهري • تخصيص البطاقة')),
          btn(
            d['pro'] == true ? 'Cancel Pro|إلغاء' : 'Mock checkout|دفع تجريبي',
            () => confirm(
              'PlayON Pro',
              () => update({
                'pro': d['pro'] != true,
                'billing': [date(0), ...list('billing')],
              }),
            ),
          ),
        ]),
        for (final a in list('billing')) sub('$a • Pro'),
      ]);
    }
    if (page == 'future') {
      return shell('Coming Soon|قريباً', [
        photo(2),
        sub(t('Concepts • Demo only|تصورات تجريبية')),
        for (final a in [
          'Smart cameras & recording|كاميرات وتسجيل',
          'Player tracking & heatmaps|التتبع والخرائط الحرارية',
          'Sprint speed & passing|السرعة والتمرير',
          'AI coaching & reports|تدريب وتقارير ذكية',
        ])
          box([
            txt(t(a)),
            chart([35, 76, 54, 92]),
          ]),
      ]);
    }
    if (page == 'training') {
      return shell('Training|التدريب', [
        field('plan', 'Training plan|خطة التدريب'),
        options('day', List.generate(7, (j) => date(j + 1))),
        btn(
          'Schedule|جدولة',
          () => update({
            'plans': [
              '${date((f['day'] ?? 0) + 1)} • ${f['plan'] ?? sp}',
              ...list('plans'),
            ],
          }),
        ),
        for (final p in list('plans')) toggle(p, p),
        for (int j = 3; j < 12; j++) toggle('present$j', name(j)),
      ]);
    }
    if (page == 'work') {
      return shell('Assignments|المهام', [
        selectors,
        txt(
          'JOD  ${List.generate(8, (j) => j).where((j) => d['work$role.$j'] == 4).length * 15}',
        ),
        for (int j = 0; j < 8; j++)
          box([
            matchTile(j),
            txt('15 JOD • 90 min'),
            if ((d['work$role.$j'] ?? 0) < 4)
              btn(
                [
                  'Apply|تقديم',
                  'Accept|قبول',
                  'Check in|حضور',
                  'Complete|إتمام',
                ][d['work$role.$j'] ?? 0],
                () => update({'work$role.$j': (d['work$role.$j'] ?? 0) + 1}),
              ),
            link(
              role == 3 ? 'Scoreboard|النتائج' : 'Athletes|الرياضيون',
              role == 3 ? 'live-$j' : 'talent',
            ),
          ]),
      ]);
    }
    return shell(
      page == 'pros'
          ? 'Professionals|المحترفون'
          : page == 'campus'
          ? 'Campus|الجامعات'
          : 'Clubs|الأندية',
      [
        selectors,
        for (int j = 0; j < (page == 'pros' ? 20 : 10); j++)
          if (page == 'pros')
            tile(
              name(15 + j),
              '${t(roles[j < 10
                  ? 2
                  : j < 15
                  ? 3
                  : 4])} ✓  •  15 JOD  ★ 4.8',
              Icons.verified,
              () => sheet(name(j + 15), [
                txt('$sp  •  Level A  •  6 seasons'),
                btn('Request session|طلب جلسة', () {
                  Navigator.pop(context);
                  invite(j + 15, 'training');
                }),
              ]),
            )
          else
            link(
              '${team(j)} ${page == 'campus'
                  ? j.isEven
                        ? 'University'
                        : 'School'
                  : j.isEven
                  ? 'Academy'
                  : 'SC'}',
              'team-$j',
              Icons.shield,
              '$place ✓',
            ),
      ],
    );
  }
}

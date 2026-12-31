part of '../main.dart';

extension Competition on Screen {
  String date(int days) {
    final x = DateTime.now().add(Duration(days: days));
    return '${x.day}/${x.month}';
  }

  List<int> get upcoming => [
    for (int i = list('games$sport').length - 1; i >= 0; i--) 50 + i,
    ...List.generate(30, (i) => i),
  ];
  Data game(int i) => i >= 50 && i - 50 < list('games$sport').length
      ? list('games$sport')[i - 50]
      : {};
  String matchName(int i) =>
      game(i)['name'] ?? '${venue(i)} • ${t(rules[sport].$4)}';
  String when(int i) =>
      '${date(game(i)['day'] ?? (i >= 30 ? 29 - i : 1 + i ~/ 3))}   •   ${game(i)['hour'] ?? (17 + i % 5)}:00';
  String mk(int i) => '$sport.$i';
  int stage(int i) => d['stage${mk(i)}'] ?? (i >= 30 && i < 50 ? 3 : 0);
  bool joined(int i) => d['join${mk(i)}.$me'] != null;
  int capacity(int i) => game(i)['size'] ?? math.max(2, rules[sport].$3 * 2);
  List<int> members(int i) => [
    for (int j in [0, 1, 2, 50])
      if (d['join${mk(i)}.$j'] != null) j,
  ];
  int spots(int i) =>
      math.max(0, math.min(capacity(i), 2 + i % 3) - members(i).length);
  String fee(int i) => '${game(i)['fee'] ?? (i % 3 == 0 ? 0 : 3 + i % 4)} JOD';
  Widget matchTile(int i, [bool featured = false]) {
    final body = column([
      flow([
        Icon(Icons.verified, size: 17, color: accent),
        txt(when(i), 13, accent),
        sub(fee(i)),
      ]),
      txt(matchName(i), 17),
      sub(
        '$place • ${1 + i % 9}.${i % 9} km  •  ${stage(i) >= 3
            ? t(stage(i) == 3 ? 'Final|انتهت' : 'Cancelled|ألغيت')
            : joined(i)
            ? t('Joined ✓|انضممت ✓')
            : '${spots(i)} ${t('spots left|متبقي')}'}',
      ),
    ], 5);
    return box(
      [
        if (featured) photo(1, 142),
        Row(
          children: [
            if (!featured) ...[
              SizedBox(width: 66, child: photo(i % 2 + 1, 74)),
              const SizedBox(width: 12),
            ],
            Expanded(child: body),
            Icon(Icons.chevron_right, color: muted),
          ],
        ),
      ],
      tap: () => open('match-$i'),
      pad: 12,
    );
  }

  Widget mapView(
    int count,
    void Function(int) select, [
    bool regional = false,
  ]) => Container(
    height: 310,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xff193637),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Stack(
      children: [
        for (int i = 0; i < 12; i++)
          Positioned(
            top: i * 30 - 20,
            left: -20,
            child: Transform.rotate(
              angle: i % 2 == 0 ? .35 : -.8,
              child: Container(width: 600, height: 6, color: Colors.white12),
            ),
          ),
        for (int j = 0; j < math.min(8, count); j++)
          Align(
            alignment: Alignment(
              j % 2 == 0 ? -.72 : .72,
              -.88 + (j ~/ 2) * .56,
            ),
            child: ActionChip(
              label: Text(regional ? t(towns[j]) : '${j + 1} • ${j + 1} km'),
              onPressed: () => select(j),
            ),
          ),
        const Align(
          alignment: Alignment.bottomCenter,
          child: Text(
            'SIMULATION',
            style: TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ),
      ],
    ),
  );
  Widget pitch(int i) {
    final count = capacity(i);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xff154539), Color(0xff237055)],
        ),
      ),
      child: column([
        for (int a = 0; a < count; a += 4)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int j = a; j < math.min(a + 4, count); j++)
                Flexible(
                  child: ChoiceChip(
                    showCheckmark: false,
                    selectedColor: lime,
                    backgroundColor: ink,
                    labelStyle: TextStyle(
                      color: f['slot'] == j ? ink : Colors.white,
                      fontSize: 11,
                    ),
                    label: Text(
                      members(i)
                              .where((m) => d['join${mk(i)}.$m'] == j)
                              .map((m) => name(m).split(' ').first)
                              .firstOrNull ??
                          (j < math.min(count, 2 + i % 3)
                              ? positions[j % positions.length]
                              : '✓'),
                    ),
                    selected: f['slot'] == j,
                    onSelected:
                        j < math.min(count, 2 + i % 3) &&
                            !members(i).any((m) => d['join${mk(i)}.$m'] == j)
                        ? (_) => change('slot', j)
                        : null,
                  ),
                ),
            ],
          ),
      ]),
    );
  }

  Widget competition() {
    final i = id, k = mk(i), state = stage(i);
    final mine = 'join$k.$me';
    if (page == 'create') {
      final step = f['step'] ?? 0;
      final s = f['sport'] ?? sport;
      final name = f['name'] ?? '${t(sports[s])} • ${venue(f['venue'] ?? 0)}';
      return shell('Create match|إنشاء مباراة', [
        progress((step + 1) * 25),
        title('${step + 1} / 4'),
        if (step == 0) ...[
          field('name', 'Match name|اسم المباراة'),
          options('sport', sports, sport),
          options('type', [
            'Verified|موثقة',
            'Friendly|ودية',
            'Ranked|مصنفة',
            'Placement|تقييم',
            'Private|خاصة',
            'Challenge|تحدي',
          ]),
          txt(t(rules[s].$4)),
        ],
        if (step == 1) ...[
          options('venue', List.generate(6, venue)),
          options('day', List.generate(7, (j) => date(j + 1))),
          options('hour', ['17:00', '18:00', '19:00', '20:00']),
          options('duration', ['60 min', '90 min', '120 min']),
        ],
        if (step == 2) ...[
          options('level', ['Open|مفتوح', 'Beginner|مبتدئ', 'Advanced|متقدم']),
          options('age', ['18+', '21+', 'U18']),
          options('size', [
            for (int a in [2, 4, 8, 10, 14, 22]) '$a',
          ]),
          options('position', rules[s].$1.split(' ')),
          field('invite', 'Invite username|دعوة مستخدم'),
          check('ref', 'Referee|حكم'),
          check('eval', 'Evaluator|مقيّم'),
          field('fee', 'JOD', '0'),
        ],
        if (step == 3)
          box([
            txt(name),
            txt(
              '${venue(f['venue'] ?? 0)} • ${date((f['day'] ?? 0) + 1)} • ${17 + (f['hour'] ?? 0)}:00',
            ),
            sub('${f['fee'] ?? 0} JOD • ${60 + 30 * (f['duration'] ?? 0)} min'),
          ]),
        btn(step == 3 ? 'Publish match|نشر المباراة' : 'Continue|متابعة', () {
          if (step < 3) {
            change('step', step + 1);
            return;
          }
          final games = list('games$s'), idx = 50 + games.length;
          update(
            {
              'sport': s,
              'games$s': [
                ...games,
                {
                  ...f,
                  'name': name,
                  'day': (f['day'] ?? 0) + 1,
                  'hour': 17 + (f['hour'] ?? 0),
                  'size': [2, 4, 8, 10, 14, 22][f['size'] ?? 0],
                  'owner': me,
                },
              ],
            },
            t('Published|تم النشر'),
            'match-$idx',
          );
          go('match-$idx');
        }),
        if (step > 0)
          btn('Previous|السابق', () => change('step', step - 1), false),
        btn(
          'Save draft|حفظ مسودة',
          () => update({
            'draft': f.map((k, v) => MapEntry(k, v)),
          }, t('Saved|محفوظ')),
          false,
        ),
        if (d['draft'] != null)
          btn('Resume draft|متابعة المسودة', () {
            f.addAll(d['draft']);
            change('step', f['step'] ?? 0);
          }, false),
      ]);
    }
    if (page == 'matches' || page == 'mine') {
      final mode = f['mode'] ?? 0;
      final ids = [
        for (final j in [
          ...upcoming,
          if (page == 'mine') ...List.generate(20, (v) => 30 + v),
        ])
          if ((page != 'mine' ||
                  joined(j) ||
                  game(j)['owner'] == me ||
                  j >= 30 && j < 50) &&
              (f['free'] != true || fee(j) == '0 JOD') &&
              (mode != 2 || gameDay(j) == (f['day'] ?? 0) + 1) &&
              matchName(
                j,
              ).toLowerCase().contains((f['q'] ?? '').toString().toLowerCase()))
            j,
      ];
      return shell('Matches|المباريات', [
        selectors,
        flow([
          btn('Create match|إنشاء مباراة', () => open('create')),
          btn('My matches|مبارياتي', () => open('mine'), false),
        ]),
        field('q', 'Search|بحث'),
        options('mode', ['List|قائمة', 'Map|خريطة', 'Calendar|تقويم']),
        if (mode == 1) mapView(ids.length, (j) => open('match-${ids[j]}')),
        if (mode == 2) options('day', List.generate(10, (j) => date(j + 1))),
        check('free', 'Free only|مجانية فقط'),
        if (ids.isEmpty) sub(t('No matches|لا توجد مباريات')),
        for (final j in ids) matchTile(j),
      ]);
    }
    if (page == 'match') {
      return shell('Match centre|المباراة', [
        photo(1),
        txt(matchName(i), 23),
        txt('${when(i)}  •  ${fee(i)}'),
        sub(
          '$sp • $place • ${capacity(i) - spots(i)}/${capacity(i)} • ${t(rules[sport].$5)}',
        ),
        link(
          venue(game(i)['venue'] ?? i % 20),
          'venue-${game(i)['venue'] ?? i % 20}',
          Icons.location_on,
        ),
        title('Pick your position|اختر مركزك'),
        pitch(i),
        if (state < 3) ...[
          btn(
            joined(i)
                ? 'Leave match|مغادرة المباراة'
                : spots(i) == 0
                ? 'Join waitlist|قائمة الانتظار'
                : 'Join match|انضم للمباراة',
            () {
              if (joined(i)) {
                update({mine: null}, t('Left match|غادرت المباراة'), 'matches');
                return;
              }
              if (spots(i) == 0) {
                update({
                  'wait$k.$me': true,
                }, t('Waitlisted|على قائمة الانتظار'));
                return;
              }
              if (f['slot'] == null) {
                toast(t('Choose a position|اختر مركزاً'));
                return;
              }
              if (minor && d['allowMatch'] != true) {
                request('Match');
                return;
              }
              update(
                {mine: f['slot']},
                '${t('Joined|انضممت')} • ${matchName(i)}',
                'match-$i',
              );
            },
          ),
          if (game(i)['owner'] == me)
            btn(
              'Cancel match|إلغاء المباراة',
              () => confirm(
                'Cancel match?|إلغاء المباراة؟',
                () => update({'stage$k': 4}),
              ),
              false,
            ),
        ],
        if (state != 4 && (joined(i) || role == 3 || state == 3))
          link(
            state == 3
                ? 'Match report|تقرير المباراة'
                : 'Check in & live score|تسجيل الحضور والنتائج',
            'live-$i',
            Icons.qr_code,
          ),
        link(
          'Match chat|محادثة المباراة',
          'chat-${100 + i}',
          Icons.forum_outlined,
        ),
        link('Invite players|دعوة اللاعبين', 'talent'),
        sub(
          t(
            'Cancel up to 6 hours before play • Referee Ali • Evaluator Rami|إلغاء قبل ٦ ساعات • الحكم علي • المقيّم رامي',
          ),
        ),
        for (final m in members(i)) athleteTile(m),
      ]);
    }
    if (page == 'live') {
      final a = d['a$k'] ?? (i >= 30 ? 3 : 0),
          b = d['b$k'] ?? (i >= 30 ? 1 : 0);
      final events = list('log$k');
      return shell('Verified • Live|موثقة • مباشر', [
        txt(matchName(i), 21),
        box([
          Center(child: txt('$a   :   $b', 50, accent)),
          Center(
            child: txt(
              [
                'QR',
                t('Checked in|تم الحضور'),
                "${d['min$k'] ?? 0}′",
                t('Final|انتهت'),
                t('Cancelled|ملغاة'),
              ][state],
            ),
          ),
        ]),
        if (state == 0) ...[
          Center(
            child: QrImageView(
              data: 'MATCH-$k',
              backgroundColor: Colors.white,
              size: 160,
            ),
          ),
          btn(
            'Simulate QR check-in|تسجيل الحضور',
            () => update({'stage$k': 1}),
          ),
        ],
        if (state == 1)
          btn('Start match|بدء المباراة', () => update({'stage$k': 2})),
        if (state == 2) ...[
          flow([
            for (final e in [
              '+5 min',
              if ([6, 7, 8, 13].contains(sport))
                'Lap|لفة'
              else ...[
                'A +1',
                'B +1',
                'Foul|خطأ',
                'Yellow|صفراء',
                'Red|حمراء',
                'Sub|تبديل',
              ],
            ])
              btn(
                e,
                () => update({
                  'min$k': (d['min$k'] ?? 0) + (e == '+5 min' ? 5 : 1),
                  'a$k': a + (e == 'A +1' ? 1 : 0),
                  'b$k': b + (e == 'B +1' ? 1 : 0),
                  'log$k': [t(e), ...events],
                }),
                false,
              ),
          ]),
          btn(
            'Finish match|إنهاء المباراة',
            () => confirm(
              'Final • $a – $b',
              () => update(
                {'stage$k': 3},
                t('Result verified|تم توثيق النتيجة'),
                'live-$i',
              ),
            ),
          ),
        ],
        if (state == 3) ...[
          txt('MVP  •  ${name(me)}'),
          options('feedback', ['Fair|عادل', 'Great|رائع']),
          link('Performance report|تقرير الأداء', 'profile-$me'),
          link('Evaluator demo|تجربة المقيّم', 'demo'),
        ],
        for (final e in events) sub(e),
      ]);
    }
    final cups = [
      ...List.generate(10, (j) => '${team(j)} Open'),
      ...list('cups$sport'),
    ];
    if (page == 'events') {
      return shell('Tournaments|البطولات', [
        selectors,
        if (role == 9) ...[
          field('cup', 'Tournament name|اسم البطولة'),
          btn(
            'Publish|نشر',
            () => update({
              'cups$sport': [...list('cups$sport'), f['cup'] ?? 'Open Cup'],
            }),
          ),
        ],
        for (final (j, c) in cups.indexed)
          link(c, 'event-$j', Icons.emoji_events, '${date(j + 3)} • $sp'),
      ]);
    }
    return shell('Tournament|بطولة', [
      photo(2),
      txt(i < cups.length ? cups[i] : 'Open', 23),
      sub('$sp • ${date(i + 3)} • 0 JOD • ${venue(i)}'),
      btn(
        d['cup$k.$me'] == true ? 'Withdraw|انسحب' : 'Register|تسجيل',
        () => update(
          {'cup$k.$me': d['cup$k.$me'] != true},
          t('Registration updated|تم تحديث التسجيل'),
          'event-$i',
        ),
      ),
      if (role == 9) ...[
        field('result', 'Final score|النتيجة'),
        btn(
          'Publish result|نشر النتيجة',
          () => update({'result$k': f['result']}),
        ),
      ],
      title('Fixtures|المواجهات'),
      for (int j = 0; j < 4; j++)
        box([
          txt('${team(j * 2)}   ×   ${team(j * 2 + 1)}'),
          sub(j == 0 ? d['result$k'] ?? date(i + 3) : date(i + 3 + j)),
        ]),
      title('Standings|الترتيب'),
      for (int j = 0; j < 4; j++)
        link(
          '${j + 1}. ${team(j)}',
          'team-$j',
          Icons.shield,
          '${12 - j * 3} pts',
        ),
    ]);
  }

  int gameDay(int i) => game(i)['day'] ?? 1 + i ~/ 3;
}

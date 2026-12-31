part of '../main.dart';

extension Identity on Screen {
  int rating(int i) => d['rating${keyFor(i)}'] ?? baseRating(i, sport);
  int verified(int i) =>
      d['verified${keyFor(i)}'] ??
      (i == 50
          ? 4
          : i == 1
          ? 3
          : i == 0 && sport == 0
          ? 47
          : 6 + i % 34);
  List<int> stats(int i) =>
      List<int>.from(d['stats${keyFor(i)}'] ?? skills(i, sport));
  List<String> get positions => rules[sport].$1.split(' ');
  List<String> get metrics => rules[sport].$2.split(' ');
  String pos(int i) => d['pos${keyFor(i)}'] ?? positions[i % positions.length];
  bool private(int i) =>
      i == 2 || d['minor$i'] == true || d['private$i'] == true;
  bool get scout => [2, 5, 6, 7].contains(role);
  Widget athleteTile(int i) => tile(
    name(i),
    '${pos(i)}  •  ${t(towns[i % 8])}  •  ${verified(i)} ✓',
    Icons.person,
    () => open('profile-$i'),
    lead: face(i),
    end: txt(rating(i) == 0 ? '—' : '${rating(i)}', 22, accent),
  );
  Widget player(int i, [bool compact = false]) {
    final r = rating(i), backside = !compact && f['flip'] == true;
    final tone = switch (r) {
      >= 95 => Colors.orangeAccent,
      >= 90 => Colors.cyanAccent,
      >= 80 => lime,
      >= 70 => Colors.amberAccent,
      >= 60 => Colors.blueGrey.shade100,
      >= 40 => Colors.deepOrangeAccent,
      _ => Colors.white70,
    };
    return GestureDetector(
      onHorizontalDragUpdate: (e) =>
          change('tilt', (e.localPosition.dx / 500 - .5).clamp(-.18, .18)),
      onHorizontalDragEnd: (_) => change('tilt', 0.0),
      onTap: () => compact ? open('card-$i') : change('flip', !backside),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, .001)
          ..rotateY(f['tilt'] ?? 0.0),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xff101612),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tone.withValues(alpha: .5)),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          transitionBuilder: (child, a) => AnimatedBuilder(
            animation: a,
            builder: (_, _) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY((1 - a.value) * 1.57),
              child: child,
            ),
          ),
          child: Stack(
            key: ValueKey(backside),
            children: [
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FractionallySizedBox(
                    widthFactor: compact ? .58 : .78,
                    heightFactor: 1,
                    child: ShaderMask(
                      shaderCallback: (rect) =>
                          LinearGradient(
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,

                            colors: const [
                              Colors.transparent,
                              Colors.black,
                              Colors.black,
                            ],
                            stops: const [0, .46, 1],
                          ).createShader(
                            rect,
                            textDirection: Directionality.of(context),
                          ),
                      blendMode: BlendMode.dstIn,
                      child: Photo(d['picture$i'] ?? (i == 1 ? 3 : 0)),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        backside ? Colors.black87 : Colors.transparent,
                        Colors.black.withValues(alpha: compact ? .56 : .94),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: column([
                  if (!backside) ...[
                    txt(
                      'PLAYON   /   ${t(tier(r)).toUpperCase()}',
                      12,
                      tone,
                      FontWeight.w900,
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: r.toDouble()),
                      duration: const Duration(milliseconds: 850),
                      builder: (_, v, _) => txt(
                        r == 0 ? '—' : '${v.round()}',
                        compact ? 48 : 72,
                        Colors.white,
                        FontWeight.w900,
                      ),
                    ),
                    txt('${pos(i)}   •   $sp', 14, Colors.white),
                    if (!compact) const SizedBox(height: 58),
                    flow([
                      txt(
                        name(i),
                        compact ? 21 : 26,
                        Colors.white,
                        FontWeight.w800,
                      ),
                      if (r > 0) Icon(Icons.verified, color: tone, size: 19),
                      if (compact && r > 0) txt('↗ +2', 14, tone),
                    ]),
                    if (!compact) ...[
                      txt(
                        'JO   /   ${team(i)}   /   PO-$sport-${4100 + i}',
                        13,
                        Colors.white70,
                      ),
                      const Divider(),
                      flow([
                        for (int j = 0; j < 6; j++)
                          SizedBox(
                            width: 75,
                            child: txt(
                              '${metrics[j]}  ${stats(i)[j]}',
                              14,
                              tone,
                            ),
                          ),
                      ]),
                      txt(
                        '${d['skin'] ?? 'Classic'}   •   S04     ↻',
                        12,
                        Colors.white70,
                      ),
                    ],
                  ] else ...[
                    txt(name(i), 24, tone),
                    txt(
                      '${verified(i)}  ${t('verified • Form|موثقة • الأداء')}   W W D W L',
                      15,
                      Colors.white,
                    ),
                    for (int j = 0; j < 6; j++) ...[
                      txt('${metrics[j]}   ${stats(i)[j]}', 14, Colors.white),
                      progress(stats(i)[j], tone),
                    ],
                    txt(
                      t(
                        'Reliability 98% • Community 4.8/5|الموثوقية ٩٨٪ • المجتمع ٤٫٨',
                      ),
                      14,
                      Colors.white,
                    ),
                    txt(
                      '${t('Confidence|الثقة')}  ${math.min(98, verified(i) * 7)}%  •  ${team(i)} MVP',
                      14,
                      tone,
                    ),
                  ],
                ], 7),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget identity() {
    final i = page == 'profile' && widget.page == 'profile' ? me : id;
    final k = keyFor(i), r = rating(i), n = verified(i);
    final reports = list('reports$k');
    if (page == 'rank' || page == 'talent') {
      final rank = page == 'rank';
      final results = [
        for (int j = 0; j <= 50; j++)
          if (!private(j) &&
              d['blocked$j'] != true &&
              (!rank || rating(j) > 0) &&
              name(j).toLowerCase().contains(
                (f['q'] ?? '').toString().toLowerCase(),
              ) &&
              rating(j) >= (f['min'] ?? 0) &&
              (f['pos'] == null ||
                  f['pos'] == 0 ||
                  pos(j) == positions[f['pos'] - 1]) &&
              (f['region'] == null || j % 8 == f['region']) &&
              (f['watch'] != true || d['watch$role.$j'] == true) &&
              (f['available'] != true || d['avail$j'] != 5))
            j,
      ]..sort((a, b) => rating(b).compareTo(rating(a)));
      return shell(
        rank
            ? 'PlayON • Jordan|بلاي أون • الأردن'
            : 'Talent radar|رادار المواهب',
        [
          selectors,
          if (!rank) ...[
            field('q', 'Athlete name|اسم اللاعب'),
            options('pos', ['All|الكل', ...positions]),
            check('available', 'Available|متاح'),
            if (scout) check('watch', 'Watchlist|قائمتي'),
            if (f['map'] == true) mapView(8, (j) => change('region', j), true),
            btn(
              f['map'] == true
                  ? 'Clear map|مسح الخريطة'
                  : 'Regional map|خريطة المناطق',
              () {
                change('map', f['map'] != true);
                change('region', null);
              },
              false,
            ),
          ],
          options(
            'min',
            ['0+', '60+', '80+', '90+'],
            [0, 60, 80, 90].indexOf(f['min'] ?? 0),
            (v) => change('min', [0, 60, 80, 90][v]),
          ),
          sub('${results.length}  •  $sp  /  S04'),
          for (final (index, j) in results.indexed)
            Row(
              children: [
                if (rank)
                  SizedBox(width: 32, child: txt('${index + 1}', 14, accent)),
                Expanded(child: athleteTile(j)),
              ],
            ),
        ],
      );
    }
    if (private(i) && !(me == i && role == 0) && role != 10) {
      return shell('Private|خاص', [
        sub(t('Guardian access only|لولي الأمر فقط')),
      ]);
    }
    if (page == 'evaluate') {
      if (![2, 4].contains(role)) {
        return shell('Assessment|التقييم', [
          link('Switch to evaluator|بدّل إلى المقيّم', 'demo'),
        ]);
      }
      final vals = [
        for (int j = 0; j < 6; j++)
          (f['v$j'] as int?) ?? math.max(75, stats(i)[j] + 2).clamp(1, 99),
      ];
      final next = assessedRating(vals, n + 1);
      return shell('Evaluation|التقييم', [
        athleteTile(i),
        sub('$sp • ${pos(i)}'),
        for (int j = 0; j < 6; j++)
          box([
            txt('${metrics[j]}   ${vals[j]}'),
            Slider(
              value: vals[j].toDouble(),
              min: 40,
              max: 99,
              divisions: 59,
              onChanged: (v) => change('v$j', v.round()),
            ),
          ]),
        field('note', 'Strengths & development plan|نقاط القوة وخطة التطوير'),
        sub(
          t(
            'Mock score • mean of six skills after five observations|تقييم تجريبي • متوسط ست مهارات بعد خمس ملاحظات',
          ),
        ),
        btn(
          'Submit evaluation|إرسال التقييم',
          () => confirm('${name(i)}  •  $r → $next', () {
            update(
              {
                'rating$k': next,
                'stats$k': vals,
                'verified$k': n + 1,
                'reports$k': [
                  '${t(roles[role])}  •  $r → $next   ${f['note'] ?? ''}',
                  ...reports,
                ],
              },
              '${name(i)} • ${t('Assessment received|تم التقييم')}',
              'card-$i',
            );
            go('card-$i');
          }),
        ),
      ]);
    }
    if (page == 'cv') {
      return shell('Sports CV|السيرة الرياضية', [
        player(i),
        txt('${name(i)} • $sp • ${pos(i)} • $r'),
        sub('${team(i)} • $n ✓'),
        QrImageView(
          data: 'PlayON:$k',
          backgroundColor: Colors.white,
          size: 164,
        ),
        btn('Copy profile|نسخ الملف', () {
          Clipboard.setData(
            ClipboardData(text: 'PlayON PO-${4100 + i} ${name(i)} $sp $r'),
          );
          toast(t('Copied|تم النسخ'));
        }),
        btn(
          'Mock PDF export|تصدير تجريبي',
          () => toast('CV-$k.pdf • Demo'),
          false,
        ),
      ]);
    }
    if (page == 'card') {
      return shell('Player card|بطاقة اللاعب', [
        selectors,
        player(i),
        sub(t('Tap to flip • Drag to tilt|اضغط للقلب • اسحب للإمالة')),
        if (r == 0) ...[
          title('Placement|التصنيف'),
          progress(n * 20),
          txt('$n / 5 ✓'),
          link('Free assessment|تقييم مجاني', 'match-0'),
        ],
        if (d['pro'] == true)
          options(
            'skin',
            ['Classic', 'Orbit', 'Gold'],
            ['Classic', 'Orbit', 'Gold'].indexOf(d['skin'] ?? 'Classic'),
            (j) => update({
              'skin': ['Classic', 'Orbit', 'Gold'][j],
            }),
          ),
        link('Share & QR|مشاركة ورمز', 'cv-$i', Icons.qr_code),
        title('Evolution|التطور'),
        chart([
          if (r > 0) ...[r - 8, r - 3, r - 2],
          r,
        ]),
        for (final report in reports) txt(report),
        link('View profile|عرض الحساب', 'profile-$i'),
      ]);
    }
    final tab = f['tab'] ?? 0;
    final own = i == me && role == 0;
    return shell('Passport|الجواز الرياضي', [
      selectors,
      player(i, true),
      sub(
        '@${i == 0 ? 'issa.mansi' : 'playon$i'}   •   PO-${4100 + i}   •   ${t('Jordan|الأردن')}   ✓ $n',
      ),
      if (own) ...[
        flow([
          btn('Edit profile|تعديل الملف', () => open('edit-$i'), false),
          btn('Settings|الإعدادات', () => open('settings'), false),
        ]),
        options(
          'avail',
          [
            'Play now|الآن',
            'Team|فريق',
            'Trials|تجارب',
            'Coach|مدرب',
            'Weekend|العطلة',
            'Unavailable|غير متاح',
          ],
          d['avail$i'] ?? 0,
          (j) => update({'avail$i': j}),
        ),
      ] else if (!minor && !private(i)) ...[
        flow([
          btn(
            d['follow$me.$i'] == true
                ? 'Unfollow|إلغاء المتابعة'
                : 'Follow|متابعة',
            () => update({'follow$me.$i': d['follow$me.$i'] != true}),
          ),
          btn('Message|مراسلة', () => open('chat-$i'), false),
          btn('Invite to team|دعوة للفريق', () => invite(i, 'team'), false),
          if (scout) ...[
            btn(
              d['watch$role.$i'] == true ? 'Saved ✓|محفوظ' : 'Watchlist|حفظ',
              () => update({'watch$role.$i': d['watch$role.$i'] != true}),
              false,
            ),
            btn('Send trial|دعوة للتجربة', () => invite(i, 'trial')),
          ],
        ]),
        if (scout) ...[
          field(
            'notes',
            'Private notes|ملاحظات خاصة',
            d['notes$role.$i'] ?? '',
          ),
          btn(
            'Save notes|حفظ الملاحظات',
            () => update({
              'notes$role.$i': f['notes'] ?? d['notes$role.$i'],
            }, t('Saved|محفوظ')),
            false,
          ),
        ],
      ],
      if ([2, 4].contains(role)) link('Evaluate|تقييم', 'evaluate-$i'),
      link('Sports CV & QR|السيرة والرمز', 'cv-$i', Icons.qr_code),
      options('tab', [
        'Overview|ملخص',
        'Stats|إحصاءات',
        'Career|المسيرة',
        'Matches|مباريات',
        'Media|وسائط',
        'Awards|الجوائز',
        'Evaluations|تقييمات',
      ]),
      if (tab == 0)
        box([
          txt(team(i)),
          sub(
            d['bio$i'] ??
                t('Building my game in Jordan.|أطوّر مهاراتي في الأردن.'),
          ),
          txt(
            '${d['height$i'] ?? 178} cm  •  ${d['weight$i'] ?? 72} kg   •   ${d['foot$i'] ?? t('Right|يمين')}',
          ),
          sub(
            t(
              '312 followers • 86 following • 4 seasons|٣١٢ متابعاً • ٨٦ متابَعاً • ٤ مواسم',
            ),
          ),
        ]),
      if (tab == 1) ...[
        if (sport == 0)
          txt(
            t(
              '18 goals   •   23 assists   •   9 MVP|١٨ هدفاً • ٢٣ تمريرة حاسمة • ٩ أفضل لاعب',
            ),
          ),
        CustomPaint(
          size: const Size(double.infinity, 190),
          painter: Radar(stats(i), accent),
        ),
        for (int j = 0; j < 6; j++) ...[
          txt(
            '${metrics[j]}  ${stats(i)[j]}    /    ${name(me)}  ${stats(me)[j]}',
          ),
          progress(stats(i)[j]),
        ],
        chart([52, 65, 72, r]),
      ],
      if (tab == 2)
        for (int j = 0; j < 3; j++)
          link('S0${4 - j}   ${team(i + j)}', 'team-${(i + j) % 15}'),
      if (tab == 3)
        for (int j = 30; j < 35; j++) matchTile(j),
      if (tab == 4 && !private(i))
        link('Highlights|لقطات', 'stories', Icons.play_circle),
      if (tab == 5)
        for (int j = 0; j < 20; j++)
          tile(
            '$sp  •  ${['MVP', 'Playmaker', 'Rising Star', 'Champion', 'Team Spirit'][j % 5]}',
            'S0${j ~/ 5 + 1}',
            Icons.emoji_events,
            () => sheet('Achievement|إنجاز', [player(i, true)]),
          ),
      if (tab == 6) ...[
        sub('$n ✓ • ${t('Reliability|الموثوقية')} 98%'),
        for (final report in reports) txt(report),
        sub(
          t(
            'Coach Rami • Improve balance under pressure|المدرب رامي • تحسين التوازن تحت الضغط',
          ),
        ),
        field('issue', 'Dispute rating|اعتراض'),
        btn(
          'Submit dispute|إرسال اعتراض',
          () => reportIssue('$k ${f['issue'] ?? ''}'),
        ),
      ],
    ], root: widget.page == 'profile');
  }
}

class Radar extends CustomPainter {
  final List<int> v;
  final Color color;
  Radar(this.v, this.color);
  @override
  void paint(Canvas c, Size s) {
    for (final scale in [100, 65, 35, 0]) {
      final path = Path();
      for (int j = 0; j < 6; j++) {
        final a = math.pi * j / 3;
        final p =
            s.center(Offset.zero) +
            Offset(math.sin(a), math.cos(a)) *
                ((scale == 0 ? v[j] : scale) * .88);
        if (j == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      c.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: scale == 0 ? .55 : .35)
          ..style = scale == 0 ? PaintingStyle.fill : PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(Radar old) => true;
}

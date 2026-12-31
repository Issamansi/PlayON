part of '../main.dart';

extension Community on Screen {
  void reportIssue(String issue) => update(
    {
      'issues': [issue, ...list('issues')],
    },
    t('Report submitted|تم إرسال البلاغ'),
    'settings',
  );
  void invite(int i, String type) {
    final j = list('invites').length;
    update(
      {
        'invites': [
          ...list('invites'),
          {
            'target': i,
            'kind': type,
            'from': role,
            'source': me,
            'sport': sport,
          },
        ],
        'status$j': 0,
      },
      '${name(i)} • ${t('Invitation sent|تم إرسال الدعوة')}',
      'trials',
    );
  }

  void request(String type) => update(
    {'request$type': true},
    t('Guardian approval requested|طُلبت موافقة ولي الأمر'),
    'guardian',
  );
  Widget post(int i) {
    final custom = i >= 30 ? list('posts')[i - 30] : null;
    final author = custom?['author'] ?? (i == 0 ? 1 : 3 + i);
    final liked = 'liked$i.$me', saved = 'saved$i.$me';
    final comments = list('comments$i');
    if (private(author) || d['blocked$author'] == true) {
      return const SizedBox.shrink();
    }
    return box([
      Row(
        children: [
          face(author),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              onTap: () => open('profile-$author'),
              child: column([
                txt(name(author)),
                sub('${i + 1} h • #PlayON'),
              ], 2),
            ),
          ),
          icon(
            Icons.more_horiz,
            'Report|إبلاغ',
            () => sheet('Safety|الأمان', [
              btn('Report post|إبلاغ', () {
                Navigator.pop(context);
                reportIssue('Post $i');
              }),
              btn('Block|حظر', () {
                Navigator.pop(context);
                update({'blocked$author': true});
              }, false),
            ]),
          ),
        ],
      ),
      txt(
        custom?['body'] ??
            t(
              [
                'Last sprint before the weekend. Who’s in? 🏃|آخر تمرين قبل العطلة. من ينضم؟',
                'A clean sheet under the lights!|شباك نظيفة الليلة!',
                'Open training tomorrow. Bring a teammate.|تدريب مفتوح غداً. أحضر زميلاً.',
                'First verified match ✓|أول مباراة موثقة ✓',
              ][i % 4],
            ),
      ),
      if (custom?['attachment'] == 2)
        player(author, true)
      else if (custom?['attachment'] == 3)
        matchTile(0)
      else if (custom == null || custom['attachment'] == 1)
        photo(i == 0 ? 3 : i % 3, 202),
      flow([
        icon(
          d[liked] == true ? Icons.favorite : Icons.favorite_border,
          'Like|أعجبني',
          () => update({liked: d[liked] != true}),
        ),
        sub('${24 + i + (d[liked] == true ? 1 : 0)}'),
        icon(
          Icons.chat_bubble_outline,
          'Comment|تعليق',
          () => change('show$i', f['show$i'] != true),
        ),
        sub('${comments.length}'),
        icon(
          d[saved] == true ? Icons.bookmark : Icons.bookmark_border,
          'Save|حفظ',
          () => update({saved: d[saved] != true}),
        ),
        icon(Icons.share_outlined, 'Share|مشاركة', () {
          Clipboard.setData(
            ClipboardData(text: 'PlayON • ${name(author)} • #$i'),
          );
          toast(t('Copied|تم النسخ'));
        }),
      ]),
      if (f['show$i'] == true) ...[
        for (final c in comments) sub(c),
        field('comment$i', 'Comment|تعليق'),
        btn('Send|إرسال', () {
          if ((f['comment$i'] ?? '').trim().isNotEmpty) {
            update({
              'comments$i': [...comments, '${name(me)} • ${f['comment$i']}'],
            });
            change('show$i', false);
            change('comment$i', '');
          }
        }),
      ],
    ]);
  }

  Widget community() {
    final i = id;
    final invites = list('invites');
    if (page == 'alerts') {
      return shell('Notifications|الإشعارات', [
        for (final a in list('alerts')) link(a['text'], a['route'], Icons.bolt),
        for (int j = 0; j < 30; j++)
          link(
            t(
              [
                'Keeper needed|نحتاج حارساً',
                'New opportunity|فرصة جديدة',
                'Weekend cup|بطولة العطلة',
                'New message|رسالة جديدة',
                'Assessment day|يوم التقييم',
              ][j % 5],
            ),
            ['match-$j', 'job-$j', 'event-${j % 10}', 'chat-$j', 'match-0'][j %
                5],
            Icons.notifications_none,
            '${j + 1} h',
          ),
      ]);
    }
    if (page == 'trials') {
      return shell('Invitations|الدعوات', [
        if (invites.isEmpty) sub(t('No invitations yet|لا توجد دعوات بعد')),
        for (final (j, v) in invites.indexed)
          if (v['target'] == me ||
              v['from'] == role ||
              role == 10 && private(v['target']))
            box([
              txt('${name(v['target'])}  •  ${t(sports[v['sport']])}'),
              txt(
                t(
                  v['kind'] == 'trial'
                      ? 'Club trial|تجربة نادٍ'
                      : v['kind'] == 'team'
                      ? 'Team invitation|دعوة فريق'
                      : 'Challenge|تحدي',
                ),
              ),
              sub(
                t(
                  [
                    'Pending|معلّقة',
                    'Accepted|مقبولة',
                    'Declined|مرفوضة',
                  ][d['status$j'] ?? 0],
                ),
              ),
              if (d['status$j'] == 0 &&
                  (role == 10 ||
                      !private(v['target']) && (role == 0 || role == 1)))
                flow([
                  for (int a = 1; a <= 2; a++)
                    btn(
                      a == 1 ? 'Accept|قبول' : 'Decline|رفض',
                      () => update(
                        {
                          'status$j': a,
                          if (a == 1 && v['kind'] == 'team')
                            'member${v['target']}': true,
                        },
                        t('Response recorded|تم تسجيل الرد'),
                        'trials',
                      ),
                      a == 1,
                    ),
                ]),
              if (d['status$j'] == 1 && v['kind'] == 'challenge')
                link('Schedule match|جدولة المباراة', 'create'),
            ]),
      ]);
    }
    if (page == 'inbox') {
      return shell('Messages|الرسائل', [
        link('Invitations|الدعوات', 'trials', Icons.mail),
        if (!minor)
          for (int j in {
            ...List.generate(15, (j) => j + 3),
            ...list('threads$me').cast<int>(),
          })
            if (d['blocked$j'] != true)
              link(
                j >= 100 ? 'Group $j' : name(j),
                'chat-$j',
                Icons.forum,
                list('chat$me.$j').lastOrNull ??
                    t('Ready for tomorrow?|جاهز للغد؟'),
              ),
      ]);
    }
    if (page == 'chat') {
      final key = 'chat$me.$i', messages = list(key);
      if (minor || i < 100 && private(i) || d['blocked$i'] == true) {
        return shell('Privacy|الخصوصية', [
          sub(t('Messaging restricted|المراسلة مقيدة')),
        ]);
      }
      return shell(i >= 100 ? 'Group $i' : name(i), [
        box([txt(t('Ready for tomorrow?|جاهز للغد؟'))]),
        for (final msg in messages)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: .8,
              child: box([txt(msg, 15, ink), txt('✓✓', 12, ink)], color: lime),
            ),
          ),
        field('text${messages.length}', 'Message|رسالة'),
        btn('Send|إرسال', () {
          final text = f['text${messages.length}'] ?? '';
          if (text.trim().isNotEmpty) {
            update({
              key: [...messages, text],
              'threads$me': [...list('threads$me'), i],
            });
          }
        }),
        btn('Report|إبلاغ', () => reportIssue('Chat $i'), false),
      ]);
    }
    if (page == 'compose') {
      return shell('New post|منشور جديد', [
        field('body', 'Your update|ما الجديد؟'),
        options('attachment', [
          'Text|نص',
          'Photo|صورة',
          'Card|بطاقة',
          'Match|مباراة',
        ]),
        if (f['attachment'] == 1) photo(2),
        if (f['attachment'] == 2) player(me, true),
        if (f['attachment'] == 3) matchTile(0),
        btn('Publish|نشر', () {
          if (private(me) || minor) {
            toast(t('Private profile|حساب خاص'));
            return;
          }
          if ((f['body'] ?? '').trim().isEmpty) return;
          update({
            'posts': [
              ...list('posts'),
              {...f, 'author': me},
            ],
          });
          go('feed');
        }),
      ]);
    }
    if (page == 'stories') {
      return shell('Highlights|لقطات', [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * .72,
          child: PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: 8,
            itemBuilder: (_, j) => Stack(
              fit: StackFit.expand,
              children: [
                Photo(j),
                const Center(
                  child: Icon(
                    Icons.slow_motion_video,
                    color: Colors.white,
                    size: 56,
                  ),
                ),
                Positioned(
                  left: 16,
                  bottom: 16,
                  child: txt('${name(j + 3)} • DEMO', 18, Colors.white),
                ),
              ],
            ),
          ),
        ),
      ]);
    }
    if (page == 'feed') {
      return shell('Community|المجتمع', [
        link('Stories & highlights|قصص ولقطات', 'stories', Icons.play_circle),
        link('New post|منشور جديد', 'compose', Icons.add),
        options('filter', ['Discover|اكتشف', 'Following|أتابع', 'Saved|محفوظ']),
        for (int j in [
          ...List.generate(
            list('posts').length,
            (j) => 29 + list('posts').length - j,
          ),
          ...List.generate(30, (j) => j),
        ])
          if (f['filter'] == 2
              ? d['saved$j.$me'] == true
              : f['filter'] != 1 ||
                    d['follow$me.${j >= 30
                            ? list('posts')[j - 30]['author']
                            : j == 0
                            ? 1
                            : j + 3}'] ==
                        true)
            post(j),
      ]);
    }
    final group = page == 'jobs' ? i : i ~/ 100;
    final prefix = [
      'Open trial|تجربة مفتوحة',
      'Scholarship|منحة',
      'PlayON Draft',
    ][group % 3];
    final custom = list('jobs$group');
    if (page == 'jobs') {
      return shell(prefix, [
        selectors,
        if ([6, 7].contains(role)) ...[
          field('new', 'Opportunity title|العنوان'),
          btn(
            'Publish|نشر',
            () => update({
              'jobs$group': [...custom, f['new'] ?? t(prefix)],
            }),
          ),
        ],
        for (int j = 0; j < 10 + custom.length; j++)
          link(
            j >= 10 ? custom[j - 10] : '${team(j)} • ${t(prefix)}',
            'job-${group * 100 + j}',
            Icons.verified_outlined,
            '${date(7 + j)} • $sp • 0 JOD',
          ),
      ]);
    }
    final app = 'app$i.$me';
    return shell(prefix, [
      photo(1),
      txt(
        i % 100 >= 10 && i % 100 - 10 < custom.length
            ? custom[i % 100 - 10]
            : team(i % 100),
        22,
      ),
      txt('$sp • $place • ${date(7 + i % 100)} • 0 JOD'),
      sub(
        t(
          group == 2
              ? 'Registration → regional qualifiers → assessments → club trials|تسجيل ← تصفيات محلية ← تقييم ← تجارب الأندية'
              : group == 1
              ? 'Equipment and training grant • Open to all levels|منحة معدات وتدريب • لجميع المستويات'
              : '18–21 • Left side • 15 verified games|١٨–٢١ • الجهة اليسرى • ١٥ مباراة موثقة',
        ),
      ),
      player(me, true),
      check('attachment', 'Attach highlights|إرفاق اللقطات'),
      toggle('saveJob$i.$me', 'Save|حفظ'),
      btn(d[app] == null ? 'Apply with sports CV|تقديم السيرة' : t(d[app]), () {
        if (d[app] != null) {
          open('trials');
          return;
        }
        update(
          {
            app: 'Submitted|تم التقديم',
            'apps': [...list('apps'), app],
          },
          t('Application submitted|تم التقديم'),
          'job-$i',
        );
      }),
    ]);
  }
}

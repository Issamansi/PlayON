part of '../main.dart';

extension Access on Screen {
  Widget welcome() {
    final j = f['slide'] ?? 0;
    return shell('', [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: .7, end: 1),
        duration: const Duration(milliseconds: 650),
        builder: (_, v, child) => Opacity(
          opacity: v,
          child: Transform.scale(scale: v, child: child),
        ),
        child: photo([1, 0, 3][j], 300),
      ),
      txt(
        t(
          [
            'Play. Prove. Get Discovered.|العب. أثبت نفسك. انطلق.',
            'Your verified sports passport|جوازك الرياضي الموثق',
            'Meet your next team|اكتشف فريقك القادم',
          ][j],
        ),
        31,
      ),
      options('slide', ['01', '02', '03']),
      btn('Create account|حساب جديد', () => open('register')),
      btn('Sign in|دخول', () => open('auth'), false),
      btn('Investor demo|تجربة المستثمر', () {
        update({'signed': true});
        go('demo');
      }, false),
      toggle('arabic', 'العربية'),
    ]);
  }

  Widget access() {
    final i = id;
    void reset() {
      ref.read(session.notifier).reset();
      go('home');
    }

    if (page == 'settings') {
      return shell('Settings|الإعدادات', [
        link('Edit profile|تعديل الملف', 'edit-$me'),
        selectors,
        toggle('arabic', 'العربية'),
        toggle('light', 'Light theme|الوضع الفاتح'),
        toggle('private$me', 'Private profile|حساب خاص'),
        toggle('silent', 'Mute alerts|كتم الإشعارات'),
        toggle('linked', 'Google • Demo'),
        link('Demo mode|التجربة', 'demo'),
        link('Pro & billing|الاشتراك والفواتير', 'pro'),
        link('Bookings|الحجوزات', 'bookings'),
        link('Change password|تغيير كلمة السر', 'reset'),
        for (int j = 0; j <= 50; j++)
          if (d['blocked$j'] == true) toggle('blocked$j', name(j)),
        title('Help|المساعدة'),
        sub(
          t(
            'How do I get rated? Complete five verified observations for a free rating. Demo only. Use fictional information.|للتصنيف المجاني أكمل خمس ملاحظات موثقة. استخدم بيانات خيالية فقط.',
          ),
        ),
        field('help', 'Report a problem|الإبلاغ عن مشكلة'),
        btn(
          'Contact support|تواصل مع الدعم',
          () => reportIssue(f['help'] ?? 'Help'),
          false,
        ),
        btn('Sign out|خروج', () {
          update({'signed': false});
          go('welcome');
        }),
        for (final a in [
          'Reset demo data|إعادة ضبط التجربة',
          'Delete demo account|حذف الحساب التجريبي',
        ])
          btn(
            a,
            () => confirm(
              'Reset all local demo data?|إعادة ضبط جميع البيانات؟',
              reset,
            ),
            false,
          ),
      ]);
    }
    if (page == 'auth' || page == 'register') {
      final reg = page == 'register';
      void enter() {
        if (reg) {
          go('edit-50');
        } else {
          update({'signed': true});
          go('home');
        }
      }

      return shell(reg ? 'Register|التسجيل' : 'Sign in|دخول', [
        sub(
          t(
            'Simulation • Use fictional details only|محاكاة • بيانات خيالية فقط',
          ),
        ),
        options('method', ['Email|بريد', 'Phone|هاتف']),
        field('login', f['method'] == 1 ? '+962' : 'Email|البريد'),
        if (f['method'] != 1) field('pass', 'Password|كلمة المرور', '', true),
        btn('Continue|متابعة', () {
          if ((f['login'] ?? '').trim().isEmpty) {
            toast(t('Enter contact|أدخل بيانات الاتصال'));
            return;
          }
          if (f['method'] == 1 || reg) {
            open('otp-${reg ? 1 : 0}');
          } else {
            enter();
          }
        }),
        for (final a in ['Google', 'Apple']) btn('$a • Demo', enter, false),
        link('Forgot password|نسيت كلمة المرور', 'reset'),
      ]);
    }
    if (page == 'reset' || page == 'otp') {
      return shell('Verify|تحقق', [
        sub('Demo OTP • 123456'),
        field('code', 'OTP'),
        if (page == 'reset')
          field('pass', 'New password|كلمة مرور جديدة', '', true),
        btn('Verify|تحقق', () {
          if (f['code'] != '123456') {
            toast(t('Use 123456|أدخل 123456'));
            return;
          }
          if (i == 1) {
            go('edit-50');
          } else {
            update({'signed': true});
            go('home');
          }
        }),
      ]);
    }
    final s = f['s'] ?? sport;
    final year = int.tryParse(f['year'] ?? d['year$i'] ?? '2003') ?? 2003;
    final child = DateTime.now().year - year < 18 || i == 2;
    final disciplines = rules[s].$1.split(' ');
    return shell('Athlete setup|إعداد اللاعب', [
      sub(
        t(
          'Local simulation • Use fictional details|محاكاة محلية • بيانات خيالية',
        ),
      ),
      options('role', roles, role),
      field('name', 'Full name|الاسم', name(i)),
      field('year', 'Birth year|سنة الميلاد', d['year$i'] ?? '2003'),
      options('gender', ['Male|ذكر', 'Female|أنثى', 'Private|خاص']),
      title('Jordan|الأردن'),
      options('city', towns, city),
      field('area', 'Area|المنطقة'),
      title('Primary sport|الرياضة الأساسية'),
      options('s', sports, sport, (j) {
        change('s', j);
        change('pos', 0);
      }),
      options('pos', disciplines),
      options('level', [
        'Beginner|مبتدئ',
        'Intermediate|متوسط',
        'Advanced|متقدم',
      ]),
      options('foot', ['Right|يمين', 'Left|يسار']),
      field('height', 'cm', d['height$i']?.toString() ?? '178'),
      field('weight', 'kg', d['weight$i']?.toString() ?? '72'),
      field('bio', 'Bio|نبذة', d['bio$i'] ?? ''),
      field('time', 'Availability|التوفر'),
      title('Goals|الأهداف'),
      for (final g in [
        'Fun|المرح',
        'Improve|التطور',
        'Find a team|فريق',
        'Go pro|الاحتراف',
        'Scouting|الاكتشاف',
        'Tournaments|بطولات',
        'Meet players|تعارف',
        'Fitness|اللياقة',
      ])
        check(g, g),
      options('picture', ['Portrait 1|صورة ١', 'Portrait 2|صورة ٢']),
      photo(f['picture'] == 1 ? 3 : 0),
      check('verified', 'Mock identity check|توثيق تجريبي'),
      if (child)
        check('consent', 'Guardian approval • Demo|موافقة ولي الأمر التجريبية'),
      check(
        'terms',
        'Accept demo terms & local storage|أوافق على شروط التجربة والتخزين المحلي',
      ),
      btn('Reveal card|عرض البطاقة', () {
        if (f['terms'] != true ||
            child && f['consent'] != true ||
            (f['name'] ?? name(i)).trim().isEmpty) {
          toast(t('Check name & consent|تحقق من الاسم والموافقة'));
          return;
        }
        update({
          'me': i,
          'signed': true,
          'role': f['role'] ?? role,
          'sport': s,
          'city': f['city'] ?? city,
          'details$i': {...f},
          'minor$i': child,
          'name$i': f['name'] ?? name(i),
          'year$i': '$year',
          'pos$i.$s': disciplines[f['pos'] ?? 0],
          'picture$i': f['picture'] == 1 ? 3 : 0,
          'foot$i': t(f['foot'] == 1 ? 'Left|يسار' : 'Right|يمين'),
          for (final k in ['height', 'weight', 'bio'])
            if (f[k] != null) '$k$i': f[k],
        });
        go('card-$i');
      }),
    ]);
  }
}

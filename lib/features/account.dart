part of '../main.dart';

extension Translate on BuildContext {
  String tr(String en, String ar) =>
      Localizations.localeOf(this).languageCode == 'ar' ? ar : en;
  void notice(String value) => ScaffoldMessenger.of(this)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(value), duration: const Duration(seconds: 2)),
    );
}

class AccountRoot extends ConsumerStatefulWidget {
  const AccountRoot({super.key});
  @override
  ConsumerState<AccountRoot> createState() => _RootState();
}

class _RootState extends ConsumerState<AccountRoot> {
  late Future<void> connection = connectFirebase();
  Stream<User?>? users;
  bool demo = false;
  String? navigationOwner;
  GlobalKey<NavigatorState> navigation = GlobalKey<NavigatorState>();
  void showDemo() {
    ref.read(session.notifier).put({'signed': true});
    setState(() => demo = true);
  }

  void retry() => setState(() {
    users = null;
    connection = connectFirebase();
  });
  @override
  Widget build(BuildContext context) {
    if (demo) return PlayOn(onExit: () => setState(() => demo = false));
    final prefs = ref.watch(session);
    Widget app(String key, Widget child) {
      if (navigationOwner != key) {
        navigationOwner = key;
        navigation = GlobalKey<NavigatorState>();
      }
      return MaterialApp(
        navigatorKey: navigation,
        title: 'PlayON',
        debugShowCheckedModeBanner: false,
        theme: playTheme(prefs['light'] != true),
        locale: Locale(prefs['arabic'] == true ? 'ar' : 'en'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (_, navigator) => FocusTraversalGroup(
          policy: WidgetOrderTraversalPolicy(),
          child: navigator!,
        ),
        home: child,
      );
    }

    Widget loading() => app(
      'loading',
      const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
    Widget failure() => app(
      'error',
      Builder(
        builder: (c) => CoursePage(
          title: 'PlayON',
          children: [
            Text(
              c.tr(
                'Could not start Firebase. Check your connection and configuration.',
                'تعذر تشغيل Firebase. تحقق من الاتصال والإعدادات.',
              ),
            ),
            ElevatedButton(
              onPressed: retry,
              child: Text(c.tr('Retry', 'إعادة المحاولة')),
            ),
            TextButton(
              onPressed: showDemo,
              child: Text(c.tr('Open local demo', 'العرض المحلي')),
            ),
          ],
        ),
      ),
    );
    return FutureBuilder<void>(
      future: connection,
      builder: (_, init) {
        if (init.hasError) return failure();
        if (init.connectionState != ConnectionState.done) return loading();
        users ??= FirebaseAuth.instance.authStateChanges();
        return StreamBuilder<User?>(
          stream: users,
          builder: (_, auth) {
            if (auth.hasError) return failure();
            if (auth.connectionState == ConnectionState.waiting) {
              return loading();
            }
            final user = auth.data;
            if (user == null) return app('guest', SignIn(onDemo: showDemo));
            // A new Navigator per UID discards open dialogs and private routes at logout.
            return app(
              'user:${user.uid}',
              DiaryHome(
                diary: FirestoreDiary(user),
                email: user.email ?? '',
                onDemo: showDemo,
                onLogout: FirebaseAuth.instance.signOut,
              ),
            );
          },
        );
      },
    );
  }
}

class CoursePage extends ConsumerWidget {
  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  const CoursePage({
    required this.title,
    required this.children,
    this.actions = const [],
    super.key,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(session);
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          ...actions,
          IconButton(
            tooltip: context.tr('Language', 'اللغة'),
            onPressed: () => ref.read(session.notifier).put({
              'arabic': prefs['arabic'] != true,
            }),
            icon: const Icon(Icons.translate),
          ),
          IconButton(
            tooltip: context.tr('Theme', 'المظهر'),
            onPressed: () => ref.read(session.notifier).put({
              'light': prefs['light'] != true,
            }),
            icon: Icon(
              prefs['light'] == true
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView.separated(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
              itemCount: children.length,
              itemBuilder: (_, i) => children[i],
              separatorBuilder: (_, _) => const SizedBox(height: 14),
            ),
          ),
        ),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  const ActionButton(this.text, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      backgroundColor: lime,
      foregroundColor: ink,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    child: onTap == null
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(text),
  );
}

String serviceError(BuildContext context, Object error) {
  final t = context.tr;
  final code = error is FirebaseAuthException
      ? error.code
      : error is FirebaseException
      ? error.code
      : '';
  return switch (code) {
    'email-already-in-use' => t(
      'This email is already registered.',
      'هذا البريد مسجل مسبقًا.',
    ),
    'invalid-email' => t('Enter a valid email.', 'أدخل بريدًا صحيحًا.'),
    'weak-password' => t('Choose a stronger password.', 'اختر كلمة مرور أقوى.'),
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-login-credentials' => t(
      'Check your email and password.',
      'تحقق من البريد وكلمة المرور.',
    ),
    'too-many-requests' => t('Please try again later.', 'حاول لاحقًا.'),
    'permission-denied' => t(
      'Access denied. Check your account and rules.',
      'لا تملك صلاحية الوصول. تحقق من الحساب والقواعد.',
    ),
    'not-found' => t(
      'The session no longer exists.',
      'لم يعد التدريب موجودًا.',
    ),
    _ =>
      emulated
          ? t(
              'Check the Firebase emulators and retry.',
              'تحقق من تشغيل محاكيات Firebase وأعد المحاولة.',
            )
          : t(
              'Could not complete the request. Check your connection.',
              'تعذرت العملية، تحقق من الاتصال.',
            ),
  };
}

enum AuthMode { login, register, recovery }

class SignIn extends StatefulWidget {
  final VoidCallback onDemo;
  final AuthMode mode;
  const SignIn({required this.onDemo, this.mode = AuthMode.login, super.key});
  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false, hidden = true;
  String? problem;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void next(AuthMode mode) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SignIn(mode: mode, onDemo: widget.onDemo),
    ),
  );
  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      busy = true;
      problem = null;
    });
    final address = email.text.trim();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      final auth = FirebaseAuth.instance;
      switch (widget.mode) {
        case AuthMode.login:
          await auth.signInWithEmailAndPassword(
            email: address,
            password: password.text,
          );
        case AuthMode.register:
          await auth.createUserWithEmailAndPassword(
            email: address,
            password: password.text,
          );
        case AuthMode.recovery:
          await auth.sendPasswordResetEmail(email: address);
          if (mounted) {
            context.notice(
              context.tr(
                'Reset requested. Check your inbox.',
                'تم طلب إعادة التعيين. تحقق من بريدك.',
              ),
            );
            Navigator.pop(context);
          }
      }
    } catch (e) {
      if (mounted) setState(() => problem = serviceError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr,
        reg = widget.mode == AuthMode.register,
        recover = widget.mode == AuthMode.recovery;
    if (busy) {
      return CoursePage(
        title: 'PlayON',
        children: [
          const LinearProgressIndicator(),
          Text(t('Connecting…', 'جارٍ الاتصال…')),
        ],
      );
    }
    final action = reg
        ? t('Create account', 'إنشاء حساب')
        : recover
        ? t('Send reset link', 'إرسال رابط التعيين')
        : t('Sign in', 'تسجيل الدخول');
    return CoursePage(
      title: 'PlayON',
      children: [
        if (!reg && !recover)
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 184,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const Photo(1),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 18,
                    bottom: 16,
                    end: 12,
                    child: Text(
                      t('Your training diary', 'سجلّ تدريباتك'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontSize: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (emulated)
          Text(
            t(
              'Firebase Emulator Suite  •  Use test credentials only',
              'محاكيات Firebase  •  استخدم بيانات تجريبية فقط',
            ),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 13,
            ),
          ),
        if (reg || recover)
          Text(action, style: Theme.of(context).textTheme.headlineSmall),
        Form(
          key: form,
          child: Column(
            spacing: 14,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('email'),
                controller: email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: t('Email', 'البريد الإلكتروني'),
                  prefixIcon: const Icon(Icons.alternate_email),
                ),
                validator: (v) =>
                    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
                    ? null
                    : t('Enter a valid email', 'أدخل بريدًا صحيحًا'),
              ),
              if (!recover)
                TextFormField(
                  key: const Key('password'),
                  controller: password,
                  obscureText: hidden,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: t('Password', 'كلمة المرور'),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: t('Show or hide password', 'إظهار أو إخفاء'),
                      onPressed: () => setState(() => hidden = !hidden),
                      icon: Icon(
                        hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) => v!.length < (reg ? 8 : 1)
                      ? (reg
                            ? t(
                                'Use at least 8 characters',
                                'استخدم ٨ أحرف على الأقل',
                              )
                            : t('Enter password', 'أدخل كلمة المرور'))
                      : null,
                ),
              if (reg)
                TextFormField(
                  key: const Key('confirm'),
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: t('Confirm password', 'تأكيد كلمة المرور'),
                  ),
                  validator: (v) => v != password.text
                      ? t(
                          'Passwords do not match',
                          'كلمتا المرور غير متطابقتين',
                        )
                      : null,
                ),
              if (problem != null)
                Text(
                  problem!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ActionButton(action, busy ? null : submit),
            ],
          ),
        ),
        if (!reg && !recover) ...[
          OutlinedButton(
            onPressed: busy ? null : () => next(AuthMode.register),
            child: Text(t('Create account', 'إنشاء حساب')),
          ),
          TextButton(
            onPressed: busy ? null : () => next(AuthMode.recovery),
            child: Text(t('Forgot password?', 'نسيت كلمة المرور؟')),
          ),
          const Divider(),
          TextButton.icon(
            onPressed: busy ? null : widget.onDemo,
            icon: const Icon(Icons.sports_soccer),
            label: Text(
              t('Explore the local sports demo', 'استكشف العرض الرياضي المحلي'),
            ),
          ),
        ],
      ],
    );
  }
}

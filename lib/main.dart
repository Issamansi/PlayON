import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'data/training.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';
part 'data/local.dart';
part 'design.dart';
part 'features/account.dart';
part 'features/diary.dart';
part 'features/home.dart';
part 'features/identity.dart';
part 'features/competition.dart';
part 'features/community.dart';
part 'features/management.dart';
part 'features/access.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  repository = Local(await SharedPreferences.getInstance());
  // The Firebase web emulator places a fixed warning over the bottom edge.
  runApp(
    const ProviderScope(
      child: Padding(
        padding: EdgeInsets.only(bottom: kIsWeb && emulated ? 38 : 0),
        child: AccountRoot(),
      ),
    ),
  );
}

final router = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/home'),
    GoRoute(
      path: '/:page',
      builder: (context, state) => Hub(
        page: state.pathParameters['page']!,
        key: ValueKey(state.uri.toString()),
      ),
    ),
  ],
);

class PlayOn extends ConsumerWidget {
  final VoidCallback? onExit;
  const PlayOn({super.key, this.onExit});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(session);
    final dark = data['light'] != true;
    return MaterialApp.router(
      title: 'PlayON',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      builder: (context, child) => onExit == null
          ? child!
          : Column(
              children: [
                Material(
                  color: ink,
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            data['arabic'] == true ? 'عرض محلي' : 'Local demo',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        TextButton(
                          onPressed: onExit,
                          child: Text(
                            data['arabic'] == true
                                ? 'العودة إلى السجل'
                                : 'Back to training',
                            style: const TextStyle(color: lime),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: child!,
                  ),
                ),
              ],
            ),
      locale: Locale(data['arabic'] == true ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: playTheme(dark),
    );
  }
}

class Hub extends ConsumerStatefulWidget {
  final String page;
  const Hub({super.key, required this.page});
  @override
  ConsumerState<Hub> createState() => Screen();
}

class Screen extends ConsumerState<Hub> {
  final Data f = {};
  late Data d;
  String get page => widget.page.split('-').first;
  int get id => int.tryParse(widget.page.split('-').last) ?? 0;
  int get me => d['me'] ?? 0;
  int get role => d['role'] ?? 0;
  int get sport => d['sport'] ?? 0;
  int get city => d['city'] ?? 0;
  bool get minor => me == 2 || d['minor$me'] == true;
  String get sp => t(sports[sport]);
  String get place => t(towns[city]);
  String t(String value) =>
      d['arabic'] == true ? value.split('|').last : value.split('|').first;
  String name(int i) => d['name$i'] ?? t(athlete(i));
  String keyFor(int i) => '$i.$sport';
  List list(String k) => d[k] ?? [];
  void update(Data changes, [String? msg, String route = 'home']) {
    ref.read(session.notifier).put(changes, msg, route);
    if (msg != null) toast(msg);
  }

  void toast(String value) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(value), duration: const Duration(seconds: 2)),
      );
  }

  void change(String k, dynamic v) => setState(() => f[k] = v);
  void open(String route) => context.push('/$route');
  void go(String route) => context.go('/$route');
  void back() => context.canPop() ? context.pop() : go('home');
  @override
  Widget build(BuildContext context) {
    d = ref.watch(session);
    if (d['signed'] == false &&
        ![
          'welcome',
          'auth',
          'register',
          'otp',
          'reset',
          'edit',
        ].contains(page)) {
      return welcome();
    }
    return switch (page) {
      'home' => home(),
      'explore' || 'cup' || 'demo' => directory(),
      'profile' ||
      'card' ||
      'evaluate' ||
      'rank' ||
      'talent' ||
      'cv' => identity(),
      'matches' ||
      'match' ||
      'live' ||
      'create' ||
      'mine' ||
      'events' ||
      'event' => competition(),
      'feed' ||
      'compose' ||
      'alerts' ||
      'chat' ||
      'inbox' ||
      'trials' ||
      'jobs' ||
      'job' ||
      'stories' => community(),
      'welcome' => welcome(),
      'auth' ||
      'edit' ||
      'register' ||
      'otp' ||
      'reset' ||
      'settings' => access(),
      _ => management(),
    };
  }
}

ThemeData playTheme(bool dark) => ThemeData(
  useMaterial3: true,
  brightness: dark ? Brightness.dark : Brightness.light,
  scaffoldBackgroundColor: dark ? ink : const Color(0xfff3f5f8),
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: lime,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: dark ? lime : const Color(0xff446000),
        surface: dark ? const Color(0xff161c24) : Colors.white,
      ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  ),
);

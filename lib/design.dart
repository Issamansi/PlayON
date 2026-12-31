part of 'main.dart';

const lime = Color(0xffc6ff00), ink = Color(0xff0b0f14);
const nav = ['home', 'explore', 'create', 'cup', 'profile'];
const icons = [
  Icons.home_rounded,
  Icons.explore_outlined,
  Icons.add,
  Icons.emoji_events_outlined,
  Icons.person_outline_rounded,
];
const labels = [
  'Home|الرئيسية',
  'Explore|استكشف',
  'Play|العب',
  'Compete|نافس',
  'Profile|حسابي',
];

class Photo extends StatelessWidget {
  final int n;
  const Photo(this.n, {super.key});
  @override
  Widget build(BuildContext context) => ClipRect(
    child: FittedBox(
      fit: BoxFit.cover,
      child: SizedBox.square(
        dimension: 500,
        child: OverflowBox(
          maxWidth: 1010,
          maxHeight: 1010,
          alignment: [
            Alignment.topLeft,
            Alignment.topRight,
            Alignment.bottomLeft,
            Alignment.bottomRight,
          ][n % 4],
          child: Image.asset(
            'assets/sports.png',
            width: 1010,
            height: 1010,
            errorBuilder: (_, _, _) => const ColoredBox(color: ink),
          ),
        ),
      ),
    ),
  );
}

extension Design on Screen {
  Color get accent => Theme.of(context).colorScheme.primary;
  Color get surface => Theme.of(context).colorScheme.surface;
  Color get muted =>
      d['light'] == true ? const Color(0xff586678) : const Color(0xffa0afbf);
  Widget txt(
    String text, [
    double size = 15,
    Color? color,
    FontWeight weight = FontWeight.w600,
  ]) => Text(
    text,
    style: TextStyle(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: 1.32,
      letterSpacing: size > 20 ? -.7 : 0,
    ),
  );
  Widget sub(String s) => txt(s, 13, muted, FontWeight.w500);
  Widget brand() => Directionality(
    textDirection: TextDirection.ltr,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform(
          transform: Matrix4.skewX(-.21),
          child: Icon(Icons.double_arrow_rounded, color: accent, size: 32),
        ),
        Text.rich(
          TextSpan(
            text: 'Play',
            children: [
              TextSpan(
                text: 'ON',
                style: TextStyle(color: accent),
              ),
            ],
          ),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            fontSize: 25,
            letterSpacing: -1.4,
          ),
        ),
      ],
    ),
  );
  Widget column(List<Widget> items, [double gap = 10]) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: gap,
    children: items,
  );
  Widget flow(List<Widget> items) => Wrap(
    spacing: 8,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: items,
  );
  Widget box(
    List<Widget> children, {
    VoidCallback? tap,
    Color? color,
    double pad = 16,
  }) => Material(
    clipBehavior: Clip.antiAlias,
    color: color ?? surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: muted.withValues(alpha: .13)),
    ),
    child: InkWell(
      onTap: tap,
      child: Padding(padding: EdgeInsets.all(pad), child: column(children)),
    ),
  );
  Widget btn(
    String label,
    VoidCallback action, [
    bool primary = true,
  ]) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
      backgroundColor: primary ? lime : muted.withValues(alpha: .14),
      foregroundColor: primary ? ink : accent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    onPressed: action,
    child: Text(t(label), style: const TextStyle(fontWeight: FontWeight.w800)),
  );
  Widget icon(IconData i, String hint, VoidCallback fn) =>
      IconButton(tooltip: t(hint), icon: Icon(i), onPressed: fn);
  Widget title(String s, [String? route]) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Expanded(child: txt(t(s), 20, null, FontWeight.w800)),
        if (route != null)
          TextButton(
            onPressed: () => open(route),
            child: Text(t('See all|عرض الكل')),
          ),
      ],
    ),
  );
  Widget tile(
    String label,
    String detail,
    IconData symbol,
    VoidCallback action, {
    Widget? lead,
    Widget? end,
  }) => box(
    [
      Row(
        children: [
          lead ??
              CircleAvatar(
                backgroundColor: accent.withValues(alpha: .1),
                foregroundColor: accent,
                child: Icon(symbol, size: 21),
              ),
          const SizedBox(width: 12),
          Expanded(
            child: column([
              txt(t(label)),
              if (detail.isNotEmpty) sub(t(detail)),
            ], 3),
          ),
          end ?? Icon(Icons.chevron_right_rounded, color: muted),
        ],
      ),
    ],
    pad: 14,
    tap: action,
  );
  Widget link(
    String label,
    String route, [
    IconData symbol = Icons.arrow_outward,
    String detail = '',
  ]) => tile(label, detail, symbol, () => open(route));
  Widget field(
    String k,
    String label, [
    String init = '',
    bool secret = false,
  ]) => TextFormField(
    key: ValueKey(k),
    initialValue: f[k] ?? init,
    obscureText: secret,
    decoration: InputDecoration(labelText: t(label)),
    onChanged: (v) => change(k, v),
  );
  Widget options(
    String k,
    List<String> values, [
    int start = 0,
    void Function(int)? fn,
  ]) => flow([
    for (int i = 0; i < values.length; i++)
      ChoiceChip(
        showCheckmark: false,
        selectedColor: lime,
        labelStyle: TextStyle(color: (f[k] ?? start) == i ? ink : null),
        label: Text(t(values[i])),
        selected: (f[k] ?? start) == i,
        onSelected: (_) => fn == null ? change(k, i) : fn(i),
      ),
  ]);
  Widget check(String k, String label) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    value: f[k] == true,
    title: txt(t(label)),
    onChanged: (v) => change(k, v),
  );
  Widget toggle(String k, String label) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    value: d[k] == true,
    title: txt(t(label)),
    onChanged: (v) => update({k: v}),
  );
  Widget progress(int n, [Color? color]) => TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 550),
    tween: Tween(begin: 0, end: n / 100),
    builder: (_, v, _) => LinearProgressIndicator(
      value: v,
      color: color ?? accent,
      minHeight: 6,
      borderRadius: BorderRadius.circular(8),
      backgroundColor: muted.withValues(alpha: .18),
    ),
  );
  Widget photo(int i, [double h = 180]) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(height: h, child: Photo(i)),
  );
  Widget face(int i) => ClipOval(
    child: SizedBox.square(
      dimension: 46,
      child: i == 0 || i == 1
          ? Photo(i == 0 ? 0 : 3)
          : ColoredBox(
              color: Colors.blueGrey.shade700,
              child: Center(
                child: txt(name(i).characters.first, 18, Colors.white),
              ),
            ),
    ),
  );
  Widget chart(List<int> values) => SizedBox(
    height: 120,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (int i = 0; i < values.length; i++)
          Expanded(
            child: InkWell(
              onTap: () => change('bar', i),
              child: column([
                Center(child: sub('${values[i]}')),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: values[i] * .8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: (f['bar'] ?? values.length - 1) == i
                        ? accent
                        : muted.withValues(alpha: .3),
                  ),
                ),
              ]),
            ),
          ),
      ],
    ),
  );
  void sheet(String header, List<Widget> items) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      child: column([title(header), ...items]),
    ),
  );
  void pick(String key, String header, List<String> values) => sheet(header, [
    for (int i = 0; i < values.length; i++)
      tile(
        values[i],
        '',
        i == d[key] ? Icons.check_circle : Icons.circle_outlined,
        () {
          Navigator.pop(context);
          update({key: i});
        },
      ),
  ]);
  void confirm(String label, VoidCallback action) => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(t(label)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(t('Back|رجوع')),
        ),
        btn('Confirm|تأكيد', () {
          Navigator.pop(c);
          action();
        }),
      ],
    ),
  );
  Widget shell(String label, List<Widget> children, {bool root = false}) {
    final wide = MediaQuery.sizeOf(context).width >= 960;
    Widget item(int i) => InkWell(
      onTap: () => i == 2 ? actions() : go(nav[i]),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (i == 2)
              const CircleAvatar(
                radius: 25,
                backgroundColor: lime,
                child: Icon(Icons.add_rounded, size: 32, color: ink),
              )
            else ...[
              Icon(icons[i], color: page == nav[i] ? accent : muted, size: 25),
              txt(t(labels[i]), 11, page == nav[i] ? accent : muted),
            ],
          ],
        ),
      ),
    );
    return Scaffold(
      bottomNavigationBar: root && !wide
          ? Material(
              color: surface,
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    for (int i = 0; i < 5; i++) Expanded(child: item(i)),
                  ],
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              SizedBox(
                width: 138,
                child: Material(
                  color: surface,
                  child: ListView(
                    children: [
                      const SizedBox(height: 24),
                      FittedBox(fit: BoxFit.scaleDown, child: brand()),
                      const SizedBox(height: 32),
                      for (int i = 0; i < 5; i++) item(i),
                      icon(
                        Icons.tune,
                        'Settings|إعدادات',
                        () => open('settings'),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: role == 11 ? 1120 : 820,
                  ),
                  child: column([
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          if (!root) icon(Icons.arrow_back, 'Back|رجوع', back),
                          Expanded(
                            child: label.isEmpty
                                ? FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: brand(),
                                  )
                                : txt(t(label), 20),
                          ),
                          if (root) ...[
                            icon(
                              Icons.swap_horiz_rounded,
                              'Demo|تجربة',
                              () => open('demo'),
                            ),
                            icon(
                              Icons.chat_bubble_outline_rounded,
                              'Inbox|البريد',
                              () => open('inbox'),
                            ),
                            IconButton(
                              tooltip: t('Alerts|الإشعارات'),
                              onPressed: () {
                                update({'read': true});
                                open('alerts');
                              },
                              icon: Badge(
                                isLabelVisible: d['read'] != true,
                                backgroundColor: accent,
                                child: const Icon(
                                  Icons.notifications_none_rounded,
                                ),
                              ),
                            ),
                          ],
                          if (!root)
                            icon(
                              Icons.home_outlined,
                              'Home|الرئيسية',
                              () => go('home'),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 36),
                        itemCount: children.length,
                        itemBuilder: (_, i) => children[i],
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                      ),
                    ),
                  ], 0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

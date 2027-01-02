part of '../main.dart';

class DiaryHome extends StatefulWidget {
  final Diary diary;
  final String email;
  final VoidCallback onDemo;
  final Future<void> Function() onLogout;
  const DiaryHome({
    super.key,
    required this.diary,
    required this.email,
    required this.onDemo,
    required this.onLogout,
  });
  @override
  State<DiaryHome> createState() => _DiaryState();
}

class _DiaryState extends State<DiaryHome> {
  late Stream<List<Training>> stream = widget.diary.watch();
  int filter = 0;
  String search = '';
  void edit([Training? item]) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SessionEditor(diary: widget.diary, item: item),
    ),
  );
  Future<void> remove(Training item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('Delete session?', 'حذف التدريب؟')),
        content: Text(item.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(c.tr('Cancel', 'إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.tr('Delete', 'حذف')),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await widget.diary.remove(item.id!);
      if (mounted) {
        context.notice(context.tr('Session deleted', 'تم حذف التدريب'));
      }
    } catch (e) {
      if (mounted) context.notice(serviceError(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context);
    return StreamBuilder<List<Training>>(
      stream: stream,
      builder: (c, snapshot) {
        final all = snapshot.data ?? [];
        final completed = all.where((a) => a.done);
        final minutes = completed.fold<int>(0, (n, a) => n + a.minutes);
        final shown = all.where(
          (a) =>
              (filter == 0 || a.done == (filter == 2)) &&
              '${a.title} ${sports[a.sport]} ${a.notes}'.toLowerCase().contains(
                search,
              ),
        );
        return CoursePage(
          title: 'PlayON',
          actions: [
            IconButton(
              tooltip: t('My account', 'حسابي'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AccountSettings(
                    email: widget.email,
                    onDemo: widget.onDemo,
                    onLogout: widget.onLogout,
                  ),
                ),
              ),
              icon: const Icon(Icons.account_circle_outlined),
            ),
          ],
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  const Positioned.fill(child: Photo(2)),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black38, Colors.black],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t('Training diary', 'سجلّ التدريب'),
                          style: const TextStyle(
                            fontSize: 26,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          '$minutes ${t('min', 'دقيقة')}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 32,
                            color: lime,
                          ),
                        ),
                        Text(
                          '${completed.length} / ${all.length}  ${t('sessions completed', 'تدريبات مكتملة')}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: all.isEmpty
                              ? 0
                              : completed.length / all.length,
                          color: lime,
                          backgroundColor: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (emulated)
              Text(
                t(
                  'Local Firebase • Test data',
                  'Firebase محلي • بيانات تجريبية',
                ),
                style: theme.textTheme.labelMedium,
              ),
            ActionButton(t('Add session', 'إضافة تدريب'), () => edit()),
            TextField(
              key: const Key('search'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: t(
                  'Search by sport or title',
                  'ابحث بالرياضة أو العنوان',
                ),
              ),
              onChanged: (value) =>
                  setState(() => search = value.trim().toLowerCase()),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final (index, label) in [
                  t('All', 'الكل'),
                  t('Planned', 'مخطط'),
                  t('Done', 'مكتمل'),
                ].indexed)
                  ChoiceChip(
                    label: Text(label),
                    selected: filter == index,
                    onSelected: (_) => setState(() => filter = index),
                  ),
              ],
            ),
            if (snapshot.hasError) ...[
              Text(serviceError(context, snapshot.error!)),
              OutlinedButton(
                onPressed: () => setState(() => stream = widget.diary.watch()),
                child: Text(t('Retry', 'إعادة المحاولة')),
              ),
            ] else if (!snapshot.hasData)
              const LinearProgressIndicator()
            else if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  all.isEmpty
                      ? t(
                          'Plan your first session to start tracking progress.',
                          'أضف تدريبك الأول لمتابعة تقدّمك.',
                        )
                      : t('No matching sessions.', 'لا توجد تدريبات مطابقة.'),
                  textAlign: TextAlign.center,
                ),
              )
            else
              for (final item in shown)
                Card(
                  key: ValueKey(item.id),
                  color: theme.colorScheme.surface,
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              item.done
                                  ? Icons.check_circle_rounded
                                  : Icons.schedule,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${t(sports[item.sport].split('|').first, sports[item.sport].split('|').last)}   •   ${item.minutes} ${t('min', 'دقيقة')}   •   ${MaterialLocalizations.of(context).formatMediumDate(item.date)}',
                        ),
                        if (item.notes.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(item.notes),
                          ),
                        Wrap(
                          alignment: WrapAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => edit(item),
                              icon: const Icon(Icons.edit_outlined),
                              label: Text(t('Edit', 'تعديل')),
                            ),
                            IconButton(
                              tooltip: t('Delete session', 'حذف التدريب'),
                              onPressed: () => remove(item),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class SessionEditor extends StatefulWidget {
  final Diary diary;
  final Training? item;
  const SessionEditor({required this.diary, this.item, super.key});
  @override
  State<SessionEditor> createState() => _EditorState();
}

class _EditorState extends State<SessionEditor> {
  final form = GlobalKey<FormState>();
  late int sport = widget.item?.sport ?? 0;
  late bool done = widget.item?.done ?? false;
  late DateTime date = widget.item?.date ?? DateTime.now();
  bool busy = false;
  String title = '', notes = '';
  int minutes = 0;
  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    form.currentState!.save();
    setState(() => busy = true);
    try {
      await widget.diary.save(
        Training(
          id: widget.item?.id,
          title: title,
          sport: sport,
          minutes: minutes,
          date: date,
          notes: notes,
          done: done,
        ),
      );
      if (!mounted) return;
      context.notice(context.tr('Session saved', 'تم حفظ التدريب'));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => busy = false);
        context.notice(serviceError(context, e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return CoursePage(
      title: widget.item == null
          ? t('New session', 'تدريب جديد')
          : t('Edit session', 'تعديل التدريب'),
      children: [
        Form(
          key: form,
          child: Column(
            spacing: 16,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('title'),
                initialValue: widget.item?.title,
                maxLength: 70,
                decoration: InputDecoration(
                  labelText: t('Session title', 'عنوان التدريب'),
                ),
                validator: (v) => v!.trim().length < 2
                    ? t('Use at least two characters', 'أدخل حرفين على الأقل')
                    : null,
                onSaved: (v) => title = v!.trim(),
              ),
              DropdownButtonFormField<int>(
                initialValue: sport,
                isExpanded: true,
                decoration: InputDecoration(labelText: t('Sport', 'الرياضة')),
                items: [
                  for (final (j, s) in sports.indexed)
                    DropdownMenuItem(
                      value: j,
                      child: Text(t(s.split('|').first, s.split('|').last)),
                    ),
                ],
                onChanged: (v) => setState(() => sport = v!),
              ),
              TextFormField(
                key: const Key('minutes'),
                initialValue: widget.item?.minutes.toString() ?? '',
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: t('Duration in minutes', 'المدة بالدقائق'),
                ),
                validator: (v) {
                  final n = int.tryParse(v!.trim(), radix: 10);
                  return n == null || n < 1 || n > 600
                      ? t('Enter 1 to 600 minutes', 'أدخل مدة بين ١ و٦٠٠ دقيقة')
                      : null;
                },
                onSaved: (v) => minutes = int.parse(v!.trim()),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100, 12, 31),
                  );
                  if (selected != null && mounted) {
                    setState(() => date = selected);
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  MaterialLocalizations.of(context).formatMediumDate(date),
                ),
              ),
              TextFormField(
                initialValue: widget.item?.notes,
                maxLines: 3,
                maxLength: 300,
                decoration: InputDecoration(
                  labelText: t('Notes (optional)', 'ملاحظات اختيارية'),
                ),
                onSaved: (v) => notes = v?.trim() ?? '',
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t('Completed', 'مكتمل')),
                value: done,
                onChanged: (v) => setState(() => done = v),
              ),
              if (busy)
                Text(
                  t(
                    'Waiting for confirmation. Check your connection before leaving.',
                    'بانتظار تأكيد الحفظ. تحقق من الاتصال قبل المغادرة.',
                  ),
                ),
              ActionButton(
                t('Save session', 'حفظ التدريب'),
                busy ? null : submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AccountSettings extends StatelessWidget {
  final String email;
  final VoidCallback onDemo;
  final Future<void> Function() onLogout;
  const AccountSettings({
    super.key,
    required this.email,
    required this.onDemo,
    required this.onLogout,
  });
  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return CoursePage(
      title: t('My account', 'حسابي'),
      children: [
        const CircleAvatar(
          radius: 36,
          child: Icon(Icons.person_outline, size: 38),
        ),
        Text(
          email,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        ),
        Text(
          emulated
              ? t('Emulator account', 'حساب محلي على المحاكي')
              : t('Firebase account', 'حساب Firebase'),
          textAlign: TextAlign.center,
        ),
        ActionButton(t('Sign out', 'تسجيل الخروج'), () async {
          try {
            await onLogout();
          } catch (e) {
            if (context.mounted) context.notice(serviceError(context, e));
          }
        }),
        const Divider(),
        Text(
          t(
            'Local demo data is separate from your diary.',
            'بيانات العرض المحلي منفصلة عن سجلّك.',
          ),
        ),
        OutlinedButton(
          onPressed: onDemo,
          child: Text(
            t('Explore the local sports demo', 'استكشف العرض الرياضي المحلي'),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/reading/reading.dart';
import '../../domain/time/day.dart';

double bookEnd(Book b) => b.mode == BookMode.percent ? 100 : b.totalPages.toDouble();
double bookShare(Book b) => bookEnd(b) <= 0 ? 0 : (b.position / bookEnd(b)).clamp(0, 1);
String positionText(Book b) => b.mode == BookMode.percent
    ? '${plain(b.position)}%'
    : (b.totalPages > 0 ? tr('page {a} of {b}', {'a': b.position.round(), 'b': b.totalPages}) : tr('page {a}', {'a': b.position.round()}));

/// A flat book cover in the colour the user chose.
class Cover extends StatelessWidget {
  const Cover(this.b, {super.key, this.width = 44});
  final Book b;
  final double width;
  @override
  Widget build(BuildContext context) {
    final color = areaColor(context, b.color);
    return Container(
      width: width,
      height: width * 1.42,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiusDirectional.horizontal(start: Radius.circular(width * .06), end: Radius.circular(width * .14)),
      ),
      padding: EdgeInsetsDirectional.only(start: width * .14),
      child: Container(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: context.c.surface.withValues(alpha: .35), width: width * .04),
          ),
        ),
        alignment: Alignment.center,
        child: Icon(LucideIcons.bookOpen, size: width * .42, color: context.c.surface.withValues(alpha: .85)),
      ),
    );
  }
}

class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider).value, sessions = ref.watch(readingSessionsProvider).value ?? const <ReadingSession>[];
    final today = ref.watch(todayProvider), week = Day.weekStart(today);
    final minutes = sessions.where((s) => s.logicalDay.compareTo(week) >= 0).fold<int>(0, (s, x) => s + x.minutes);
    final perHour = ReadingStats.pagesPerHour(books ?? const [], sessions);
    List<Book> of(BookStatus s) => (books ?? const <Book>[]).where((b) => b.status == s).toList();
    Widget group(List<Book> l) => RowGroup(
      children: [
        for (final b in l)
          ListRow(
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(end: Space.md),
              child: Cover(b, width: 30),
            ),
            title: b.title,
            detail: [
              if (b.author.isNotEmpty) b.author,
              if (b.status == BookStatus.finished && b.finishedDay != null) tr('finished {day}', {'day': dayMini(b.finishedDay!)}),
            ].join('  ·  '),
            chevron: true,
            onTap: () => context.push('/book/${b.id}'),
          ),
      ],
    );
    return AppPage(
      title: tr('Reading'),
      actions: [AppIconButton(LucideIcons.plus, label: tr('Add a book'), onTap: () => editBook(context, ref))],
      children: [
        if (books != null && books.isEmpty)
          EmptyState(
            icon: LucideIcons.library,
            title: tr('Your library is empty'),
            body: tr('Add the book you are reading. Apogee keeps your place and works out when you will finish.'),
            action: tr('Add a book'),
            onAction: () => editBook(context, ref),
          ),
        for (final b in of(BookStatus.reading))
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: AppCard(
              label: '${b.title}, ${positionText(b)}',
              onTap: () => context.push('/book/${b.id}'),
              child: Row(
                children: [
                  Cover(b, width: 58),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.title, style: context.t.section, maxLines: 2, overflow: TextOverflow.ellipsis),
                        if (b.author.isNotEmpty) Text(b.author, style: context.t.secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: Space.md),
                        ProgressLine(value: bookShare(b), color: areaColor(context, b.color), label: positionText(b)),
                        const SizedBox(height: Space.xs),
                        Text(positionText(b), style: context.t.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (sessions.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: StatTile(label: tr('This week'), value: minutes, format: (v) => durationText(v.round())),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: perHour == null
                    ? StatTile(label: tr('Pages per hour'), value: 0, format: (_) => '–', detail: tr('after an hour with the timer'))
                    : StatTile(label: tr('Pages per hour'), value: perHour.round()),
              ),
            ],
          ),
        for (final (s, t) in [
          (BookStatus.want, tr('To read')),
          (BookStatus.finished, tr('Finished')),
          (BookStatus.dropped, tr('Put aside')),
        ])
          if (of(s).isNotEmpty) ...[SectionHeader(t), group(of(s))],
      ],
    );
  }
}

class BookPage extends ConsumerWidget {
  const BookPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(booksProvider).value?.where((b) => b.id == id).firstOrNull;
    if (b == null) return AppPage(children: const [Skeleton(height: 160)]);
    final all = ref.watch(readingSessionsProvider).value ?? const <ReadingSession>[];
    final sessions = all.where((s) => s.bookId == id).toList(), today = ref.watch(todayProvider);
    final notes = ref.watch(bookNotesProvider(id)).value ?? const <BookNote>[];
    final r = ReadingStats.of(b, sessions, today), app = ref.app;
    final pages = b.mode == BookMode.pages;
    return AppPage(
      actions: [
        AppIconButton(LucideIcons.pencil, size: 20, label: tr('Edit book'), onTap: () => editBook(context, ref, b)),
        AppIconButton(
          LucideIcons.trash2,
          size: 20,
          label: tr('Delete book'),
          onTap: () {
            context.pop();
            act(app, 'entity.delete', {'type': 'book', 'id': id});
          },
        ),
      ],
      bottom: b.status == BookStatus.finished
          ? null
          : Row(
              children: [
                Expanded(
                  child: AppButton(tr('Log pages'), kind: ButtonKind.tonal, onTap: () => _log(context, ref, b)),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: AppButton(tr('Read now'), icon: LucideIcons.play, onTap: () => context.go('/focus?book=$id')),
                ),
              ],
            ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Cover(b, width: 92),
            const SizedBox(width: Space.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.title, style: context.t.headline),
                  if (b.author.isNotEmpty) Text(b.author, style: context.t.secondary),
                  const SizedBox(height: Space.md),
                  AppChip(
                    statusText(b.status),
                    icon: LucideIcons.chevronDown,
                    onTap: () => showAppSheet<void>(
                      context,
                      title: tr('Status'),
                      builder: (sheet) => RowGroup(
                        children: [
                          for (final s in BookStatus.values)
                            ListRow(
                              title: statusText(s),
                              trailing: s == b.status ? Icon(LucideIcons.check, color: context.c.primaryText) : null,
                              onTap: () {
                                Navigator.pop(sheet);
                                act(app, 'book.status', {'id': id, 'status': s.name});
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.xl),
        ProgressLine(value: bookShare(b), color: areaColor(context, b.color), height: 10, label: positionText(b)),
        const SizedBox(height: Space.sm),
        Text(positionText(b), style: context.t.secondary),
        if (r.finishDay != null && b.status == BookStatus.reading) ...[
          const SizedBox(height: Space.md),
          Notice(tr('At your pace of the last two weeks you finish around {day}.', {'day': dayLong(r.finishDay!)}), icon: LucideIcons.flag),
        ],
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: Space.md),
          Row(
            children: [
              Expanded(
                child: StatTile(label: tr('Time read'), value: r.minutes, format: (v) => durationText(v.round())),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: r.perHour == null
                    ? StatTile(
                        label: pages ? tr('Pages per hour') : tr('Percent per hour'),
                        value: 0,
                        format: (_) => '–',
                        detail: tr('after 20 timed minutes'),
                      )
                    : StatTile(label: pages ? tr('Pages per hour') : tr('Percent per hour'), value: r.perHour!.round()),
              ),
            ],
          ),
        ],
        SectionHeader(tr('Notes and quotes'), action: tr('Add'), onAction: () => _note(context, ref, b)),
        if (notes.isEmpty)
          Text(tr('Keep a thought or a sentence worth finding again.'), style: context.t.secondary)
        else
          AnimatedItems<BookNote>(
            items: notes,
            idOf: (n) => n.id,
            builder: (_, n, _) => Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: AppCard(
                onTap: () => _note(context, ref, b, n),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(n.kind == BookNoteKind.quote ? LucideIcons.quote : LucideIcons.stickyNote, size: 18, color: context.c.textMuted),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.body, style: context.t.body.copyWith(fontStyle: n.kind == BookNoteKind.quote ? FontStyle.italic : null)),
                          if (n.position != null)
                            Text(pages ? tr('page {a}', {'a': n.position!.round()}) : '${plain(n.position!)}%', style: context.t.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (sessions.isNotEmpty) ...[
          SectionHeader(tr('Sessions')),
          RowGroup(
            children: [
              for (final s in sessions.take(20))
                ListRow(
                  title: dayName(s.logicalDay, today),
                  detail: [
                    '${plain(s.fromPosition)} – ${plain(s.toPosition)}${pages ? '' : '%'}',
                    if (s.minutes > 0) durationText(s.minutes),
                  ].join('  ·  '),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

String statusText(BookStatus s) => switch (s) {
  BookStatus.want => tr('To read'),
  BookStatus.reading => tr('Reading'),
  BookStatus.finished => tr('Finished'),
  BookStatus.dropped => tr('Put aside'),
};

Future<void> _log(BuildContext context, WidgetRef ref, Book b) {
  final to = TextEditingController(text: plain(b.position).replaceAll(',', ''));
  var minutes = 0;
  final app = ref.app;
  return showAppSheet<void>(
    context,
    title: tr('Where are you now?'),
    builder: (sheet) => StatefulBuilder(
      builder: (_, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppField(
            controller: to,
            label: b.mode == BookMode.percent ? tr('Percent') : tr('Page'),
            number: true,
            decimal: b.mode == BookMode.percent,
            autofocus: true,
          ),
          const SizedBox(height: Space.lg),
          RowGroup(
            children: [
              ListRow(
                title: tr('Minutes read'),
                detail: tr('Leave at 0 if you do not know'),
                trailing: NumberStepper(
                  label: tr('Minutes read'),
                  value: minutes,
                  step: 5,
                  max: 600,
                  onChanged: (v) => set(() => minutes = v.toInt()),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xl),
          AppButton(
            tr('Save'),
            onTap: () async {
              final p = double.tryParse(to.text.replaceAll(',', '.'));
              if (p == null) return toastError(tr('Enter a number'));
              if (await act(app, 'reading.log', {'bookId': b.id, 'position': p, 'minutes': minutes}) != null && sheet.mounted)
                Navigator.pop(sheet);
            },
          ),
        ],
      ),
    ),
  );
}

Future<void> _note(BuildContext context, WidgetRef ref, Book b, [BookNote? old]) {
  final body = TextEditingController(text: old?.body),
      at = TextEditingController(text: plain(old?.position ?? b.position).replaceAll(',', ''));
  var kind = old?.kind ?? BookNoteKind.note;
  final app = ref.app;
  return showAppSheet<void>(
    context,
    title: old == null ? tr('New note') : tr('Edit note'),
    builder: (sheet) => StatefulBuilder(
      builder: (_, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedTabs<BookNoteKind>(
            options: {BookNoteKind.note: tr('Note'), BookNoteKind.quote: tr('Quote')},
            value: kind,
            onChanged: (v) => set(() => kind = v),
          ),
          const SizedBox(height: Space.lg),
          AppField(controller: body, hint: tr('Write it down'), minLines: 3, maxLines: 8, autofocus: true),
          const SizedBox(height: Space.md),
          AppField(controller: at, label: b.mode == BookMode.percent ? tr('Percent') : tr('Page'), number: true),
          const SizedBox(height: Space.xl),
          AppButton(
            tr('Save'),
            onTap: () async {
              if (body.text.trim().isEmpty) return toastError(tr('Write something first'));
              final data = {'kind': kind.name, 'body': body.text.trim(), 'position': double.tryParse(at.text.replaceAll(',', '.'))};
              final ok = old == null
                  ? await act(app, 'entity.create', {
                      'type': 'bookNote',
                      'data': {...data, 'bookId': b.id},
                    }, true)
                  : await act(app, 'entity.update', {'type': 'bookNote', 'id': old.id, 'patch': data}, true);
              if (ok != null && sheet.mounted) Navigator.pop(sheet);
            },
          ),
          if (old != null) ...[
            const SizedBox(height: Space.sm),
            AppButton(
              tr('Delete note'),
              kind: ButtonKind.ghost,
              onTap: () {
                Navigator.pop(sheet);
                act(app, 'entity.delete', {'type': 'bookNote', 'id': old.id});
              },
            ),
          ],
        ],
      ),
    ),
  );
}

Future<void> editBook(BuildContext context, WidgetRef ref, [Book? old]) {
  final title = TextEditingController(text: old?.title), author = TextEditingController(text: old?.author);
  final total = TextEditingController(text: old == null || old.totalPages == 0 ? '' : '${old.totalPages}');
  var mode = old?.mode ?? BookMode.pages, color = old?.color ?? 2, reading = true;
  final app = ref.app;
  return showAppSheet<void>(
    context,
    title: old == null ? tr('Add a book') : tr('Edit book'),
    builder: (sheet) => StatefulBuilder(
      builder: (context, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppField(controller: title, label: tr('Title'), autofocus: old == null),
          const SizedBox(height: Space.md),
          AppField(controller: author, label: tr('Author')),
          const SizedBox(height: Space.lg),
          SegmentedTabs<BookMode>(
            options: {BookMode.pages: tr('Pages'), BookMode.percent: tr('Percent')},
            value: mode,
            onChanged: (v) => set(() => mode = v),
          ),
          Reveal(
            visible: mode == BookMode.pages,
            child: Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: AppField(controller: total, label: tr('Number of pages'), number: true),
            ),
          ),
          const SizedBox(height: Space.lg),
          Wrap(
            spacing: Space.sm,
            children: [
              for (var i = 1; i <= 8; i++)
                Pressable(
                  semanticLabel: tr('Colour {n}', {'n': i}),
                  selected: color == i,
                  onTap: () => set(() => color = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: AnimatedContainer(
                      duration: Motion.of(context, Motion.quick),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: areaColor(context, i),
                        shape: BoxShape.circle,
                        border: Border.all(color: color == i ? context.c.text : areaColor(context, i), width: 3),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (old == null) ...[
            const SizedBox(height: Space.lg),
            RowGroup(
              children: [SwitchRow(title: tr('I am reading it now'), value: reading, onChanged: (v) => set(() => reading = v))],
            ),
          ],
          const SizedBox(height: Space.xl),
          AppButton(
            tr('Save'),
            onTap: () async {
              if (title.text.trim().isEmpty) return toastError(tr('Give the book a title'));
              final data = {
                'title': title.text.trim(),
                'author': author.text.trim(),
                'mode': mode.name,
                'totalPages': int.tryParse(total.text) ?? 0,
                'color': color,
              };
              final ok = old == null
                  ? await act(app, 'book.create', {
                      'data': {...data, 'status': reading ? 'reading' : 'want'},
                    })
                  : await act(app, 'entity.update', {'type': 'book', 'id': old.id, 'patch': data}, true);
              if (ok != null && sheet.mounted) Navigator.pop(sheet);
            },
          ),
        ],
      ),
    ),
  );
}

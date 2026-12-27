import '../../core/ui.dart';

/// Debug-only catalogue of every component. Strings here are not localised on purpose.
class DesignGallery extends StatefulWidget {
  const DesignGallery({super.key, this.onToggleTheme});
  final VoidCallback? onToggleTheme;
  @override
  State<DesignGallery> createState() => _DesignGalleryState();
}

class _DesignGalleryState extends State<DesignGallery> {
  bool a = true, b = false, reveal = true;
  int seg = 0, xp = 1240;
  double ring = 0.62;
  List<int> days = [1, 2, 3, 4, 5];
  List<int> order = [1, 2, 3, 4];

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Design Gallery',
    subtitle: 'Every component, both themes.',
    actions: [
      AppIconButton(LucideIcons.sunMoon, label: 'Theme', onTap: widget.onToggleTheme),
      AppIconButton(
        LucideIcons.shuffle,
        label: 'Shuffle',
        onTap: () => setState(() {
          xp += 180;
          ring = ring > 0.9 ? 0.2 : ring + 0.17;
          order = [...order.reversed];
          reveal = !reveal;
        }),
      ),
    ],
    children: [
      AppCard(
        color: context.c.primary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Now', style: context.t.label.copyWith(color: context.c.onPrimary)),
            const SizedBox(height: 6),
            Text('Write the opening section', style: context.t.headline.copyWith(color: context.c.onPrimary)),
          ],
        ),
      ),
      const SectionHeader('Type'),
      Text('Hero 7h 40m', style: context.t.hero),
      Text('Title for a page', style: context.t.title),
      Text('Headline for a card', style: context.t.headline),
      Text('Body text explains one thing in plain words and stays easy to read.', style: context.t.body),
      Text('Secondary text adds detail.', style: context.t.secondary),
      const SectionHeader('Buttons'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AppButton('Start focus', icon: LucideIcons.play, onTap: () {}),
          AppButton('Tonal', kind: ButtonKind.tonal, onTap: () {}),
          AppButton('Ghost', kind: ButtonKind.ghost, compact: true, onTap: () {}),
          AppButton('Wind down', kind: ButtonKind.calm, compact: true, onTap: () {}),
          AppButton('Delete', kind: ButtonKind.danger, compact: true, onTap: () {}),
          const AppButton('Disabled', compact: true),
        ],
      ),
      const SectionHeader('Chips and selection'),
      Wrap(
        spacing: 8,
        children: [
          AppChip('Tomorrow 15:00', icon: LucideIcons.calendar, onRemove: () {}),
          AppChip('Selected', selected: a, onTap: () => setState(() => a = !a)),
          AppChip('Not selected', selected: b, onTap: () => setState(() => b = !b)),
        ],
      ),
      const SizedBox(height: 12),
      SegmentedTabs(options: const {0: 'Today', 1: 'Upcoming', 2: 'Someday'}, value: seg, onChanged: (v) => setState(() => seg = v)),
      const SizedBox(height: 12),
      WeekdayPicker(value: days, onChanged: (v) => setState(() => days = v)),
      const SectionHeader('Rows'),
      RowGroup(
        children: [
          SwitchRow(title: 'Voice prompts', detail: 'Read each step aloud', value: b, onChanged: (v) => setState(() => b = v)),
          ListRow(title: 'Areas', icon: LucideIcons.layers, iconColor: context.c.area2, chevron: true, onTap: () {}),
          ListRow(
            title: 'Pages',
            trailing: NumberStepper(value: xp ~/ 60, label: 'pages', onChanged: (v) => setState(() => xp = v.toInt() * 60)),
          ),
        ],
      ),
      const SectionHeader('Animated list'),
      AppCard(
        padding: const EdgeInsetsDirectional.only(start: 6, end: 16),
        child: AnimatedItems<int>(
          items: order,
          idOf: (i) => i,
          builder: (_, i, _) => ListRow(
            leading: CheckCircle(
              done: i.isEven,
              label: 'Item $i',
              onTap: () => setState(() => order = order.where((x) => x != i).toList()),
            ),
            title: 'Row number $i',
            detail: 'Tap the circle to remove it',
            strike: i.isEven,
          ),
        ),
      ),
      const SectionHeader('Numbers and progress'),
      AppCard(
        child: Row(
          children: [
            ProgressRing(
              value: ring,
              size: 92,
              stroke: 9,
              child: AnimatedNumber(ring * 100, format: (v) => '${v.round()}%', style: context.t.number(20)),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatTile(label: 'XP', value: xp, icon: LucideIcons.zap),
                  const SizedBox(height: 14),
                  ProgressLine(value: ring, color: context.c.calm, marker: 0.7),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: BarChart(
          target: 7.5,
          data: [
            for (final (i, v) in <double>[6.5, 7.2, 8, 0, 7.7, 7.1, 8.3].indexed)
              BarDatum(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i], v, highlight: i == 6),
          ],
          color: context.c.calm,
        ),
      ),
      const SizedBox(height: 12),
      AppCard(child: HeatStrip(values: [for (var i = 0; i < 119; i++) i % 9 == 0 ? null : (i * 37 % 100) / 100])),
      const SizedBox(height: 12),
      AppCard(child: TrendLine(values: const [3, 4, 3.4, null, 4.2, 5, 4.6, 6, 6.4])),
      const SectionHeader('Messages'),
      Reveal(
        visible: reveal,
        child: const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Notice('This day is overbooked by 1h 20m.', tone: NoticeTone.warning, icon: LucideIcons.triangleAlert),
        ),
      ),
      const Notice('Use this on networks you trust.'),
      const SizedBox(height: 8),
      const Notice('Saved on this phone.', tone: NoticeTone.success, icon: LucideIcons.check),
      const SizedBox(height: 12),
      const AppField(label: 'Title', hint: 'What will be finished?'),
      const SizedBox(height: 12),
      EmptyState(
        icon: LucideIcons.bookOpen,
        title: 'Your library is empty',
        body: 'Add the book on your nightstand and log a few pages.',
        action: 'Add a book',
        onAction: () {},
      ),
      const SizedBox(height: 12),
      const Skeleton(),
    ],
  );
}

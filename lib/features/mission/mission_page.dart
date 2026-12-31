import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/mission_service.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/time/day.dart';
import '../../platform/device.dart';
import '../../server/addresses.dart';
import '../../server/mission_server.dart';

class MissionPage extends ConsumerWidget {
  const MissionPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(missionProvider.select((m) => m.status == MissionStatus.on || m.status == MissionStatus.asleep));
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.emphasized),
      child: live
          // Always dark: it stays on for hours.
          ? AnnotatedRegion(
              key: const ValueKey('live'),
              value: SystemUiOverlayStyle.light,
              child: Theme(data: buildTheme(Brightness.dark), child: const _Live()),
            )
          : const _Hangar(key: ValueKey('off')),
    );
  }
}

/// Mission Control is off: what it is, who may come back, and what a laptop is allowed to see.
class _Hangar extends ConsumerWidget {
  const _Hangar({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(missionProvider), s = ref.watch(settingsProvider), known = ref.watch(trustedBrowsersProvider).value ?? const [];
    final today = ref.watch(todayProvider), clock = ref.app.clock;
    return AppPage(
      title: tr('Use Apogee on your laptop'),
      subtitle: tr('This is Mission Control: your plan on a big screen, straight from this iPhone. No account, no internet.'),
      bottom: Anchor(
        'mission.start',
        child: AppButton(
          tr('Turn on Mission Control'),
          icon: LucideIcons.rocket,
          busy: m.status == MissionStatus.starting,
          onTap: () => _launch(context, ref),
        ),
      ),
      children: [
        for (final (i, line) in [
          tr('Connect both to the same Wi-Fi, or the laptop to your hotspot.'),
          tr('Press the button below. You get an address to type on the laptop.'),
          tr('Compare the code on both screens and allow the laptop here.'),
        ].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.lg),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: context.c.primarySoft, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: context.t.number(18).copyWith(color: context.c.primaryText)),
                ),
                const SizedBox(width: Space.lg),
                Expanded(child: Text(line, style: context.t.body)),
              ],
            ),
          ),
        if (m.stoppedForIdle) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('Mission Control switched itself off after {n} quiet minutes.', {'n': s.integer('serverIdleMin')}),
            icon: LucideIcons.moon,
          ),
        ],
        if (m.stoppedByLaptop) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr(
              'The timer now runs on the laptop alone. You can lock this phone. Turn on Mission Control again to bring the sessions over.',
            ),
            icon: LucideIcons.timer,
          ),
        ],
        if (m.status == MissionStatus.failed) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('iOS did not open a port. Close other apps that share files over Wi-Fi, then try again.'),
            tone: NoticeTone.warning,
            icon: LucideIcons.triangleAlert,
          ),
        ],
        if (known.isNotEmpty) ...[
          SectionHeader(tr('Trusted browsers')),
          AnimatedItems(
            items: known,
            idOf: (b) => b.id,
            builder: (_, b, _) => Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
                child: ListRow(
                  icon: LucideIcons.laptop,
                  title: b.name,
                  detail: tr('Last here: {day}', {'day': dayName(clock.dayOf(b.lastSeenAt), today)}),
                  trailing: AppIconButton(
                    LucideIcons.x,
                    label: tr('Remove {name}', {'name': b.name}),
                    onTap: () => _revoke(context, ref, b.id, b.name),
                  ),
                ),
              ),
            ),
          ),
        ],
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.lifeBuoy,
              title: tr('If the laptop cannot connect'),
              chevron: true,
              onTap: () => showConnectionHelp(context),
            ),
          ],
        ),
        const SizedBox(height: Space.md),
        MoreFold(
          children: [
            SectionHeader(tr('What a laptop may see')),
            RowGroup(
              children: [
                SwitchRow(
                  icon: LucideIcons.notebookPen,
                  title: tr('Notes and journal'),
                  detail: tr('Off: they stay on the phone'),
                  value: s.flag('notesToLaptop'),
                  onChanged: (v) => ref.set('notesToLaptop', v),
                ),
                SwitchRow(
                  icon: LucideIcons.heartPulse,
                  title: tr('Data from Apple Health'),
                  detail: tr('Off: it stays on the phone'),
                  value: s.flag('healthToLaptop'),
                  onChanged: (v) => ref.set('healthToLaptop', v),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            RowGroup(
              children: [
                ListRow(
                  title: tr('Switch off when quiet'),
                  detail: tr('Minutes without activity'),
                  trailing: NumberStepper(
                    label: tr('Switch off when quiet'),
                    value: s.integer('serverIdleMin'),
                    min: 10,
                    max: 240,
                    step: 10,
                    onChanged: (v) => ref.set('serverIdleMin', v),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _launch(BuildContext context, WidgetRef ref) async {
    final app = ref.app, control = ref.read(missionProvider.notifier);
    if (!app.settings.current.flag('serverNoticeSeen')) {
      final yes = await confirm(
        context,
        title: tr('Use this on networks you trust'),
        body: tr(
          'Others on the same network could potentially read the traffic. A home network or your own hotspot is a good choice, a café is not. Nothing is shown to a laptop before you allow it here.',
        ),
        action: tr('I understand'),
      );
      if (!yes) return;
      await act(app, 'settings.set', {'key': 'serverNoticeSeen', 'value': true}, true);
    }
    await control.launch();
  }
}

Future<void> _revoke(BuildContext context, WidgetRef ref, String id, String name) async {
  final server = ref.read(missionServerProvider);
  if (await confirm(
    context,
    title: tr('Remove {name}?', {'name': name}),
    body: tr('It loses access at once and has to ask again.'),
    action: tr('Remove'),
    danger: true,
  )) {
    await server.revoke(id);
  }
}

/// Mission Control is on. After a while without touch it turns into a dim, drifting sign, so it can stay on for hours.
class _Live extends ConsumerStatefulWidget {
  const _Live();
  @override
  ConsumerState<_Live> createState() => _LiveState();
}

class _LiveState extends ConsumerState<_Live> {
  static const _restAfter = Duration(seconds: 40);
  Timer? _rest, _power;
  bool _dim = false;
  int _address = 0;
  double? _battery;
  bool _charging = true;

  @override
  void initState() {
    super.initState();
    _wake();
    unawaited(_checkPower());
    _power = Timer.periodic(const Duration(minutes: 1), (_) => _checkPower());
  }

  @override
  void dispose() {
    _rest?.cancel();
    _power?.cancel();
    if (_dim) unawaited(Device.brightness(null));
    super.dispose();
  }

  void _wake() {
    _rest?.cancel();
    _rest = Timer(_restAfter, () => _setDim(true));
    if (_dim) _setDim(false);
  }

  void _setDim(bool on) {
    if (!mounted || _dim == on) return;
    setState(() => _dim = on);
    unawaited(Device.brightness(on ? 0.12 : null));
  }

  Future<void> _checkPower() async {
    final b = await Device.battery(), c = await Device.charging();
    if (!mounted) return;
    setState(() {
      _battery = b;
      _charging = c;
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(missionProvider), c = context.c, t = context.t;
    ref.listen(missionProvider, (_, n) {
      if (n.pairing?.state == 'pending' || n.phoneRequest != null) _wake();
    });
    final a = m.addresses.isEmpty ? null : m.addresses[_address.clamp(0, m.addresses.length - 1)];
    final url = a == null ? null : 'http://${a.ip}:${m.port}', online = m.browsers.where((b) => b.online).length;
    final pair = m.pairing?.state == 'pending' ? m.pairing : null, ask = m.phoneRequest;
    return Listener(
      onPointerDown: (_) => _wake(),
      child: Stack(
        children: [
          AppPage(
            bottomPadding: Space.xxxl,
            actions: [
              AppIconButton(LucideIcons.lifeBuoy, label: tr('If the laptop cannot connect'), onTap: () => showConnectionHelp(context)),
            ],
            children: [
              const SizedBox(height: Space.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Beacon(on: m.status == MissionStatus.on),
                  const SizedBox(width: Space.sm),
                  Flexible(child: Text(tr('Mission Control is on'), style: t.section)),
                ],
              ),
              const SizedBox(height: Space.xl),
              if (url == null)
                Notice(
                  tr(
                    'This iPhone is not on a network a laptop can reach. Join a Wi-Fi network, or turn on your Personal Hotspot and connect the laptop to it.',
                  ),
                  tone: NoticeTone.warning,
                  icon: LucideIcons.wifiOff,
                  action: tr('Show me how'),
                  onAction: () => showConnectionHelp(context),
                )
              else ...[
                Text(tr('Type this address in the browser of your laptop'), style: t.bodyStrong, textAlign: TextAlign.center),
                const SizedBox(height: Space.md),
                Anchor(
                  'mission.address',
                  child: Pressable(
                    semanticLabel: tr('{address}, tap to copy', {'address': url}),
                    excludeChildSemantics: true,
                    onTap: () {
                      unawaited(Clipboard.setData(ClipboardData(text: url)));
                      toast(tr('Address copied'));
                    },
                    child: FittedBox(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'http://',
                              style: t.number(20).copyWith(color: c.textFaint),
                            ),
                            TextSpan(text: '${a!.ip}:${m.port}', style: t.number(40)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (m.addresses.length > 1) ...[
                  const SizedBox(height: Space.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: Space.sm,
                    children: [
                      for (final (i, x) in m.addresses.indexed)
                        AppChip(
                          // Two networks of one kind are told apart by their address.
                          m.addresses.where((y) => y.kind == x.kind).length > 1 ? x.ip : networkName(x.kind),
                          selected: i == _address,
                          onTap: () => setState(() => _address = i),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: Space.xl),
                Center(
                  child: Semantics(
                    label: tr('QR code with the address'),
                    child: Container(
                      padding: const EdgeInsets.all(Space.md),
                      decoration: BoxDecoration(color: AppColors.light.surface, borderRadius: BorderRadius.circular(Radii.lg)),
                      child: QrImageView(
                        data: url,
                        size: 148,
                        padding: EdgeInsets.zero,
                        eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.light.text),
                        dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.light.text),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Space.sm),
                Text(tr('On a tablet, scan it with the camera'), style: t.caption, textAlign: TextAlign.center),
              ],
              if ((_battery ?? 1) < 0.35 && !_charging) ...[
                const SizedBox(height: Space.lg),
                Notice(
                  tr('{n}% battery left. Plug the iPhone in, the screen stays on while Mission Control runs.', {
                    'n': (_battery! * 100).round(),
                  }),
                  tone: NoticeTone.warning,
                  icon: LucideIcons.batteryLow,
                ),
              ],
              SectionHeader(tr('Connected'), trailing: Text('$online', style: t.secondary)),
              if (m.browsers.isEmpty)
                AppCard(child: Text(tr('Waiting for a laptop. It will show a code, and you allow it here.'), style: t.secondary))
              else
                RowGroup(
                  children: [
                    for (final b in m.browsers)
                      ListRow(
                        icon: LucideIcons.laptop,
                        iconColor: b.online ? c.success : null,
                        title: b.name,
                        detail: '${b.online ? tr('Connected') : tr('Not connected')} · ${b.trusted ? tr('Trusted') : tr('Allowed once')}',
                        trailing: AppIconButton(
                          LucideIcons.x,
                          label: tr('Remove {name}', {'name': b.name}),
                          onTap: () => _revoke(context, ref, b.id, b.name),
                        ),
                      ),
                  ],
                ),
              if (m.activity.isNotEmpty) ...[
                SectionHeader(tr('Just now')),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
                  child: AnimatedItems(items: m.activity.take(6).toList(), idOf: identityHashCode, builder: (_, x, _) => _Line(x)),
                ),
              ],
              const SizedBox(height: Space.xl),
              AppButton(tr('Turn off Mission Control'), kind: ButtonKind.ghost, onTap: ref.read(missionProvider.notifier).stop),
              const SizedBox(height: Space.sm),
              Text(
                tr('Keep Apogee open. When you leave it, the laptop waits and reconnects by itself.'),
                style: t.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_dim,
              child: Material(
                type: MaterialType.transparency,
                child: AnimatedOpacity(
                  opacity: _dim ? 1 : 0,
                  duration: Motion.of(context, Motion.celebration),
                  child: _dim ? _Quiet(online: online, url: url, onTap: _wake) : const SizedBox(),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: AnimatedSwitcher(
                duration: Motion.of(context, Motion.emphasized),
                switchInCurve: Motion.curveEmphasized,
                transitionBuilder: (child, x) => FadeTransition(
                  opacity: x,
                  child: SlideTransition(
                    position: x.drive(Tween(begin: const Offset(0, 0.06), end: Offset.zero)),
                    child: child,
                  ),
                ),
                child: pair != null
                    ? _Pairing(pair, key: ValueKey(pair.secret))
                    : ask != null
                    ? _Ask(ask, key: ValueKey(ask.id))
                    : const SizedBox(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String networkName(NetworkKind k) => switch (k) {
  NetworkKind.wifi => tr('Wi-Fi'),
  NetworkKind.hotspot => tr('Hotspot'),
  NetworkKind.other => tr('Other network'),
};

class _Line extends ConsumerWidget {
  const _Line(this.x);
  final Activity x;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Icon(x.browser == null ? LucideIcons.smartphone : LucideIcons.laptop, size: 15, color: context.c.textFaint),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Text(
            tr(x.text, x.args),
            style: context.t.secondary.copyWith(color: context.c.text),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: Space.sm),
        Text(hhmm(ref.app.clock.minuteOf(x.at)), style: context.t.caption),
      ],
    ),
  );
}

class _Beacon extends StatefulWidget {
  const _Beacon({required this.on});
  final bool on;
  @override
  State<_Beacon> createState() => _BeaconState();
}

class _BeaconState extends State<_Beacon> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Motion.celebration);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.reduceMotion ? _c.value = 0 : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.on ? context.c.success : context.c.warning;
    return SizedBox.square(
      dimension: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FadeTransition(
            opacity: Tween(begin: 0.6, end: 0.0).animate(_c),
            child: ScaleTransition(
              scale: Tween(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Motion.curveOut)),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

/// Nearly black, and never in the same place for long.
class _Quiet extends StatefulWidget {
  const _Quiet({required this.online, required this.url, required this.onTap});
  final int online;
  final String? url;
  final VoidCallback onTap;
  @override
  State<_Quiet> createState() => _QuietState();
}

class _QuietState extends State<_Quiet> {
  static const _spots = [Alignment(0, -0.2), Alignment(0.3, 0.35), Alignment(-0.3, 0.1), Alignment(0.2, -0.5), Alignment(-0.2, 0.5)];
  int _i = 0;
  late final _t = Timer.periodic(const Duration(seconds: 30), (_) => setState(() => _i++));
  @override
  void initState() {
    super.initState();
    _t.isActive;
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tr('Mission Control is on. Tap to wake the screen.'),
    excludeSemantics: true,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: ColoredBox(
        color: context.c.scrim.withValues(alpha: 1),
        child: AnimatedAlign(
          duration: Motion.of(context, Motion.celebration),
          curve: Motion.curveInOut,
          alignment: _spots[_i % _spots.length],
          child: Padding(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.satellite, size: 30, color: context.c.textFaint),
                const SizedBox(height: Space.md),
                Text(
                  tr('Mission Control is on'),
                  style: context.t.label.copyWith(color: context.c.textMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  tr('{n, plural, =0{No browser connected} one{# browser connected} other{# browsers connected}}', {'n': widget.online}),
                  style: context.t.caption.copyWith(color: context.c.textFaint),
                ),
                if (widget.online == 0 && widget.url != null) ...[
                  const SizedBox(height: Space.sm),
                  Text(widget.url!, style: context.t.label.copyWith(color: context.c.textMuted)),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Same frame for the two questions only the phone may answer.
class _Question extends StatelessWidget {
  const _Question({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.c.scrim.withValues(alpha: 0.72),
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.lg),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            child: AppCard(
              padding: const EdgeInsets.all(Space.xl),
              color: context.c.surfaceRaised,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Pairing extends ConsumerStatefulWidget {
  const _Pairing(this.p, {super.key});
  final PairRequest p;
  @override
  ConsumerState<_Pairing> createState() => _PairingState();
}

class _PairingState extends ConsumerState<_Pairing> {
  late final Timer _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  @override
  void initState() {
    super.initState();
    _tick.isActive;
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p, left = ((p.expiresAt - ref.app.clock.now()) / 1000).ceil().clamp(0, 60), t = context.t;
    void answer(PairAnswer a) => unawaited(ref.read(missionServerProvider).answerPairing(p.secret, a));
    return _Question(
      children: [
        Text(tr('Is this your laptop?'), style: t.headline, textAlign: TextAlign.center),
        const SizedBox(height: Space.sm),
        Text('${p.name} · ${p.ip}', style: t.secondary, textAlign: TextAlign.center),
        const SizedBox(height: Space.xl),
        Semantics(
          label: p.code.split('').join(' '),
          excludeSemantics: true,
          child: FittedBox(child: Text('${p.code.substring(0, 3)} ${p.code.substring(3)}', style: t.number(52).copyWith(letterSpacing: 4))),
        ),
        const SizedBox(height: Space.sm),
        Text(
          left > 0 ? tr('The laptop shows the same code. {n} s left.', {'n': left}) : tr('This request is over. Ask again on the laptop.'),
          style: t.secondary,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Space.md),
        ProgressLine(value: left / 60, height: 4, color: context.c.calm, label: tr('Time left')),
        const SizedBox(height: Space.xl),
        Anchor('mission.trust', child: AppButton(tr('Trust this browser'), onTap: left == 0 ? null : () => answer(PairAnswer.trust))),
        const SizedBox(height: Space.sm),
        AppButton(tr('Allow once'), kind: ButtonKind.tonal, onTap: left == 0 ? null : () => answer(PairAnswer.once)),
        const SizedBox(height: Space.sm),
        AppButton(tr('Deny'), kind: ButtonKind.danger, onTap: () => answer(PairAnswer.deny)),
        const SizedBox(height: Space.md),
        Text(tr('A trusted browser comes back without a code and may keep unsent changes.'), style: t.caption, textAlign: TextAlign.center),
      ],
    );
  }
}

class _Ask extends ConsumerWidget {
  const _Ask(this.r, {super.key});
  final PhoneRequest r;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wipe = r.kind == 'wipe', server = ref.read(missionServerProvider);
    return _Question(
      children: [
        Icon(wipe ? LucideIcons.trash2 : LucideIcons.history, size: 32, color: wipe ? context.c.dangerText : context.c.calmText),
        const SizedBox(height: Space.lg),
        Text(
          wipe ? tr('Delete everything?') : tr('Replace everything with a backup?'),
          style: context.t.headline,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Space.sm),
        Text(
          wipe
              ? tr('{name} asks to delete all your data on this iPhone. This cannot be undone.', {'name': r.browser})
              : tr('{name} sent a backup. It replaces all data on this iPhone. This cannot be undone.', {'name': r.browser}),
          style: context.t.secondary,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Space.xl),
        AppButton(tr('Keep my data'), onTap: () => server.answerPhoneRequest(r.id, accept: false)),
        const SizedBox(height: Space.sm),
        AppButton(
          wipe ? tr('Delete everything') : tr('Replace everything'),
          kind: ButtonKind.danger,
          onTap: () => server.answerPhoneRequest(r.id, accept: true),
        ),
      ],
    );
  }
}

/// Small sign above the tab bar while the server runs, so it is never on unnoticed.
class MissionStrip extends ConsumerWidget {
  const MissionStrip({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (on, n) = ref.watch(missionProvider.select((m) => (m.status == MissionStatus.on, m.browsers.where((b) => b.online).length)));
    return Reveal(
      visible: on,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          color: context.c.successSoft,
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: Row(
            children: [
              _Beacon(on: on),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(tr('Mission Control is on'), style: context.t.label.copyWith(color: context.c.successText)),
              ),
              Text(
                tr('{n, plural, =0{No browser connected} one{# browser connected} other{# browsers connected}}', {'n': n}),
                style: context.t.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showConnectionHelp(BuildContext context) => unawaited(
  showAppSheet<void>(
    context,
    title: tr('If the laptop cannot connect'),
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (icon, title, text) in [
          (
            LucideIcons.wifi,
            tr('Same network'),
            tr(
              'The laptop and this iPhone must use the same Wi-Fi. Type the whole address, including http:// and the number after the colon.',
            ),
          ),
          (
            LucideIcons.hotel,
            tr('Guest, school or hotel Wi-Fi'),
            tr('These networks often stop devices from seeing each other. Apogee cannot change that, but your own hotspot works.'),
          ),
          (
            LucideIcons.smartphone,
            tr('Use your Personal Hotspot'),
            tr(
              'Open iOS Settings, Personal Hotspot, and turn on Allow Others to Join. Connect the laptop to it, then use the address marked Hotspot.',
            ),
          ),
          (
            LucideIcons.shieldCheck,
            tr('Local Network permission'),
            tr('If iOS Settings, Apogee shows a Local Network switch, it must be on.'),
          ),
          (LucideIcons.sun, tr('Keep Apogee open'), tr('iOS stops apps in the background. The laptop reconnects when you return.')),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: Space.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(icon, color: context.c.calmText, size: 36),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.t.bodyStrong),
                      const SizedBox(height: 2),
                      Text(text, style: context.t.secondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        AppButton(tr('Open iOS Settings'), kind: ButtonKind.ghost, expand: true, onTap: Device.openSettings),
      ],
    ),
  ),
);

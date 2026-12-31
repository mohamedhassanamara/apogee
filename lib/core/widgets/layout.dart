import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Durations;

import '../design/theme.dart';
import '../i18n/tr.dart';
import '../motion/motion.dart';
import '../sound/feedback.dart';
import 'buttons.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.lg),
    this.color,
    this.onTap,
    this.onLongPress,
    this.borderColor,
    this.label,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color, borderColor;
  final VoidCallback? onTap, onLongPress;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final light = Theme.of(context).brightness == Brightness.light;
    final card = AnimatedContainer(
      duration: Motion.standard,
      curve: Motion.curveOut,
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: borderColor ?? (light && color == null ? c.line : Colors.transparent)),
      ),
      child: child,
    );
    return onTap == null && onLongPress == null
        ? card
        : Pressable(onTap: onTap, onLongPress: onLongPress, scale: 0.985, semanticLabel: label, child: card);
  }
}

/// A scrolling page with a large title. Used by every pushed screen and tab.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.slivers,
    this.children,
    this.bottom,
    this.back = true,
    this.controller,
    this.bottomPadding = 120,
    this.leading,
  });
  final String? title, subtitle;
  final List<Widget> actions;
  final List<Widget>? slivers, children;
  final Widget? bottom, leading;
  final bool back;
  final ScrollController? controller;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final canPop = back && Navigator.of(context).canPop();
    return Scaffold(
      bottomNavigationBar: bottom == null ? null : BottomActions(child: bottom!),
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: CustomScrollView(
                controller: controller,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  if (canPop || actions.isNotEmpty || leading != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: Space.sm, end: Space.sm, top: Space.xs),
                        child: Row(children: [if (canPop) const AppBackButton(), ?leading, const Spacer(), ...actions]),
                      ),
                    ),
                  if (title != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: Space.lg + 4,
                          end: Space.lg,
                          top: canPop ? Space.xs : Space.md,
                          bottom: Space.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(header: true, child: Text(title!, style: context.t.title)),
                            if (subtitle != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(subtitle!, style: context.t.secondary),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (children != null)
                    SliverPadding(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: Space.lg),
                      sliver: SliverList.list(
                        children: [for (var i = 0; i < children!.length; i++) Entrance(index: i, child: children![i])],
                      ),
                    ),
                  ...?slivers,
                  SliverToBoxAdapter(child: SizedBox(height: bottom == null ? bottomPadding : Space.lg)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Main actions of a page. Sits above the keyboard, and toasts float above it instead of covering it.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        bottom: keyboard == 0,
        child: Padding(padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.md), child: child),
      ),
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.close = false});
  final bool close;
  @override
  Widget build(BuildContext context) => AppIconButton(
    close ? LucideIcons.x : (Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft),
    label: close ? tr('Close') : tr('Back'),
    size: 26,
    onTap: () => Navigator.of(context).maybePop(),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.trailing, this.top = Space.xl});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Widget? trailing;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(top: top, bottom: Space.sm, start: 4),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 32),
      child: Row(
        children: [
          Expanded(
            child: Semantics(container: true, header: true, child: Text(title, style: context.t.section)),
          ),
          ?trailing,
          if (action != null)
            Pressable(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
                child: Text(action!, style: context.t.label.copyWith(color: context.c.primaryText)),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Standard row: icon, title, detail, trailing.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.detail,
    this.icon,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.leading,
    this.chevron = false,
    this.strike = false,
    this.danger = false,
  });
  final String title;
  final String? detail;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing, leading;
  final VoidCallback? onTap, onLongPress;
  final bool chevron, strike, danger;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = danger ? c.dangerText : c.text;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            ?leading,
            if (icon != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Space.md),
                child: IconBadge(icon!, color: danger ? c.dangerText : iconColor ?? c.textMuted),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: Motion.standard,
                    style: context.t.bodyStrong.copyWith(
                      color: strike ? c.textFaint : fg,
                      decoration: strike ? TextDecoration.lineThrough : TextDecoration.none,
                      decorationColor: c.textFaint,
                    ),
                    child: Text(title, maxLines: 3, overflow: TextOverflow.ellipsis),
                  ),
                  if (detail != null && detail!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(detail!, style: context.t.secondary),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: Space.sm),
                child: trailing,
              ),
            if (chevron)
              Icon(
                Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                size: 18,
                color: c.textFaint,
              ),
          ],
        ),
      ),
    );
    return onTap == null && onLongPress == null
        ? Semantics(container: true, child: row)
        : Pressable(onTap: onTap, onLongPress: onLongPress, scale: 0.985, child: row);
  }
}

class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, required this.color, this.size = 38});
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.standard,
    width: size,
    height: size,
    decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(size * 0.32)),
    child: Icon(icon, size: size * 0.52, color: color),
  );
}

/// Card with hairline separated rows.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, thickness: 1, color: context.c.line), children[i]],
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.body, this.action, this.onAction});
  final IconData icon;
  final String title, body;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(Space.xl),
    child: Column(
      children: [
        IconBadge(icon, color: context.c.primaryText, size: 52),
        const SizedBox(height: Space.lg),
        Text(title, style: context.t.section, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(body, style: context.t.secondary, textAlign: TextAlign.center),
        if (action != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.lg),
            child: AppButton(action!, onTap: onAction, compact: true, kind: ButtonKind.tonal),
          ),
      ],
    ),
  );
}

class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, this.icon = LucideIcons.info, this.tone = NoticeTone.calm, this.action, this.onAction});
  final String text;
  final IconData icon;
  final NoticeTone tone;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (bg, fg) = switch (tone) {
      NoticeTone.calm => (c.calmSoft, c.calmText),
      NoticeTone.warning => (c.warningSoft, c.warningText),
      NoticeTone.success => (c.successSoft, c.successText),
      NoticeTone.danger => (c.dangerSoft, c.dangerText),
    };
    return AnimatedContainer(
      duration: Motion.standard,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.md)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: context.t.secondary.copyWith(color: c.text)),
                if (action != null)
                  Pressable(
                    onTap: onAction,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(action!, style: context.t.label.copyWith(color: fg)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum NoticeTone { calm, warning, success, danger }

/// The navigator that full pages and sheets open on. A tutorial has its own, so nothing it opens can reach the real app.
class AppRoot extends InheritedWidget {
  const AppRoot({super.key, required this.navigator, required super.child});
  final GlobalKey<NavigatorState> navigator;
  static BuildContext of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppRoot>()?.navigator.currentContext ?? Navigator.of(context, rootNavigator: true).context;
  @override
  bool updateShouldNotify(AppRoot old) => old.navigator != navigator;
}

/// Bottom sheet with a grabber, title and keyboard padding.
Future<T?> showAppSheet<T>(BuildContext context, {String? title, required WidgetBuilder builder, bool scroll = true}) =>
    showModalBottomSheet<T>(
      context: AppRoot.of(context),
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: AnimationStyle(duration: Motion.emphasized, reverseDuration: Motion.standard, curve: Motion.curveEmphasized),
      builder: (context) {
        final body = Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.lg),
                  child: Semantics(header: true, child: Text(title, style: context.t.headline)),
                ),
              builder(context),
            ],
          ),
        );
        return AnimatedPadding(
          duration: Motion.quick,
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 5,
                  margin: const EdgeInsets.only(top: 10, bottom: 18),
                  decoration: BoxDecoration(color: context.c.line, borderRadius: BorderRadius.circular(3)),
                ),
                Flexible(
                  child: scroll
                      ? SingleChildScrollView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, child: body)
                      : body,
                ),
              ],
            ),
          ),
        );
      },
    );

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool danger = false,
}) async =>
    await showAppSheet<bool>(
      context,
      title: title,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(body, style: context.t.body.copyWith(color: context.c.textMuted)),
          const SizedBox(height: Space.xl),
          AppButton(action, kind: danger ? ButtonKind.danger : ButtonKind.primary, onTap: () => Navigator.pop(context, true)),
          const SizedBox(height: Space.sm),
          AppButton(tr('Cancel'), kind: ButtonKind.ghost, onTap: () => Navigator.pop(context, false)),
        ],
      ),
    ) ??
    false;

final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey();

/// Messages of a tutorial stay inside it, and disappear with it.
final GlobalKey<ScaffoldMessengerState> practiceMessengerKey = GlobalKey();

/// Short message with an optional action (usually Undo).
void toast(String message, {String? action, VoidCallback? onAction}) {
  final m = practiceMessengerKey.currentState ?? messengerKey.currentState;
  if (m == null) return;
  final context = m.context;
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.c.surfaceRaised,
        elevation: 0,
        duration: const Duration(seconds: 4),
        persist: false,
        margin: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: context.c.line),
        ),
        content: Text(message, style: context.t.label),
        action: action == null ? null : SnackBarAction(label: action, textColor: context.c.primaryText, onPressed: onAction!),
      ),
    );
}

void toastError(Object error) {
  Feedbacks.warn();
  toast(error is String ? error : tr('Something went wrong. Nothing was changed.'));
}

/// Loading placeholder, only for waits a person can notice.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height = 64});
  final double height;
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Motion.celebration)..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
    child: Container(
      height: widget.height,
      decoration: BoxDecoration(color: context.c.surface, borderRadius: BorderRadius.circular(Radii.lg)),
    ),
  );
}

/// Details that few people need, closed until asked for.
class MoreFold extends StatefulWidget {
  const MoreFold({super.key, required this.children});
  final List<Widget> children;
  @override
  State<MoreFold> createState() => _MoreFoldState();
}

class _MoreFoldState extends State<MoreFold> {
  var open = false;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppButton(
        open ? tr('Fewer details') : tr('More details'),
        icon: open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
        kind: ButtonKind.ghost,
        onTap: () => setState(() => open = !open),
      ),
      if (open) ...widget.children,
    ],
  );
}

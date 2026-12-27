import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoTheme, CupertinoThemeData, CupertinoTextThemeData;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Durations;

import '../design/theme.dart';
import '../i18n/tr.dart';
import '../motion/motion.dart';
import '../sound/feedback.dart';
import 'buttons.dart';
import 'layout.dart';

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.number = false,
    this.decimal = false,
    this.maxLength,
    this.focusNode,
    this.action,
    this.suffix,
  });
  final TextEditingController? controller;
  final String? label, hint, suffix;
  final ValueChanged<String>? onChanged, onSubmitted;
  final bool autofocus, number, decimal;
  final int? maxLines, minLines, maxLength;
  final FocusNode? focusNode;
  final TextInputAction? action;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    OutlineInputBorder border(Color color, [double w = 1.5]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.md),
      borderSide: BorderSide(color: color, width: w),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
            child: ExcludeSemantics(child: Text(label!, style: context.t.caption)),
          ),
        // A node of its own, otherwise it takes in the text around it.
        Semantics(
          container: true,
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            maxLines: maxLines,
            minLines: minLines,
            maxLength: maxLength,
            textInputAction: action,
            keyboardType: number || decimal
                ? TextInputType.numberWithOptions(decimal: decimal)
                : (maxLines == 1 ? TextInputType.text : TextInputType.multiline),
            inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
            textCapitalization: TextCapitalization.sentences,
            style: context.t.body,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: context.t.body.copyWith(color: c.textFaint),
              suffixText: suffix,
              suffixStyle: context.t.secondary,
              counterText: '',
              filled: true,
              fillColor: c.surfaceSunken,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              border: border(Colors.transparent),
              enabledBorder: border(Colors.transparent),
              focusedBorder: border(c.primary, 2),
            ),
          ),
        ),
      ],
    );
  }
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged, required this.label});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    void flip() {
      Feedbacks.select();
      onChanged!(!value);
    }

    return Semantics(
      enabled: onChanged != null,
      toggled: value,
      label: label,
      excludeSemantics: true,
      onTap: onChanged == null ? null : flip,
      child: Pressable(
        scale: 0.95,
        onTap: onChanged == null ? null : flip,
        child: SizedBox(
          height: 44,
          width: 54,
          child: Center(
            child: AnimatedContainer(
              duration: Motion.quick,
              width: 52,
              height: 31,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? c.primary : c.lineStrong.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: AnimatedAlign(
                duration: Motion.of(context, Motion.standard),
                curve: Motion.settleCurve,
                alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: Container(
                  width: 25,
                  height: 25,
                  decoration: BoxDecoration(color: value ? c.onPrimary : c.surface, shape: BoxShape.circle),
                  child: AnimatedOpacity(
                    duration: Motion.quick,
                    opacity: value ? 1 : 0,
                    child: Icon(LucideIcons.check, size: 15, color: c.primary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.title, this.detail, required this.value, required this.onChanged, this.icon});
  final String title;
  final String? detail;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final flip = onChanged == null
        ? null
        : () {
            Feedbacks.select();
            onChanged!(!value);
          };
    // One element for VoiceOver: name, state and explanation together.
    return Semantics(
      container: true,
      excludeSemantics: true,
      enabled: flip != null,
      toggled: value,
      label: title,
      hint: detail,
      onTap: flip,
      child: ListRow(
        title: title,
        detail: detail,
        icon: icon,
        onTap: flip,
        trailing: AppSwitch(value: value, onChanged: onChanged, label: title),
      ),
    );
  }
}

/// Minus, value, plus.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.step = 1,
    this.min = 0,
    this.max = 9999,
    this.format,
    required this.label,
  });
  final num value, step, min, max;
  final ValueChanged<num> onChanged;
  final String Function(num)? format;
  final String label;
  @override
  Widget build(BuildContext context) {
    final f = format ?? (v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
    Widget btn(IconData i, num next, String l) =>
        AppIconButton(i, label: l, filled: true, onTap: next < min || next > max ? null : () => onChanged(next));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(LucideIcons.minus, value - step, tr('Decrease {what}', {'what': label})),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 72),
          child: AnimatedNumber(
            value,
            format: f,
            duration: Motion.standard,
            textAlign: TextAlign.center,
            style: context.t.bodyStrong.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        btn(LucideIcons.plus, value + step, tr('Increase {what}', {'what': label})),
      ],
    );
  }
}

/// Weekday picker. Monday = 1.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({super.key, required this.value, required this.onChanged});
  final List<int> value;
  final ValueChanged<List<int>> onChanged;
  @override
  Widget build(BuildContext context) {
    final names = [tr('Monday'), tr('Tuesday'), tr('Wednesday'), tr('Thursday'), tr('Friday'), tr('Saturday'), tr('Sunday')];
    final short = [tr('Mon'), tr('Tue'), tr('Wed'), tr('Thu'), tr('Fri'), tr('Sat'), tr('Sun')];
    final c = context.c;
    return Row(
      children: [
        for (var d = 1; d <= 7; d++)
          Expanded(
            child: Pressable(
              semanticLabel: names[d - 1],
              excludeChildSemantics: true,
              selected: value.contains(d),
              onTap: () {
                Feedbacks.select();
                onChanged(value.contains(d) ? (value.where((x) => x != d).toList()) : ([...value, d]..sort()));
              },
              child: AnimatedContainer(
                duration: Motion.quick,
                height: 46,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: value.contains(d) ? c.primary : c.surfaceSunken, borderRadius: BorderRadius.circular(12)),
                child: FittedBox(
                  child: Text(
                    short[d - 1],
                    style: context.t.caption.copyWith(color: value.contains(d) ? c.onPrimary : c.textMuted, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Clock time in minutes from midnight.
Future<int?> pickTime(BuildContext context, {required String title, required int initial}) {
  var v = initial;
  return showAppSheet<int>(
    context,
    title: title,
    scroll: false,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 200,
          child: CupertinoTheme(
            data: CupertinoThemeData(textTheme: CupertinoTextThemeData(dateTimePickerTextStyle: context.t.headline)),
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
              initialDateTime: DateTime(2024, 1, 15, initial ~/ 60 % 24, initial % 60),
              onDateTimeChanged: (d) => v = d.hour * 60 + d.minute,
            ),
          ),
        ),
        const SizedBox(height: Space.lg),
        AppButton(tr('Set time'), onTap: () => Navigator.pop(context, v)),
      ],
    ),
  );
}

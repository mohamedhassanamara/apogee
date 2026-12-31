import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui.dart';
import '../features/game/celebrations.dart';
import 'lock.dart';
import 'providers.dart';
import 'router.dart';

/// English for now. Tests use Arabic to check the mirrored layout.
final localeProvider = Provider((_) => 'en');

class ApogeeApp extends ConsumerWidget {
  const ApogeeApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(settingsProvider.select((s) => s.text('theme')));
    final accent = ref.watch(accentProvider).value;
    ref.listen(settingsProvider, (_, s) {
      Feedbacks.hapticsOn = s.flag('haptics');
      Feedbacks.soundsOn = s.flag('sounds');
    });
    return MaterialApp.router(
      title: 'Apogee',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: buildTheme(Brightness.light, accent: accent),
      darkTheme: buildTheme(Brightness.dark, accent: accent),
      themeMode: ThemeMode.values.byName(theme ?? 'system'),
      themeAnimationDuration: Motion.emphasized,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
      locale: Locale(ref.watch(localeProvider)),
      builder: (context, child) => AnnotatedRegion(
        // Follows the theme of the app, which may differ from the one of the system.
        value: Theme.of(context).brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        // Celebrations and the lock lie above every page. Without a Material of their own, their text gets yellow lines.
        child: Material(
          type: MaterialType.transparency,
          child: AppRoot(
            navigator: ref.watch(rootKeyProvider),
            child: LockLayer(child: CelebrationLayer(child: child!)),
          ),
        ),
      ),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

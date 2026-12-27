import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui.dart';
import '../features/game/celebrations.dart';
import 'lock.dart';
import 'providers.dart';
import 'router.dart';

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
      locale: const Locale('en'),
      builder: (_, child) => LockLayer(child: CelebrationLayer(child: child!)),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

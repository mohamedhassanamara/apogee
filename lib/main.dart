import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/screen_service.dart';
import 'app/services.dart';
import 'core/ui.dart';
import 'platform/boot.dart';
import 'platform/device.dart';
import 'platform/screen_time.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  I18n.load('en', await rootBundle.loadString('assets/i18n/en.json'));
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const ['Figtree', 'Bricolage Grotesque'], await rootBundle.loadString('assets/licenses/fonts.txt'));
  });
  final app = await openApp();
  Feedbacks.hapticsOn = app.settings.current.flag('haptics');
  Feedbacks.soundsOn = app.settings.current.flag('sounds');
  DayKeeper(app);
  Feedbacks.player = (s) => Device.sfx(s.name);
  final container = ProviderContainer(
    overrides: [appProvider.overrideWithValue(app), screenProviderChoice.overrideWithValue(await ScreenTimeProvider.choose())],
  );
  // The bought theme is there from the first frame.
  await container.read(accentProvider.future);
  runApp(UncontrolledProviderScope(container: container, child: const ApogeeApp()));
  await container.read(servicesProvider).start();
}

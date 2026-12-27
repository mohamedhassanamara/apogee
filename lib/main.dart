import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/ui.dart';
import 'platform/boot.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  I18n.load('en', await rootBundle.loadString('assets/i18n/en.json'));
  final app = await openApp();
  Feedbacks.hapticsOn = app.settings.current.flag('haptics');
  Feedbacks.soundsOn = app.settings.current.flag('sounds');
  DayKeeper(app);
  runApp(ProviderScope(overrides: [appProvider.overrideWithValue(app)], child: const ApogeeApp()));
}

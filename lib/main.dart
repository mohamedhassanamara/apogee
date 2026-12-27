import 'core/ui.dart';
import 'features/dev/gallery.dart';

void main() => runApp(const _G());

class _G extends StatefulWidget {
  const _G();
  @override
  State<_G> createState() => _GState();
}

class _GState extends State<_G> {
  bool dark = true;
  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: buildTheme(dark ? Brightness.dark : Brightness.light),
    themeAnimationDuration: Motion.emphasized,
    home: DesignGallery(onToggleTheme: () => setState(() => dark = !dark)),
  );
}

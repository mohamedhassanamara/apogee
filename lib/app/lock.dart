import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../core/ui.dart';
import 'providers.dart';

/// Asks iOS who is holding the phone. The passcode always works as the second way in.
class Guard {
  final _auth = LocalAuthentication();

  /// False without a passcode on the phone: then there is nothing to check against.
  Future<bool> available() => _auth.isDeviceSupported();

  Future<bool> check(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
    } on LocalAuthException catch (e) {
      // Without a passcode nobody could ever open the app again, so it opens.
      return e.code == LocalAuthExceptionCode.noCredentialsSet;
    }
  }
}

final guardProvider = Provider((_) => Guard());

class LockState {
  const LockState({this.locked = false, this.covered = false, this.asking = false});
  final bool locked;

  /// Hides the content in the app switcher.
  final bool covered, asking;
}

final lockProvider = NotifierProvider<AppLock, LockState>(AppLock.new);

class AppLock extends Notifier<LockState> {
  @override
  LockState build() {
    final app = ref.watch(appProvider);
    bool on() => app.settings.current.flag('faceId');
    final life = AppLifecycleListener(
      onInactive: () => on() ? state = LockState(locked: state.locked, covered: true, asking: state.asking) : null,
      onHide: () => on() ? state = LockState(locked: true, covered: true, asking: state.asking) : null,
      onResume: () {
        state = LockState(locked: state.locked, asking: state.asking);
        if (state.locked) unlock();
      },
    );
    ref.onDispose(life.dispose);
    if (on()) Future.microtask(unlock);
    return LockState(locked: on());
  }

  Future<void> unlock() async {
    if (!state.locked || state.asking) return;
    state = const LockState(locked: true, asking: true);
    var ok = false;
    try {
      ok = await ref.read(guardProvider).check(tr('Open Apogee'));
    } finally {
      state = LockState(locked: !ok);
    }
  }
}

class LockLayer extends ConsumerWidget {
  const LockLayer({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(lockProvider), hidden = s.locked || s.covered;
    return Stack(
      children: [
        ExcludeSemantics(
          excluding: hidden,
          child: ExcludeFocus(excluding: hidden, child: child),
        ),
        if (hidden)
          Positioned.fill(
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.satellite, size: 44, color: context.c.primary),
                      const SizedBox(height: Space.lg),
                      Text('Apogee', style: context.t.title),
                      if (s.locked && !s.covered) ...[
                        const SizedBox(height: Space.xl),
                        AppButton(tr('Unlock'), icon: LucideIcons.lockOpen, busy: s.asking, onTap: ref.read(lockProvider.notifier).unlock),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

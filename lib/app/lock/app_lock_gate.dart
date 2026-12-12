import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/security/presentation/providers/biometric_lock_providers.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Covers the whole app with a lock screen while [appLockProvider] is true,
/// and asks for biometrics as soon as it appears. Set as `MaterialApp`'s
/// `builder`, so it sits above every route.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget? child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  late final AppLifecycleListener _lifecycle;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(appLockProvider.notifier).onHidden(),
      onShow: () => ref.read(appLockProvider.notifier).onShown(),
    );
    if (ref.read(appLockProvider)) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final reason = context.l10n.appLockReason;
    setState(() => _error = null);
    try {
      await ref.read(appLockProvider.notifier).unlock(reason: reason);
    } catch (error) {
      if (mounted) setState(() => _error = appErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(appLockProvider, (previous, locked) {
      if (locked && previous != true) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    });
    final locked = ref.watch(appLockProvider);
    return Stack(
      children: [
        // The app stays built (and keeps its state) under the lock screen,
        // but can't be reached by touch or by accessibility services.
        ExcludeSemantics(
          excluding: locked,
          child: IgnorePointer(ignoring: locked, child: widget.child ?? const SizedBox.shrink()),
        ),
        if (locked) _LockScreen(error: _error, onUnlock: _unlock),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.error, required this.onUnlock});

  final String? error;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Positioned.fill(
      child: Material(
        color: context.colors.surface,
        child: SafeArea(
          child: Padding(
            padding: AppSpacing.pagePadding,
            child: Column(
              children: [
                const Spacer(),
                const TintedIcon(icon: Symbols.lock_rounded, size: 72.0),
                const SizedBox(height: AppSpacing.section),
                Text(l10n.appLockTitle, style: context.headingStyle, textAlign: TextAlign.center),
                const SizedBox(height: 4.0),
                Text(
                  error ?? l10n.appLockBody,
                  textAlign: TextAlign.center,
                  style: context.bodyText.copyWith(color: error == null ? context.muted : context.colors.error),
                ),
                const Spacer(),
                AppButton(label: l10n.appLockUnlock, onPressed: onUnlock),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

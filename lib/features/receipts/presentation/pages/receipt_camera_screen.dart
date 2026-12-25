import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/preferences/presentation/providers/preferences_providers.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/receipts/presentation/providers/receipt_providers.dart';
import 'package:fundsy/features/receipts/presentation/widgets/receipt_text_dialog.dart';
import 'package:fundsy/features/transactions/presentation/routing/transaction_prefill.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Takes a photo of a receipt (or picks one from the gallery), reads its text
/// on the device and shows it ([confirmReceiptText]). On Confirm the text is
/// turned into transaction details (`ScanReceipt`: on the device, the
/// server's AI only for what that missed). Pops with a [TransactionPrefill] for the new transaction form, or with
/// nothing when the user closes it. Works offline.
class ReceiptCameraScreen extends ConsumerStatefulWidget {
  const ReceiptCameraScreen({super.key});

  @override
  ConsumerState<ReceiptCameraScreen> createState() => _ReceiptCameraScreenState();
}

enum _CameraProblem { permissionDenied, unavailable }

class _ReceiptCameraScreenState extends ConsumerState<ReceiptCameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  _CameraProblem? _problem;
  bool _starting = false;
  bool _busy = false;

  /// Off, flash when taking the photo, or the light kept on. Kept while the
  /// camera is reopened (after the gallery or the background).
  FlashMode _flash = FlashMode.off;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  // The camera is released while the app is in the background (or the
  // gallery is open) and reopened when it comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (state == AppLifecycleState.inactive) {
      if (controller == null || !controller.value.isInitialized) return;
      _controller = null;
      controller.dispose();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed && controller == null) {
      _startCamera();
    }
  }

  Future<void> _startCamera() async {
    if (_starting) return;
    _starting = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _setProblem(_CameraProblem.unavailable);
        return;
      }
      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(camera, ResolutionPreset.high, enableAudio: false);
      try {
        await controller.initialize();
      } catch (_) {
        await controller.dispose();
        rethrow;
      }
      if (!mounted) {
        await controller.dispose();
        return;
      }
      if (_flash != FlashMode.off) {
        try {
          await controller.setFlashMode(_flash);
        } on CameraException {
          _flash = FlashMode.off;
        }
      }
      setState(() {
        _controller = controller;
        _problem = null;
      });
    } on CameraException catch (error) {
      _setProblem(switch (error.code) {
        'CameraAccessDenied' ||
        'CameraAccessDeniedWithoutPrompt' ||
        'CameraAccessRestricted' => _CameraProblem.permissionDenied,
        _ => _CameraProblem.unavailable,
      });
    } catch (_) {
      _setProblem(_CameraProblem.unavailable);
    } finally {
      _starting = false;
    }
  }

  /// Off → flash when taking the photo → light kept on → off.
  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final next = switch (_flash) {
      FlashMode.off => FlashMode.always,
      FlashMode.always => FlashMode.torch,
      _ => FlashMode.off,
    };
    try {
      await controller.setFlashMode(next);
      if (mounted) setState(() => _flash = next);
    } on CameraException {
      if (mounted) _showError(context.l10n.flashUnavailable);
    }
  }

  void _setProblem(_CameraProblem problem) {
    if (mounted) setState(() => _problem = problem);
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || controller.value.isTakingPicture) return;
    setState(() => _busy = true);
    try {
      final photo = await controller.takePicture();
      await _scan(photo.path, deleteAfter: true);
    } on CameraException {
      if (mounted) _finishWithError(context.l10n.cameraUnavailable);
    }
  }

  Future<void> _pickFromGallery() async {
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    } on PlatformException {
      if (mounted) _showError(context.l10n.galleryUnavailable);
      return;
    }
    if (picked == null || !mounted) return;
    setState(() => _busy = true);
    await _scan(picked.path, deleteAfter: false);
  }

  Future<void> _scan(String path, {required bool deleteAfter}) async {
    try {
      final scan = await ref.read(scanReceiptProvider.future);
      final text = await scan.readText(path);
      if (!mounted) return;
      // Shows what the phone's text recognition read; nothing is filled in
      // until the user confirms it. Cancel goes back to the camera.
      setState(() => _busy = false);
      if (!await confirmReceiptText(context, text) || !mounted) return;
      setState(() => _busy = true);
      final accounts = await ref.read(accountsProvider.future);
      final categories = await ref.read(categoriesProvider.future);
      final result = await scan.interpret(
        text,
        accounts: accounts,
        categories: categories,
        languageCode: ref.read(preferencesProvider).language.code,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.receiptScanned)));
      context.pop(_prefillOf(result));
    } catch (error, stackTrace) {
      // The message shown is generic for unexpected errors, so debug builds
      // log the real one (type, details and where it was thrown).
      if (kDebugMode) {
        debugPrint('Receipt scan failed (${error.runtimeType}): $error');
        debugPrintStack(stackTrace: stackTrace, label: 'Receipt scan stack');
      }
      if (mounted) _finishWithError(_errorMessage(error));
    } finally {
      // Photos the camera took are temporary; gallery photos are the user's.
      if (deleteAfter) {
        File(path).delete().ignore();
      }
    }
  }

  static TransactionPrefill _prefillOf(ReceiptInterpretation result) => TransactionPrefill(
    type: result.type,
    occurredAt: result.occurredAt,
    accountId: result.accountId,
    categoryId: result.categoryId,
    description: result.description,
    amount: result.amount == null ? null : TransactionPrefill.amountText(result.amount!),
  );

  String _errorMessage(Object error) => switch (error) {
    ServiceUnavailableException(offline: true) => context.l10n.errorNoInternet,
    ServiceUnavailableException() => context.l10n.errorServerUnavailable,
    _ => appErrorMessage(context, error),
  };

  void _finishWithError(String message) {
    if (!mounted) return;
    setState(() => _busy = false);
    _showError(message);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;
    const foreground = AppColors.onDarkSurface;

    final Widget preview;
    if (ready) {
      preview = Center(child: CameraPreview(controller));
    } else if (_problem != null) {
      preview = _CameraMessage(
        icon: _problem == _CameraProblem.permissionDenied
            ? Symbols.no_photography_rounded
            : Symbols.videocam_off_rounded,
        message: _problem == _CameraProblem.permissionDenied ? l10n.cameraPermissionDenied : l10n.cameraUnavailable,
      );
    } else {
      preview = Center(child: CircularProgressIndicator(color: context.accent));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.darkScaffoldBackground,
        appBar: AppBar(
          backgroundColor: AppColors.darkScaffoldBackground,
          foregroundColor: foreground,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          leading: IconButton(
            tooltip: l10n.commonClose,
            onPressed: _busy ? null : () => context.pop(),
            icon: const Icon(Symbols.close_rounded, color: foreground),
          ),
          actions: [
            if (ready)
              IconButton(
                tooltip: switch (_flash) {
                  FlashMode.always => l10n.flashOn,
                  FlashMode.torch => l10n.flashTorch,
                  _ => l10n.flashOff,
                },
                onPressed: _busy ? null : _toggleFlash,
                icon: Icon(
                  switch (_flash) {
                    FlashMode.always => Symbols.flash_on_rounded,
                    FlashMode.torch => Symbols.flashlight_on_rounded,
                    _ => Symbols.flash_off_rounded,
                  },
                  fill: _flash == FlashMode.off ? 0.0 : 1.0,
                  color: _flash == FlashMode.off ? foreground : context.accent,
                ),
              ),
            const SizedBox(width: 8.0),
          ],
          title: Text(
            l10n.scanReceipt,
            style: (AppBarTheme.of(context).titleTextStyle ?? context.textStyles.titleMedium!).copyWith(
              color: foreground,
            ),
          ),
        ),
        body: Stack(
          children: [
            Positioned.fill(child: preview),
            Positioned(
              top: 16.0,
              left: 24.0,
              right: 24.0,
              child: _Banner(icon: Symbols.receipt_long_rounded, text: l10n.scanReceiptHint),
            ),
            Positioned(
              left: 0.0,
              right: 0.0,
              bottom: 0.0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 32.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _GalleryButton(tooltip: l10n.openGallery, onPressed: _busy ? null : _pickFromGallery),
                        ),
                      ),
                      _CaptureButton(tooltip: l10n.capturePhoto, onPressed: ready && !_busy ? _capture : null),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ),
              ),
            ),
            if (_busy) Positioned.fill(child: _ScanningOverlay(text: l10n.readingReceipt)),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Icon(icon, size: 20.0, color: AppColors.onDarkSurface),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(text, style: context.bodyText.copyWith(color: AppColors.onDarkSurface)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraMessage extends StatelessWidget {
  const _CameraMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48.0, color: AppColors.onDarkSurfaceVariant),
            const SizedBox(height: 16.0),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium!.copyWith(color: AppColors.onDarkSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom left: opens the gallery.
class _GalleryButton extends StatelessWidget {
  const _GalleryButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.darkSurface,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 56.0,
            child: Icon(
              Symbols.photo_library_rounded,
              color: AppColors.onDarkSurface.withValues(alpha: enabled ? 1.0 : 0.38),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom center: takes the photo. A white disc inside a ring.
class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final opacity = onPressed != null ? 1.0 : 0.38;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        child: GestureDetector(
          onTap: onPressed,
          child: Container(
            width: 76.0,
            height: 76.0,
            padding: const EdgeInsets.all(6.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.onDarkSurface.withValues(alpha: opacity), width: 4.0),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface.withValues(alpha: opacity),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanningOverlay extends StatelessWidget {
  const _ScanningOverlay({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.scrim.withValues(alpha: 0.72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: context.accent),
            const SizedBox(height: 24.0),
            Text(
              text,
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium!.copyWith(
                color: AppColors.onDarkSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

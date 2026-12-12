import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/app/themes/app_themes.dart';

/// Brightness-aware colors that follow `lib/app/themes/`.
///
/// The brand color is the light blue `AppColors.primary` (2026-12-11):
/// [accent] fills, borders and indicators with it in both themes, and
/// [accentForeground] is the brand color for text and icons drawn on
/// surfaces (the darker `primaryDark` in light mode, where the light blue is
/// too faint to read). Widgets use these getters instead of hardcoding
/// colors.
extension AppStyle on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// The brand light blue: fills (buttons, selected segments, the FAB,
  /// today's date), focused borders, tab indicators, spinners, cursors and
  /// tints.
  Color get accent => AppColors.primary;

  /// Text and icons on an [accent] fill: the deep brand blue.
  Color get onAccent => AppColors.onPrimary;

  /// The brand color for text and icons on the scaffold or a card (links,
  /// text buttons, tab labels, outlined buttons, tinted icons):
  /// `primaryDark` in light mode, the light blue in dark mode.
  Color get accentForeground => isDark ? AppColors.primary : AppColors.primaryDark;

  /// Background of primary buttons (`AppButton`, the money bag's Fund) and
  /// selected segments: the brand light blue.
  Color get primaryButton => accent;

  /// Text and icons on [primaryButton].
  Color get onPrimaryButton => onAccent;

  /// A disabled filled button: a neutral gray fill, clearly not the brand
  /// blue, so it doesn't look tappable (Material's 12% on-surface).
  Color get disabledButton => colors.onSurface.withValues(alpha: 0.12);

  /// Text and icons on [disabledButton] (Material's 38% on-surface).
  Color get onDisabledButton => colors.onSurface.withValues(alpha: 0.38);

  /// Wraps a date, date range or time picker in the brand colors. Pass it as
  /// the picker's `builder`.
  Widget pickerTheme(Widget? child) {
    final theme = Theme.of(this);
    final container = AppColors.primary.withValues(alpha: isDark ? 0.3 : 0.25);
    final onContainer = isDark ? AppColors.primary : AppColors.onPrimary;
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          primaryContainer: container,
          onPrimaryContainer: onContainer,
          secondaryContainer: container,
          onSecondaryContainer: onContainer,
          tertiaryContainer: container,
          onTertiaryContainer: onContainer,
        ),
        // OK / Cancel: the light blue is too faint to read as text on a light
        // dialog.
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: accentForeground,
            textStyle: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ),
      child: child ?? const SizedBox.shrink(),
    );
  }

  /// Secondary text and inactive icons.
  Color get muted => isDark ? AppColors.onDarkSurfaceVariant : AppColors.onSurfaceVariant;

  /// Borders and dividers.
  Color get outline => isDark ? AppColors.onDarkSurfaceVariant2 : AppColors.onSurfaceVariant2;

  /// Cards that sit on the scaffold background.
  Color get card => Theme.of(this).colorScheme.surface;

  /// The fill of borderless form fields (text boxes, dropdowns, pickers,
  /// radio cards, switch rows). In light mode the card color is almost the
  /// scaffold's, so fields use a slightly darker shade of the scaffold.
  Color get fieldFill => isDark
      ? Theme.of(this).colorScheme.surface
      : HSLColor.fromColor(AppColors.scaffoldBackground).withLightness(0.93).toColor();

  /// A selected radio card: a light-blue tint over [fieldFill].
  Color get selectedFieldFill => Color.alphaBlend(accent.withValues(alpha: isDark ? 0.24 : 0.28), fieldFill);

  /// The theme's money amount colors.
  AmountColors get amountColors =>
      Theme.of(this).extension<AmountColors>() ?? (isDark ? AmountColors.dark : AmountColors.light);

  /// Credited amounts (money in): green.
  Color get creditColor => amountColors.credit;

  /// Debited amounts (money out): red.
  Color get debitColor => amountColors.debit;

  /// A transfer shown as a single amount: the primary color.
  Color get transferColor => amountColors.transfer;

  /// [debitColor] for money out, [creditColor] for money in.
  Color signedAmountColor({required bool isDebit}) => isDebit ? debitColor : creditColor;
}

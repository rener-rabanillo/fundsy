import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/app/themes/app_typography.dart';
import 'package:fundsy/app/themes/app_components.dart';

abstract final class AppTheme {
  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
    ),
    textTheme: AppTypography.typography,
    scaffoldBackgroundColor: AppColors.scaffoldBackground,
    appBarTheme: AppComponents.appBarThemeData,
    floatingActionButtonTheme: AppComponents.floatingActionButtonThemeData,
    iconTheme: AppComponents.iconThemeData,
    navigationBarTheme: AppComponents.navigationBarThemeData,
    extensions: const [AmountColors.light],
  );

  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.darkSurface,
      onSurface: AppColors.onDarkSurface,
      onSurfaceVariant: AppColors.onDarkSurfaceVariant,
    ),
    textTheme: AppTypography.typography,
    scaffoldBackgroundColor: AppColors.darkScaffoldBackground,
    appBarTheme: AppComponents.darkAppBarThemeData,
    floatingActionButtonTheme: AppComponents.darkFloatingActionButtonThemeData,
    iconTheme: AppComponents.darkIconThemeData,
    navigationBarTheme: AppComponents.darkNavigationBarThemeData,
    extensions: const [AmountColors.dark],
  );
}

/// Colors of money amounts: [credit] (money in) is green, [debit] (money out)
/// is red, and a [transfer] shown as one amount is the brand blue (the
/// darker `primaryDark` in light mode, so it's readable).
/// Read them with `context.creditColor`, `debitColor` and `transferColor`.
@immutable
final class AmountColors extends ThemeExtension<AmountColors> {
  const AmountColors({required this.credit, required this.debit, required this.transfer});

  static const light = AmountColors(credit: AppColors.credit, debit: AppColors.debit, transfer: AppColors.primaryDark);
  static const dark = AmountColors(credit: AppColors.credit, debit: AppColors.debit, transfer: AppColors.primary);

  final Color credit;
  final Color debit;
  final Color transfer;

  @override
  AmountColors copyWith({Color? credit, Color? debit, Color? transfer}) =>
      AmountColors(credit: credit ?? this.credit, debit: debit ?? this.debit, transfer: transfer ?? this.transfer);

  @override
  AmountColors lerp(AmountColors? other, double t) {
    if (other == null) return this;
    return AmountColors(
      credit: Color.lerp(credit, other.credit, t)!,
      debit: Color.lerp(debit, other.debit, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
    );
  }
}

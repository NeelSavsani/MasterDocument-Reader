import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Centralized Light Mode & Dark Mode theme architecture built exclusively from
/// the colors declared in [AppColors].
abstract final class AppTheme {
  // Backward-compatible Dark Mode defaults used when no BuildContext is bound.
  static const Color mainBackground = AppColors.mainBackground;
  static const Color cardBackground = AppColors.cardBackground;
  static const Color lightBackground = AppColors.dayMainBackground;
  static const Color lightCardBackground = AppColors.dayCardBackground;
  static const Color primaryBlue = AppColors.selectedBlue;
  static const Color primaryText = AppColors.textWhite;
  static const Color lightPrimaryText = AppColors.textBlack;
  static const Color secondaryText = AppColors.mainGrey;
  static const Color errorColor = AppColors.pdfHeader;

  static final Color dividerColor = AppColors.mainGrey.withValues(alpha: 0.25);
  static final Color lightDividerColor =
      AppColors.mainGrey.withValues(alpha: 0.22);
  static final Color subtleBorder = AppColors.textWhite.withValues(alpha: 0.08);
  static final Color lightSubtleBorder =
      AppColors.mainGrey.withValues(alpha: 0.22);
  static const Color disabledForeground = AppColors.mainGrey;
  static final Color barrierScrim = AppColors.textBlack.withValues(alpha: 0.54);

  static const SystemUiOverlayStyle systemUiOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: AppColors.mainBackground,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  );

  static const SystemUiOverlayStyle lightSystemUiOverlayStyle =
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarColor: AppColors.dayMainBackground,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      );

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color backgroundOf(BuildContext context) =>
      isDark(context) ? AppColors.mainBackground : AppColors.dayMainBackground;

  static Color cardOf(BuildContext context) =>
      isDark(context) ? AppColors.cardBackground : AppColors.dayCardBackground;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? AppColors.textWhite : AppColors.textBlack;

  static Color textMutedOf(BuildContext context) => isDark(context)
      ? AppColors.textWhite.withValues(alpha: 0.72)
      : AppColors.textBlack.withValues(alpha: 0.72);

  static Color textSubtleOf(BuildContext context) => isDark(context)
      ? AppColors.textWhite.withValues(alpha: 0.54)
      : AppColors.mainGrey;

  static Color textSecondaryOf(BuildContext context) => AppColors.mainGrey;

  static Color dividerOf(BuildContext context) =>
      isDark(context) ? dividerColor : lightDividerColor;

  static Color borderOf(BuildContext context) => isDark(context)
      ? subtleBorder
      : lightSubtleBorder;

  static Color subtleFillOf(BuildContext context) => isDark(context)
      ? AppColors.textWhite.withValues(alpha: 0.08)
      : AppColors.textBlack.withValues(alpha: 0.06);

  static Color outlineOf(BuildContext context) => isDark(context)
      ? AppColors.textWhite.withValues(alpha: 0.28)
      : AppColors.mainGrey.withValues(alpha: 0.45);

  static SystemUiOverlayStyle overlayStyleOf(
    BuildContext context, {
    Color? statusBarColor,
    Brightness? statusBarIconBrightness,
  }) {
    final dark = isDark(context);
    final bg = backgroundOf(context);
    final effectiveStatusColor = statusBarColor ?? Colors.transparent;
    final iconBrightness =
        statusBarIconBrightness ??
        (dark ? Brightness.light : Brightness.dark);
    return SystemUiOverlayStyle(
      statusBarColor: effectiveStatusColor,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: iconBrightness == Brightness.light
          ? Brightness.dark
          : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: bg,
      systemNavigationBarIconBrightness:
          dark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData get darkTheme => _buildTheme(brightness: Brightness.dark);

  static ThemeData get lightTheme => _buildTheme(brightness: Brightness.light);

  static ThemeData _buildTheme({required Brightness brightness}) {
    final isDarkMode = brightness == Brightness.dark;
    final base = isDarkMode
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    final bg =
        isDarkMode ? AppColors.mainBackground : AppColors.dayMainBackground;
    final card =
        isDarkMode ? AppColors.cardBackground : AppColors.dayCardBackground;
    final onBg = isDarkMode ? AppColors.textWhite : AppColors.textBlack;
    final divider = isDarkMode ? dividerColor : lightDividerColor;
    final overlayStyle = isDarkMode
        ? systemUiOverlayStyle
        : lightSystemUiOverlayStyle;

    final colorScheme = isDarkMode
        ? ColorScheme.dark(
            primary: primaryBlue,
            onPrimary: AppColors.textWhite,
            primaryContainer: card,
            onPrimaryContainer: onBg,
            secondary: primaryBlue,
            onSecondary: AppColors.textWhite,
            secondaryContainer: card,
            onSecondaryContainer: onBg,
            surface: bg,
            onSurface: onBg,
            onSurfaceVariant: secondaryText,
            surfaceContainerLowest: bg,
            surfaceContainerLow: bg,
            surfaceContainer: card,
            surfaceContainerHigh: card,
            surfaceContainerHighest: card,
            error: errorColor,
            onError: AppColors.textWhite,
            outline: secondaryText,
            outlineVariant: divider,
            scrim: AppColors.textBlack,
            shadow: AppColors.textBlack,
          )
        : ColorScheme.light(
            primary: primaryBlue,
            onPrimary: AppColors.textWhite,
            primaryContainer: card,
            onPrimaryContainer: onBg,
            secondary: primaryBlue,
            onSecondary: AppColors.textWhite,
            secondaryContainer: card,
            onSecondaryContainer: onBg,
            surface: bg,
            onSurface: onBg,
            onSurfaceVariant: secondaryText,
            surfaceContainerLowest: bg,
            surfaceContainerLow: bg,
            surfaceContainer: card,
            surfaceContainerHigh: card,
            surfaceContainerHighest: card,
            error: errorColor,
            onError: AppColors.textWhite,
            outline: secondaryText,
            outlineVariant: divider,
            scrim: AppColors.textBlack,
            shadow: AppColors.textBlack,
          );

    return base.copyWith(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      cardColor: card,
      dividerColor: divider,
      hintColor: secondaryText,
      disabledColor: disabledForeground,
      appBarTheme: AppBarTheme(
        backgroundColor: card,
        foregroundColor: onBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: onBg),
        titleTextStyle: TextStyle(
          color: onBg,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        systemOverlayStyle: overlayStyle,
      ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: TextStyle(
          color: onBg,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: TextStyle(color: onBg, fontSize: 14, height: 1.4),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        modalBackgroundColor: card,
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        selectedItemColor: primaryBlue,
        unselectedItemColor: secondaryText,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: onBg, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(card),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
        textStyle: TextStyle(color: onBg),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: card,
        contentTextStyle: TextStyle(color: onBg, fontSize: 14),
        actionTextColor: primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: AppColors.textWhite,
          disabledBackgroundColor: card,
          disabledForegroundColor: disabledForeground,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: AppColors.textWhite,
          disabledBackgroundColor: card,
          disabledForegroundColor: disabledForeground,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onBg,
          disabledForegroundColor: disabledForeground,
          side: const BorderSide(color: secondaryText),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryBlue,
          disabledForegroundColor: disabledForeground,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: onBg,
          disabledForegroundColor: disabledForeground,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(color: secondaryText),
        labelStyle: const TextStyle(color: secondaryText),
        errorStyle: const TextStyle(color: errorColor, fontSize: 12),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: primaryBlue, width: 1.5),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: errorColor),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: errorColor, width: 1.5),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primaryBlue,
        selectionColor: primaryBlue.withValues(alpha: 0.35),
        selectionHandleColor: primaryBlue,
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1),
      listTileTheme: ListTileThemeData(textColor: onBg, iconColor: onBg),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryBlue,
        linearTrackColor: divider,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryBlue,
        thumbColor: primaryBlue,
        inactiveTrackColor: secondaryText.withValues(alpha: 0.35),
        overlayColor: primaryBlue.withValues(alpha: 0.2),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryBlue
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.textWhite),
        side: const BorderSide(color: secondaryText, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? primaryBlue : secondaryText,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.textWhite),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? primaryBlue : secondaryText,
        ),
      ),
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.ubuntu().fontFamily,
        bodyColor: onBg,
        displayColor: onBg,
      ),
    );
  }
}

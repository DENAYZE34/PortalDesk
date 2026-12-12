import 'package:flutter/material.dart';

import '../../mobile/glass/glass.dart';
import 'portal_ui.dart';

/// Windows: the Material theme behind dialogs, menus, tooltips and stock
/// controls, remapped onto the graphite tokens so nothing that the pages do
/// not draw themselves falls back to RustDesk's blue or to pure black.
ThemeData portalDesktopTheme(ThemeData base) {
  final ctl = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(P.rBtn),
      side: BorderSide(color: Glass.edge()));
  final card = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(P.rCard),
      side: BorderSide(color: Glass.edge()));
  OutlineInputBorder input(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(P.rBtn),
      borderSide: BorderSide(color: c));
  const buttonText = TextStyle(
      fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500);
  const buttonSize = Size(64, P.hCtl);
  const buttonPad = EdgeInsets.symmetric(horizontal: P.s16);

  return base.copyWith(
    scaffoldBackgroundColor: Glass.base,
    canvasColor: Glass.base,
    cardColor: Glass.surface,
    dialogBackgroundColor: Glass.surface,
    hoverColor: Glass.fill(0.06),
    focusColor: Glass.fill(0.08),
    dividerColor: Glass.edge(),
    hintColor: Glass.muted,
    colorScheme: base.colorScheme.copyWith(
      primary: Glass.text,
      onPrimary: Glass.base,
      secondary: Glass.text,
      onSecondary: Glass.base,
      surface: Glass.surface,
      onSurface: Glass.text,
      background: Glass.base,
      error: Glass.bad,
    ),
    textTheme: base.textTheme.copyWith(
      titleLarge: P.headline.copyWith(fontSize: 20, height: 28 / 20),
      titleMedium: P.title,
      titleSmall: P.bodyStrong,
      bodyLarge: P.body,
      bodyMedium: P.body,
      bodySmall: P.caption,
      labelLarge: P.bodyStrong,
    ),
    dialogTheme: DialogTheme(
      backgroundColor: Glass.surface,
      elevation: 0,
      shape: card,
      titleTextStyle: P.title,
      contentTextStyle: P.body.copyWith(color: Glass.soft),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Glass.raised,
      elevation: 0,
      textStyle: P.body,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(P.rTile),
          side: BorderSide(color: Glass.edge(0.12))),
    ),
    menuBarTheme: const MenuBarThemeData(
        style: MenuStyle(backgroundColor: MaterialStatePropertyAll(Glass.raised))),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
          color: Glass.raised,
          borderRadius: BorderRadius.circular(P.s8),
          border: Border.all(color: Glass.edge(0.12))),
      textStyle: P.caption.copyWith(color: Glass.text),
      padding: const EdgeInsets.symmetric(horizontal: P.s8, vertical: P.s4),
      waitDuration: const Duration(milliseconds: 400),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Glass.raised,
      isDense: true,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: P.s12, vertical: P.s12),
      hintStyle: P.body.copyWith(color: Glass.muted),
      labelStyle: P.body.copyWith(color: Glass.soft),
      border: input(Glass.edge(0.12)),
      enabledBorder: input(Glass.edge(0.12)),
      focusedBorder: input(Glass.text.withOpacity(0.4)),
      errorBorder: input(Glass.bad.withOpacity(0.6)),
      focusedErrorBorder: input(Glass.bad),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Glass.text,
        foregroundColor: Glass.base,
        disabledBackgroundColor: Glass.fill(0.04),
        disabledForegroundColor: Glass.muted,
        elevation: 0,
        minimumSize: buttonSize,
        padding: buttonPad,
        textStyle: buttonText,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(P.rBtn)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Glass.raised,
        foregroundColor: Glass.text,
        disabledForegroundColor: Glass.muted,
        minimumSize: buttonSize,
        padding: buttonPad,
        textStyle: buttonText,
        side: BorderSide(color: Glass.edge()),
        shape: ctl,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Glass.text,
        disabledForegroundColor: Glass.muted,
        minimumSize: buttonSize,
        padding: buttonPad,
        textStyle: buttonText,
        splashFactory: NoSplash.splashFactory,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(P.rBtn)),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? Glass.text : Colors.transparent),
      checkColor: const MaterialStatePropertyAll(Glass.base),
      side: BorderSide(color: Glass.soft.withOpacity(0.6), width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(P.s4)),
    ),
    radioTheme: RadioThemeData(
      fillColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? Glass.text : Glass.soft),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? Glass.base : Glass.soft),
      trackColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? Glass.text : Glass.raised),
      trackOutlineColor: MaterialStatePropertyAll(Glass.edge(0.14)),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: Glass.text,
      inactiveTrackColor: Glass.edge(0.14),
      thumbColor: Glass.text,
      overlayColor: Glass.fill(0.08),
      valueIndicatorColor: Glass.raised,
      valueIndicatorTextStyle: P.caption.copyWith(color: Glass.text),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
        color: Glass.text, linearTrackColor: Glass.edge(0.14)),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Glass.accent,
      selectionColor: Glass.accent.withOpacity(0.3),
      selectionHandleColor: Glass.accent,
    ),
    dividerTheme: DividerThemeData(color: Glass.edge(), thickness: 1, space: 1),
    listTileTheme: base.listTileTheme.copyWith(
      iconColor: Glass.soft,
      textColor: Glass.text,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(P.rCtl)),
    ),
  );
}

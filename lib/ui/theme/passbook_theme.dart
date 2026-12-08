import 'package:flutter/material.dart';

import '../../domain/models/board.dart';

/// The CEC passbook world: bottle-green cover, mint security paper,
/// violet teller-stamp ink, storno red.
@immutable
class Pb extends ThemeExtension<Pb> {
  const Pb({
    required this.cover,
    required this.onCover,
    required this.onCoverMuted,
    required this.paper,
    required this.paperDeep,
    required this.weave,
    required this.ink,
    required this.inkMuted,
    required this.rule,
    required this.stamp,
    required this.storno,
    required this.credit,
  });

  /// Cover cloth: top bar, nav, primary buttons.
  final Color cover;
  final Color onCover;
  final Color onCoverMuted;

  /// Security paper ground and a slightly deeper panel tone.
  final Color paper;
  final Color paperDeep;

  /// Guilloché line colour.
  final Color weave;
  final Color ink;
  final Color inkMuted;
  final Color rule;

  /// Violet teller-stamp ink: confirmations, ANAF, bureaucracy.
  final Color stamp;

  /// Debt, reversal, strike-through.
  final Color storno;

  /// Money in.
  final Color credit;

  static const light = Pb(
    cover: Color(0xFF0F4D3A),
    onCover: Color(0xFFF1F6F2),
    onCoverMuted: Color(0xFFA9C7B6),
    paper: Color(0xFFE4EEE6),
    paperDeep: Color(0xFFD5E4D9),
    weave: Color(0x140F4D3A),
    ink: Color(0xFF1A2420),
    inkMuted: Color(0xFF4A5C54),
    rule: Color(0x400F4D3A),
    stamp: Color(0xFF5B3A8C),
    storno: Color(0xFFB3261E),
    credit: Color(0xFF0F6B4C),
  );

  static const dark = Pb(
    cover: Color(0xFF0F4D3A),
    onCover: Color(0xFFE4EEE6),
    onCoverMuted: Color(0xFF8DB09D),
    paper: Color(0xFF13201B),
    paperDeep: Color(0xFF1B2B24),
    weave: Color(0x0AA9C7B6),
    ink: Color(0xFFE4EEE6),
    inkMuted: Color(0xFFA3B8AD),
    rule: Color(0x40A9C7B6),
    stamp: Color(0xFFB79BE3),
    storno: Color(0xFFF28B82),
    credit: Color(0xFF7FD3A8),
  );

  static Pb of(BuildContext context) => Theme.of(context).extension<Pb>()!;

  @override
  Pb copyWith() => this;

  @override
  Pb lerp(Pb? other, double t) => t < .5 ? this : (other ?? this);
}

/// Text in Archivo with the variable `wght` axis set to match the weight.
TextStyle archivo(double size, FontWeight weight,
        {Color? color, double? height, double? spacing}) =>
    TextStyle(
      fontFamily: 'Archivo',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color,
      height: height,
      letterSpacing: spacing,
    );

/// Passbook line type: printed figures.
TextStyle ledgerMono(double size,
        {FontWeight weight = FontWeight.w400, Color? color}) =>
    TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      color: color,
      height: 1.35,
    );

/// Small uppercase label: rank by case and weight, not size.
TextStyle caps(Color color) =>
    archivo(11.5, FontWeight.w700, color: color, spacing: 1.1);

ThemeData buildTheme(Brightness brightness) {
  final pb = brightness == Brightness.light ? Pb.light : Pb.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary:
        brightness == Brightness.light ? pb.cover : const Color(0xFF7FD3A8),
    onPrimary:
        brightness == Brightness.light ? pb.onCover : const Color(0xFF06261C),
    primaryContainer: pb.paperDeep,
    onPrimaryContainer: pb.ink,
    secondary: pb.stamp,
    onSecondary:
        brightness == Brightness.light ? Colors.white : const Color(0xFF241238),
    secondaryContainer: pb.stamp.withValues(alpha: .14),
    onSecondaryContainer: pb.ink,
    tertiary: pb.credit,
    onTertiary: Colors.white,
    error: pb.storno,
    onError:
        brightness == Brightness.light ? Colors.white : const Color(0xFF410002),
    surface: pb.paper,
    onSurface: pb.ink,
    onSurfaceVariant: pb.inkMuted,
    surfaceContainerLowest: pb.paper,
    surfaceContainerLow: pb.paper,
    surfaceContainer: pb.paperDeep,
    surfaceContainerHigh: pb.paperDeep,
    surfaceContainerHighest: pb.paperDeep,
    outline: pb.rule,
    outlineVariant: pb.rule,
    inverseSurface: pb.ink,
    onInverseSurface: pb.paper,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: 'Archivo',
    scaffoldBackgroundColor: pb.paper,
    extensions: [pb],
  );

  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const minSize = Size(48, 52);
  final label = archivo(15, FontWeight.w700);

  return base.copyWith(
    textTheme: base.textTheme
        .apply(fontFamily: 'Archivo', bodyColor: pb.ink, displayColor: pb.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: pb.cover,
      foregroundColor: pb.onCover,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: archivo(20, FontWeight.w800, color: pb.onCover),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor:
            brightness == Brightness.light ? pb.cover : const Color(0xFF7FD3A8),
        foregroundColor: brightness == Brightness.light
            ? pb.onCover
            : const Color(0xFF06261C),
        minimumSize: minSize,
        shape: shape,
        textStyle: label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: brightness == Brightness.light ? pb.cover : pb.ink,
        side: BorderSide(
            color: brightness == Brightness.light ? pb.cover : pb.onCoverMuted,
            width: 1.5),
        minimumSize: minSize,
        shape: shape,
        textStyle: label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size(48, 48),
        textStyle: label,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: pb.cover,
      indicatorColor: pb.onCover.withValues(alpha: .16),
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color:
              s.contains(WidgetState.selected) ? pb.onCover : pb.onCoverMuted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => archivo(
          12.5, FontWeight.w700,
          color:
              s.contains(WidgetState.selected) ? pb.onCover : pb.onCoverMuted)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: pb.cover,
      indicatorColor: pb.onCover.withValues(alpha: .16),
      selectedIconTheme: IconThemeData(color: pb.onCover),
      unselectedIconTheme: IconThemeData(color: pb.onCoverMuted),
      selectedLabelTextStyle: archivo(12.5, FontWeight.w700, color: pb.onCover),
      unselectedLabelTextStyle:
          archivo(12.5, FontWeight.w700, color: pb.onCoverMuted),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: pb.paper,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: pb.rule,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: pb.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: archivo(21, FontWeight.w800, color: pb.ink),
      contentTextStyle:
          archivo(15.5, FontWeight.w400, color: pb.ink, height: 1.4),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      side: BorderSide(color: pb.rule, width: 1.2),
      labelStyle: archivo(13, FontWeight.w600, color: pb.ink),
      shape: const StadiumBorder(),
      selectedColor: pb.cover.withValues(alpha: .14),
      checkmarkColor: pb.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: pb.paperDeep,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: pb.rule)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: pb.rule)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.primary, width: 2)),
      labelStyle: archivo(14, FontWeight.w600, color: pb.inkMuted),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: pb.ink,
      contentTextStyle: archivo(14.5, FontWeight.w600, color: pb.paper),
      actionTextColor:
          brightness == Brightness.light ? const Color(0xFFA9E3C4) : pb.cover,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    dividerTheme: DividerThemeData(color: pb.rule, thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? pb.onCover : pb.inkMuted),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? scheme.primary : pb.paperDeep),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: pb.stamp.withValues(alpha: .25),
      selectionHandleColor: scheme.primary,
    ),
  );
}

/// Board colours of the colour groups. Always paired with the group name.
Color groupColor(ColorGroup g) => switch (g) {
      ColorGroup.brown => const Color(0xFF8A5530),
      ColorGroup.lightBlue => const Color(0xFF86C5E6),
      ColorGroup.pink => const Color(0xFFCF4590),
      ColorGroup.orange => const Color(0xFFEB8A1E),
      ColorGroup.red => const Color(0xFFD3302B),
      ColorGroup.yellow => const Color(0xFFF0CE22),
      ColorGroup.green => const Color(0xFF1C9650),
      ColorGroup.darkBlue => const Color(0xFF1F4C9A),
      ColorGroup.railroad => const Color(0xFF2E3532),
      ColorGroup.utility => const Color(0xFF8A918D),
    };

/// Player tokens, after the polymer leu denominations.
const tokenColors = [
  Color(0xFF2F5FA8),
  Color(0xFFC2407A),
  Color(0xFFC98F12),
  Color(0xFF5F8A3A),
  Color(0xFF7A4A8C),
  Color(0xFFD2642A),
  Color(0xFF2B8C8C),
  Color(0xFF8C5A3A),
];

Color tokenColor(int index) => tokenColors[index % tokenColors.length];

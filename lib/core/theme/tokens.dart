import 'package:material_ui/material_ui.dart';

/// Bucklog's design tokens. Screens use these (through [BucklogColors] and the
/// theme) instead of literal colours and sizes.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Horizontal page padding.
  static const double page = 20;
}

abstract final class Radii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius field = BorderRadius.all(Radius.circular(md));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
}

/// The palette. Warm paper neutrals, a deep ledger green as the brand, and
/// clear status colours for budgets.
abstract final class Palette {
  // Brand
  static const green900 = Color(0xFF0B3D31);
  static const green700 = Color(0xFF0F5A47);
  static const green600 = Color(0xFF136B54);
  static const green300 = Color(0xFF6FD1AE);
  static const green100 = Color(0xFFD9F0E6);
  static const green50 = Color(0xFFEDF7F2);

  static const saffron = Color(0xFFF4A340);

  // Light neutrals
  static const paper = Color(0xFFF6F4EF);
  static const card = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFEEEBE4);
  static const line = Color(0xFFE4E0D7);
  static const ink = Color(0xFF16181B);
  static const inkMuted = Color(0xFF656A71);
  static const inkFaint = Color(0xFF9A9EA4);

  // Dark neutrals
  static const night = Color(0xFF0E1011);
  static const nightCard = Color(0xFF171A1C);
  static const nightSunken = Color(0xFF202427);
  static const nightLine = Color(0xFF2B3034);
  static const snow = Color(0xFFEEF0F1);
  static const snowMuted = Color(0xFFA3A9AE);
  static const snowFaint = Color(0xFF6D7378);

  // Status
  static const amber = Color(0xFFD98A00);
  static const amberSoft = Color(0xFFFFF1D6);
  static const red = Color(0xFFD03B30);
  static const redSoft = Color(0xFFFCE4E1);
  static const blue = Color(0xFF2F6FDB);
  static const blueSoft = Color(0xFFE3ECFC);
}

/// Colours that Material's [ColorScheme] has no slot for.
@immutable
class BucklogColors extends ThemeExtension<BucklogColors> {
  const BucklogColors({
    required this.paper,
    required this.card,
    required this.sunken,
    required this.line,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.positive,
    required this.positiveSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.hero,
    required this.onHero,
    required this.onHeroMuted,
  });

  final Color paper, card, sunken, line;
  final Color ink, inkMuted, inkFaint;
  final Color positive, positiveSoft;
  final Color warning, warningSoft;
  final Color danger, dangerSoft;
  final Color info, infoSoft;

  /// The dark green "this month" card on Home.
  final Color hero, onHero, onHeroMuted;

  static const light = BucklogColors(
    paper: Palette.paper,
    card: Palette.card,
    sunken: Palette.sunken,
    line: Palette.line,
    ink: Palette.ink,
    inkMuted: Palette.inkMuted,
    inkFaint: Palette.inkFaint,
    positive: Palette.green600,
    positiveSoft: Palette.green100,
    warning: Palette.amber,
    warningSoft: Palette.amberSoft,
    danger: Palette.red,
    dangerSoft: Palette.redSoft,
    info: Palette.blue,
    infoSoft: Palette.blueSoft,
    hero: Palette.green700,
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xB3FFFFFF),
  );

  static const dark = BucklogColors(
    paper: Palette.night,
    card: Palette.nightCard,
    sunken: Palette.nightSunken,
    line: Palette.nightLine,
    ink: Palette.snow,
    inkMuted: Palette.snowMuted,
    inkFaint: Palette.snowFaint,
    positive: Palette.green300,
    positiveSoft: Color(0xFF15322A),
    warning: Color(0xFFFFB84D),
    warningSoft: Color(0xFF3A2C12),
    danger: Color(0xFFFF7A6E),
    dangerSoft: Color(0xFF3D1C19),
    info: Color(0xFF8DB4FF),
    infoSoft: Color(0xFF1A2740),
    hero: Color(0xFF123F33),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xB3FFFFFF),
  );

  @override
  BucklogColors copyWith() => this;

  @override
  BucklogColors lerp(BucklogColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return BucklogColors(
      paper: l(paper, other.paper),
      card: l(card, other.card),
      sunken: l(sunken, other.sunken),
      line: l(line, other.line),
      ink: l(ink, other.ink),
      inkMuted: l(inkMuted, other.inkMuted),
      inkFaint: l(inkFaint, other.inkFaint),
      positive: l(positive, other.positive),
      positiveSoft: l(positiveSoft, other.positiveSoft),
      warning: l(warning, other.warning),
      warningSoft: l(warningSoft, other.warningSoft),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      info: l(info, other.info),
      infoSoft: l(infoSoft, other.infoSoft),
      hero: l(hero, other.hero),
      onHero: l(onHero, other.onHero),
      onHeroMuted: l(onHeroMuted, other.onHeroMuted),
    );
  }
}

extension BucklogThemeX on BuildContext {
  BucklogColors get colors => Theme.of(this).extension<BucklogColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get scheme => Theme.of(this).colorScheme;
}

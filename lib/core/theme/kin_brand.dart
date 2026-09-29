import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Official KIN Brand Design System.
///
/// Encapsulates the official KIN color palette, gradients,
/// typography, themes, and branded asset identifiers.
class KinBrand {
  KinBrand._();

  /// Initialize brand configuration.
  ///
  /// Prevent GoogleFonts from attempting network calls during
  /// automated testing.
  static void init() {
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
      GoogleFonts.config.allowRuntimeFetching = false;
    }
  }

  // ---------------------------------------------------------------------------
  // OFFICIAL KIN COLOUR PALETTE
  // ---------------------------------------------------------------------------

  static const Color coral = Color(0xFFFF8A4C);
  static const Color coralRose = Color(0xFFFF5E7D);
  static const Color fuchsia = Color(0xFFD946EF);
  static const Color violet = Color(0xFF7C3AED);
  static const Color deepPurple = Color(0xFF3B1E78);
  static const Color seashell = Color(0xFFFFF5EE);

  // ---------------------------------------------------------------------------
  // DARK THEME SURFACES
  // ---------------------------------------------------------------------------

  static const Color bgDark = Color(0xFF08080A);
  static const Color primarySurface = Color(0xFF111116);
  static const Color secondarySurface = Color(0xFF17171D);
  static const Color cardDark = Color(0xFF111116);
  static const Color cardSurface = Color(0xFF17171D);
  static const Color cardHover = Color(0xFF1E1E26);

  static const Color border = Color(0xFF262630);
  static const Color borderSubtle = Color(0x1FFFFFFF);
  static const Color borderLight = Color(0x1FFFFFFF);

  // ---------------------------------------------------------------------------
  // LIGHT THEME SURFACES
  // ---------------------------------------------------------------------------

  static const Color bgLight = Color(0xFFFFF5EE);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardSurfaceLight = Color(0xFFFAF2EB);
  static const Color borderLightMode = Color(0xFFE8DBD0);

  static const Color textDark = Color(0xFF1D1426);
  static const Color textMuted = Color(0xFF6B5E78);

  // ---------------------------------------------------------------------------
  // BRAND COPY
  // ---------------------------------------------------------------------------

  static const String tagline = 'Imagine them. Bring them to life.';

  // ---------------------------------------------------------------------------
  // BRAND ASSET PATHS
  // ---------------------------------------------------------------------------

  static const String primaryLogo = 'assets/images/primary_logo.png';

  static const String appIcon = 'assets/images/icon.png';

  static const String wordmark = 'assets/images/icon_wordmark.png';

  static const String iconDark = 'assets/images/icon_dark.png';

  static const String iconWordmarkDark = 'assets/images/icon_wordmark_dark.png';

  static const String taglineImage = 'assets/images/tagline.png';

  static const String featuresBanner = 'assets/images/features.png';

  static const String symbolSvg = 'assets/images/kin-symbol.svg';

  // ---------------------------------------------------------------------------
  // ASSET HELPERS
  // ---------------------------------------------------------------------------

  static Widget featuresBannerWidget({
    double? height,
    double? width,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      featuresBanner,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return const SizedBox.shrink();
      },
    );
  }

  static Widget wordmarkWidget({
    double? height,
    double? width,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      wordmark,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return const SizedBox.shrink();
      },
    );
  }

  static Widget primaryLogoWidget({
    double? height,
    double? width,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      primaryLogo,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return const SizedBox.shrink();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // OFFICIAL KIN GRADIENTS
  // ---------------------------------------------------------------------------

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [coral, coralRose, fuchsia],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient fullBrandGradient = LinearGradient(
    colors: [coral, coralRose, fuchsia, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF2D1656), Color(0xFF09090B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGlow = LinearGradient(
    colors: [Color(0x22FF8A4C), Color(0x187C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ---------------------------------------------------------------------------
  // TYPOGRAPHY
  // ---------------------------------------------------------------------------

  static const String fontFamily = 'Poppins';

  static const List<String> fontFallbacks = [
    'Poppins',
    'Segoe UI',
    'Roboto',
    'Arial',
    'sans-serif',
  ];

  static TextStyle get displayLarge => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: seashell,
    letterSpacing: -0.8,
  );

  static TextStyle get titleLarge => GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: seashell,
    letterSpacing: -0.4,
  );

  static TextStyle get titleMedium => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: seashell,
  );

  static TextStyle get bodyMedium => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.white70,
    height: 1.5,
  );

  static TextStyle get bodySmall => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Colors.white54,
    height: 1.4,
  );

  static TextStyle get labelSmall => GoogleFonts.poppins(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: Colors.white38,
    letterSpacing: 0.3,
  );

  // ---------------------------------------------------------------------------
  // DARK THEME
  // ---------------------------------------------------------------------------

  static ThemeData get darkThemeData {
    final base = ThemeData.dark();

    return base.copyWith(
      brightness: Brightness.dark,

      // IMPORTANT:
      // Dark mode uses the actual dark KIN background.
      // Previously this was incorrectly set to #FFF5EE.
      scaffoldBackgroundColor: bgDark,

      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.poppins().fontFamily ?? fontFamily,
        fontFamilyFallback: fontFallbacks,
        bodyColor: seashell,
        displayColor: seashell,
      ),

      colorScheme: const ColorScheme.dark(
        primary: coral,
        secondary: fuchsia,
        surface: cardDark,
        onSurface: seashell,
        onPrimary: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: bgDark,
        foregroundColor: seashell,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: seashell,
        ),
      ),

      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border, width: 0.8),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border, width: 0.8),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardSurface,
        contentTextStyle: GoogleFonts.poppins(color: seashell, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border, width: 0.8),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      dividerTheme: const DividerThemeData(color: border, thickness: 0.8),
    );
  }

  // ---------------------------------------------------------------------------
  // LIGHT THEME
  // ---------------------------------------------------------------------------

  static ThemeData get lightThemeData {
    final base = ThemeData.light();

    return base.copyWith(
      brightness: Brightness.light,

      scaffoldBackgroundColor: bgLight,

      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.poppins().fontFamily ?? fontFamily,
        fontFamilyFallback: fontFallbacks,
        bodyColor: textDark,
        displayColor: textDark,
      ),

      colorScheme: const ColorScheme.light(
        primary: coral,
        secondary: fuchsia,
        surface: cardLight,
        onSurface: textDark,
        onPrimary: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: bgLight,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),

      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderLightMode, width: 0.8),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: cardLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderLightMode, width: 0.8),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: textDark,
        contentTextStyle: GoogleFonts.poppins(color: seashell, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      dividerTheme: const DividerThemeData(
        color: borderLightMode,
        thickness: 0.8,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DEFAULT THEME
  // ---------------------------------------------------------------------------

  static ThemeData get themeData => darkThemeData;
}

// =============================================================================
// KIN PRIMARY BUTTON
// =============================================================================

class KinPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final double height;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const KinPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.height = 54,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: enabled ? KinBrand.primaryGradient : null,
        color: enabled ? null : Colors.white12,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: KinBrand.coral.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: Colors.white),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// =============================================================================
// KIN SYMBOL PAINTER
// =============================================================================

/// Vector rendering of the KIN symbol.
///
/// The symbol consists of:
/// - Organic speech bubble
/// - Flowing tail
/// - Inner conversation chamber
/// - Four-point imagination sparkle
/// - Five voice waveform bars
///
/// Rendering is transparent and contains no baked-in background.
class KinSymbolPainter extends CustomPainter {
  final bool darkInner;

  KinSymbolPainter({this.darkInner = false});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 512.0;

    canvas.save();
    canvas.scale(scale, scale);

    const rect512 = Rect.fromLTWH(0, 0, 512, 512);

    // -------------------------------------------------------------------------
    // 1. OUTER SPEECH BUBBLE
    // -------------------------------------------------------------------------

    final outerPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          KinBrand.coral,
          KinBrand.coralRose,
          KinBrand.fuchsia,
          KinBrand.violet,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect512);

    final outerPath = Path()
      ..moveTo(256, 40)
      ..cubicTo(375, 40, 472, 137, 472, 256)
      ..cubicTo(472, 375, 375, 472, 256, 472)
      ..cubicTo(220, 472, 186, 463, 156, 447)
      ..cubicTo(122, 482, 72, 492, 48, 488)
      ..cubicTo(42, 487, 38, 480, 40, 474)
      ..cubicTo(54, 438, 66, 396, 60, 366)
      ..cubicTo(47, 333, 40, 296, 40, 256)
      ..cubicTo(40, 137, 137, 40, 256, 40)
      ..close();

    canvas.drawPath(outerPath, outerPaint);

    // -------------------------------------------------------------------------
    // 2. INNER CONVERSATION CHAMBER
    // -------------------------------------------------------------------------

    final innerPaint = Paint()
      ..color = darkInner ? const Color(0xFF140D20) : KinBrand.seashell;

    final innerPath = Path()
      ..moveTo(256, 120)
      ..cubicTo(330, 120, 392, 182, 392, 256)
      ..cubicTo(392, 330, 330, 392, 256, 392)
      ..cubicTo(200, 392, 152, 358, 132, 308)
      ..cubicTo(124, 288, 120, 272, 120, 256)
      ..cubicTo(120, 182, 182, 120, 256, 120)
      ..close();

    canvas.drawPath(innerPath, innerPaint);

    // -------------------------------------------------------------------------
    // 3. IMAGINATION SPARKLE
    // -------------------------------------------------------------------------

    final sparklePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFB366), KinBrand.coral, KinBrand.coralRose],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(const Rect.fromLTWH(168, 200, 94, 96));

    final sparklePath = Path()
      ..moveTo(215, 200)
      ..cubicTo(215, 232, 200, 248, 168, 248)
      ..cubicTo(200, 248, 215, 264, 215, 296)
      ..cubicTo(215, 264, 230, 248, 262, 248)
      ..cubicTo(230, 248, 215, 232, 215, 200)
      ..close();

    canvas.drawPath(sparklePath, sparklePaint);

    // -------------------------------------------------------------------------
    // 4. VOICE WAVEFORM
    // -------------------------------------------------------------------------

    final wavePaint = Paint()
      ..shader = const LinearGradient(
        colors: [KinBrand.coralRose, KinBrand.fuchsia, KinBrand.violet],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(const Rect.fromLTWH(282, 198, 112, 116));

    const bars = [
      Rect.fromLTWH(282, 234, 16, 44),
      Rect.fromLTWH(306, 216, 16, 80),
      Rect.fromLTWH(330, 198, 16, 116),
      Rect.fromLTWH(354, 216, 16, 80),
      Rect.fromLTWH(378, 234, 16, 44),
    ];

    for (final bar in bars) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(bar, const Radius.circular(8)),
        wavePaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// =============================================================================
// KIN SYMBOL
// =============================================================================

/// Standalone transparent vector KIN symbol.
class KinSymbol extends StatelessWidget {
  final double size;
  final bool darkInner;

  const KinSymbol({super.key, this.size = 32, this.darkInner = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: KinSymbolPainter(darkInner: darkInner),
        size: Size(size, size),
      ),
    );
  }
}

// =============================================================================
// KIN WORDMARK
// =============================================================================

/// Official KIN wordmark.
///
/// Uses the supplied finalized KIN icon and wordmark assets.
///
class KinLogo extends StatelessWidget {
  final double size;

  const KinLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Image.asset(
      isDark ? KinBrand.iconDark : KinBrand.appIcon,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

class KinWordmarkText extends StatelessWidget {
  final double height;

  const KinWordmarkText({super.key, this.height = 32});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Image.asset(
      isDark ? KinBrand.iconWordmarkDark : KinBrand.wordmark,
      height: height,
      fit: BoxFit.contain,
    );
  }
}

class KinWordmark extends StatelessWidget {
  final double symbolSize;
  final double fontSize;
  final bool darkInner;

  const KinWordmark({
    super.key,
    this.symbolSize = 28,
    this.fontSize = 22,
    this.darkInner = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        KinLogo(size: symbolSize),
        const SizedBox(width: 16),
        KinWordmarkText(height: fontSize),
      ],
    );
  }
}

// =============================================================================
// KIN GLASS BUTTON
// =============================================================================

/// Subtle glass-style secondary button for the KIN dark interface.
class KinGlassButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final EdgeInsetsGeometry padding;

  const KinGlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 0.8,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: Colors.white70),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: KinBrand.seashell,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

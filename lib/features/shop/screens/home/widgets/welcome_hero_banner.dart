import 'dart:io' show Platform;
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centered dynamic hero greeting ("Welcome, foodie!") driven by [HeroSectionConfig].
class WelcomeHeroBanner extends StatelessWidget {
  const WelcomeHeroBanner({
    super.key,
    required this.config,
  });

  final HeroSectionConfig config;

  static bool get _isFlutterTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  TextStyle _buildScriptStyle(BuildContext context) {
    final base = TextStyle(
      fontSize: config.highlightFontSize,
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      color: config.highlightColor,
      height: 1.05,
      letterSpacing: -0.2,
      shadows: const [
        Shadow(
          color: Color(0x42000000),
          offset: Offset(0, 2),
          blurRadius: 6,
        ),
      ],
    );

    if (_isFlutterTest) {
      GoogleFonts.config.allowRuntimeFetching = false;
      return base.copyWith(fontFamily: 'Poppins');
    }

    try {
      return GoogleFonts.getFont(
        config.highlightFontFamily,
        textStyle: base,
      );
    } catch (_) {
      return base.copyWith(fontFamily: 'Poppins');
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefixStyle = TextStyle(
      fontFamily: 'Poppins',
      fontSize: config.prefixFontSize,
      fontWeight: FontWeight.w800,
      color: config.prefixColor,
      height: 1.08,
      letterSpacing: -0.7,
    );
    final highlightStyle = _buildScriptStyle(context);

    return Padding(
      key: const Key('welcome_hero_banner'),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                config.prefixText,
                style: prefixStyle,
              ),
              const SizedBox(width: 8),
              Text(
                config.highlightText,
                style: highlightStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

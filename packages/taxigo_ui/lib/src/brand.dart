import 'package:flutter/material.dart';

import 'settings.dart';

const taxiGold = Color(0xFFFFCF47);
const taxiInk = Color(0xFF142322);
const taxiForest = Color(0xFF203733);
const taxiMuted = Color(0xFF637570);

ThemeData taxiTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: taxiForest,
        brightness: brightness,
        surface: dark ? const Color(0xFF172623) : Colors.white,
      ).copyWith(
        primary: dark ? taxiGold : taxiForest,
        onPrimary: dark ? taxiInk : Colors.white,
        onSurface: dark ? const Color(0xFFE9F0EB) : taxiInk,
        surfaceContainerLowest: dark ? const Color(0xFF111C1A) : Colors.white,
        surfaceContainerLow: dark
            ? const Color(0xFF20302C)
            : const Color(0xFFF2F5EF),
        outlineVariant: dark
            ? const Color(0xFF394944)
            : const Color(0xFFDFE8E0),
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xFF111C1A)
        : const Color(0xFFF5F7F1),
    textTheme: Typography.material2021().black.apply(
      fontFamily: 'Inter',
      fontFamilyFallback: const ['NotoSansArabic'],
      package: 'taxigo_ui',
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        backgroundColor: taxiGold,
        foregroundColor: taxiInk,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontFamilyFallback: ['NotoSansArabic'],
          package: 'taxigo_ui',
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: shape,
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    ),
    dividerColor: scheme.outlineVariant,
  );
}

class TaxiLogo extends StatelessWidget {
  const TaxiLogo({super.key, this.driver = false, this.onDark = false});

  final bool driver;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandMark(size: 38),
        const SizedBox(width: 10),
        Text(
          'TaxiGo',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: onDark
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
            fontSize: 24,
            letterSpacing: -1.4,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (driver) ...[
          const SizedBox(width: 8),
          Text(
            context.tr('DRIVER', 'السائق'),
            style: TextStyle(
              color: onDark ? taxiGold : Theme.of(context).colorScheme.primary,
              fontSize: 10,
              letterSpacing: 0.9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 46});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: const CustomPaint(painter: _BrandPainter()),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 48, 48),
        const Radius.circular(14),
      ),
      Paint()..color = taxiGold,
    );
    final line = Paint()
      ..color = taxiInk
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(13, 33)
        ..lineTo(18.5, 23)
        ..quadraticBezierTo(20, 20, 24, 20)
        ..lineTo(33.5, 20)
        ..moveTo(28, 14.5)
        ..lineTo(34, 20)
        ..lineTo(28, 25.5)
        ..moveTo(22, 33)
        ..lineTo(24, 29.5),
      line,
    );
  }

  @override
  bool shouldRepaint(_BrandPainter oldDelegate) => false;
}

class SimulationBadge extends StatelessWidget {
  const SimulationBadge({super.key, this.onDark = false});
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: onDark ? const Color(0xFF3D4130) : const Color(0xFFFFF2CC),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.science_outlined,
            size: 14,
            color: onDark ? taxiGold : const Color(0xFF654909),
          ),
          const SizedBox(width: 6),
          Text(
            context.tr('Simulation', 'محاكاة'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: onDark ? taxiGold : const Color(0xFF654909),
            ),
          ),
        ],
      ),
    );
  }
}

class TaxiPanel extends StatelessWidget {
  const TaxiPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

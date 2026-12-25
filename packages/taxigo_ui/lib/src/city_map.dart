import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'brand.dart';
import 'settings.dart';

enum CityStop {
  garden(Offset(306, 281)),
  station(Offset(512, 195)),
  waterfront(Offset(575, 379)),
  museum(Offset(384, 176));

  const CityStop(this.position);
  final Offset position;
}

/// Vector illustration of a fictional city. Coordinates are normalized and
/// deliberately have no relationship to GPS or road-network data.
class CityMap extends StatefulWidget {
  const CityMap({
    super.key,
    this.pickup = CityStop.garden,
    this.destination,
    this.dark = false,
  });

  final CityStop pickup;
  final CityStop? destination;
  final bool dark;

  @override
  State<CityMap> createState() => _CityMapState();
}

class _CityMapState extends State<CityMap> {
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom(double delta, Size size) {
    final current = _transform.value.getMaxScaleOnAxis();
    final zoom = (current + delta).clamp(1.0, 2.8);
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        size.width * (1 - zoom) / 2,
        size.height * (1 - zoom) / 2,
        0,
        1,
      )
      ..scaleByDouble(zoom, zoom, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                transformationController: _transform,
                maxScale: 2.8,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _CityPainter(
                      pickup: widget.pickup,
                      destination: widget.destination,
                      dark: widget.dark,
                      arabic: context.isArabic,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const PositionedDirectional(
                top: 16,
                start: 16,
                child: SimulationBadge(),
              ),
              PositionedDirectional(
                bottom: 20,
                end: 16,
                child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  elevation: 3,
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: context.tr('Zoom in', 'تكبير'),
                        onPressed: () => _zoom(.35, size),
                        icon: const Icon(Icons.add, size: 20),
                      ),
                      IconButton(
                        tooltip: context.tr('Zoom out', 'تصغير'),
                        onPressed: () => _zoom(-.35, size),
                        icon: const Icon(Icons.remove, size: 20),
                      ),
                      IconButton(
                        tooltip: context.tr('Reset map', 'إعادة توسيط الخريطة'),
                        onPressed: () => _transform.value = Matrix4.identity(),
                        icon: const Icon(Icons.my_location_outlined, size: 19),
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: 17,
                start: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    context.tr('Illustrative city map', 'خريطة مدينة توضيحية'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CityPainter extends CustomPainter {
  const _CityPainter({
    required this.pickup,
    required this.destination,
    required this.dark,
    required this.arabic,
  });

  final CityStop pickup;
  final CityStop? destination;
  final bool dark;
  final bool arabic;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.max(size.width / 800, size.height / 600);
    canvas.drawColor(
      dark ? const Color(0xFF293C36) : const Color(0xFFE7EBDD),
      BlendMode.src,
    );
    canvas.translate(
      (size.width - 800 * scale) / 2,
      (size.height - 600 * scale) / 2,
    );
    canvas.scale(scale);
    final road = dark ? const Color(0xFF40544C) : const Color(0xFFFCFCF7);
    final street = dark ? const Color(0xFF384A42) : const Color(0xFFF5F6ED);
    final park = dark ? const Color(0xFF30493C) : const Color(0xFFCEDFC3);
    final river = dark ? const Color(0xFF244145) : const Color(0xFFBCD7D6);

    canvas.save();
    canvas.translate(400, 290);
    canvas.rotate(-.27);
    for (var y = -460; y < 470; y += 37) {
      for (var x = -490; x < 495; x += 49) {
        final highlight = ((x * 7 + y * 11) % 17) < 3;
        final paint = Paint()..color = highlight ? park : street;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x.toDouble() + 4, y.toDouble() + 4, 40, 28),
            const Radius.circular(3),
          ),
          paint,
        );
        canvas.drawLine(
          Offset(x.toDouble(), y.toDouble()),
          Offset(x + 49, y.toDouble()),
          Paint()
            ..color = road
            ..strokeWidth = 3,
        );
        canvas.drawLine(
          Offset(x.toDouble(), y.toDouble()),
          Offset(x.toDouble(), y + 37),
          Paint()
            ..color = road
            ..strokeWidth = 3,
        );
      }
    }
    canvas.restore();

    final creek = Path()
      ..moveTo(-20, 600)
      ..cubicTo(170, 520, 195, 370, 310, 402)
      ..cubicTo(430, 444, 481, 466, 580, 355)
      ..cubicTo(657, 267, 681, 165, 825, 147);
    canvas.drawPath(creek, _stroke(river, 52));
    canvas.drawPath(creek, _stroke(river.withValues(alpha: .55), 61));

    final boulevard = Path()
      ..moveTo(-25, 182)
      ..quadraticBezierTo(286, 225, 490, 138)
      ..quadraticBezierTo(645, 70, 850, 102);
    canvas.drawPath(boulevard, _stroke(road, 11));
    final express = Path()
      ..moveTo(77, 630)
      ..lineTo(238, 321)
      ..quadraticBezierTo(257, 288, 293, 279)
      ..lineTo(836, 226);
    canvas.drawPath(express, _stroke(road, 11));
    final north = Path()
      ..moveTo(492, -25)
      ..lineTo(527, 239)
      ..quadraticBezierTo(555, 330, 693, 600);
    canvas.drawPath(north, _stroke(road, 9));

    final label = dark ? const Color(0xFFADC2B1) : const Color(0xFF627B6F);
    _label(
      canvas,
      arabic ? 'حي الحدائق' : 'GARDEN DISTRICT',
      const Offset(274, 151),
      label,
    );
    _label(
      canvas,
      arabic ? 'وسط المدينة' : 'CENTRAL DISTRICT',
      const Offset(432, 354),
      label,
    );
    _label(
      canvas,
      arabic ? 'الواجهة المائية' : 'THE WATERFRONT',
      const Offset(548, 478),
      label,
    );
    _label(
      canvas,
      arabic ? 'الخور' : 'THE CREEK',
      const Offset(230, 456),
      label,
    );

    final origin = pickup.position;
    final target = destination?.position;
    if (target != null) {
      final midX = (origin.dx + target.dx) / 2;
      final midY = (origin.dy + target.dy) / 2;
      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(midX - 10, origin.dy - 8)
        ..quadraticBezierTo(midX, origin.dy - 9, midX + 6, midY)
        ..quadraticBezierTo(midX + 11, target.dy + 9, midX + 19, target.dy + 8)
        ..lineTo(target.dx, target.dy);
      canvas.drawPath(path, _stroke(const Color(0xFFF8FAEF), 12));
      canvas.drawPath(path, _stroke(const Color(0xFF326C59), 6));
      _pin(canvas, target, taxiGold, Icons.flag_rounded);
    }
    _pin(canvas, origin, const Color(0xFF203733), Icons.navigation_rounded);
    _pin(
      canvas,
      const Offset(572, 315),
      const Color(0xFF527A65),
      Icons.directions_car_outlined,
      small: true,
    );
    _pin(
      canvas,
      const Offset(355, 197),
      const Color(0xFF527A65),
      Icons.directions_car_outlined,
      small: true,
    );
    _pin(
      canvas,
      const Offset(388, 468),
      const Color(0xFF527A65),
      Icons.directions_car_outlined,
      small: true,
    );
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  void _label(Canvas canvas, String label, Offset anchor, Color color) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontFamily: arabic ? 'NotoSansArabic' : 'Inter',
          package: 'taxigo_ui',
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: arabic ? 0 : 1.4,
        ),
      ),
      textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
    )..layout();
    text.paint(canvas, anchor - Offset(text.width / 2, 0));
    text.dispose();
  }

  void _pin(
    Canvas canvas,
    Offset anchor,
    Color color,
    IconData icon, {
    bool small = false,
  }) {
    final radius = small ? 13.0 : 19.0;
    canvas.drawCircle(
      anchor + const Offset(0, 3),
      radius + 2,
      Paint()..color = Colors.black26,
    );
    canvas.drawCircle(
      anchor,
      radius + 2,
      Paint()..color = const Color(0xFFF8FAEF),
    );
    canvas.drawCircle(anchor, radius, Paint()..color = color);
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: small ? 14 : 20,
          color: color == taxiGold ? taxiInk : Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      anchor - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(_CityPainter oldDelegate) =>
      oldDelegate.pickup != pickup ||
      oldDelegate.destination != destination ||
      oldDelegate.dark != dark ||
      oldDelegate.arabic != arabic;
}

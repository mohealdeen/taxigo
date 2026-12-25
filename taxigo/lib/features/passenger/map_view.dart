import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:taxigo_ui/taxigo_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'journey.dart';
import 'mobility.dart';
import 'style.dart';

class RideMap extends StatefulWidget {
  const RideMap({
    super.key,
    this.route = false,
    this.pick,
    this.onCenter,
    this.onTap,
  });
  final bool route;
  final LatLng? pick;
  final ValueChanged<LatLng>? onCenter, onTap;
  @override
  State<RideMap> createState() => _RideMapState();
}

class _RideMapState extends State<RideMap> {
  final controller = MapController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c),
        selecting = widget.pick != null,
        showRoute = widget.route && j.path != null;
    final origin = widget.pick ?? j.pickup.point;
    final points = showRoute ? j.path!.points : <LatLng>[];
    final tracking = j.approach != null && j.active;
    final approach = tracking && j.stage.index <= RideStage.arrived.index;
    final fit = points.isEmpty
        ? null
        : CameraFit.coordinates(
            coordinates: [...points, if (approach) ...j.approach!.points],
            padding: const EdgeInsets.fromLTRB(50, 65, 56, 48),
            maxZoom: 16,
          );
    final tiles = j.maps.tileUrl(night(c));
    final dark = night(c);
    final bounds = LatLngBounds(
      atlasPoint(0, 0),
      atlasPoint(atlasSize, atlasSize),
    );
    Marker badge(LatLng p, Widget child, {double w = 42, double h = 42}) =>
        Marker(
          point: p,
          width: w,
          height: h,
          child: IgnorePointer(child: Center(child: child)),
        );
    Widget dot(Color color, IconData icon) => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Icon(icon, color: color == gold ? ink : Colors.white, size: 16),
    );
    final cameraCenter = origin;
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: controller,
            options: MapOptions(
              initialCenter: cameraCenter,
              initialZoom: 15.5,
              initialCameraFit: fit,
              minZoom: tiles == null && bounds.contains(origin) && !showRoute
                  ? 14
                  : 2,
              maxZoom: 19,
              backgroundColor: dark
                  ? const Color(0xff252a2b)
                  : const Color(0xffeae8df),
              cameraConstraint:
                  tiles == null && bounds.contains(origin) && !showRoute
                  ? CameraConstraint.containCenter(bounds: bounds)
                  : const CameraConstraint.unconstrained(),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (_, p) {
                if (selecting) controller.move(p, controller.camera.zoom);
                widget.onTap?.call(p);
              },
              onPositionChanged: (camera, gesture) {
                if (selecting) widget.onCenter?.call(camera.center);
              },
            ),
            children: [
              if (tiles == null)
                OverlayImageLayer(
                  overlayImages: [
                    OverlayImage(
                      bounds: bounds,
                      imageProvider: AssetImage(
                        'assets/dispatch/atlas-${dark ? 'dark' : 'light'}.webp',
                      ),
                      gaplessPlayback: true,
                    ),
                  ],
                )
              else
                TileLayer(
                  urlTemplate: tiles,
                  userAgentPackageName: 'com.taxigo.passenger',
                  errorTileCallback: (_, _, _) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) j.fallback();
                    });
                  },
                ),
              if (tiles == null)
                MarkerLayer(
                  markers: [
                    for (final (x, y, en, ar) in [
                      (775, 823, 'WEST END', 'الحي الغربي'),
                      (1075, 876, 'PALM QUARTER', 'حي النخيل'),
                      (1252, 1112, 'MARINA', 'المرسى'),
                      (875, 1168, 'CRESCENT PARK', 'حديقة الهلال'),
                      (1460, 860, 'The Creek', 'الخور'),
                      (974, 598, 'MARKET DISTRICT', 'حي السوق'),
                    ])
                      badge(
                        atlasPoint(x, y),
                        Text(
                          c.tr(en, ar),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: dark
                                ? Colors.white70
                                : const Color(0xff5a6056),
                            fontSize: 10,
                            letterSpacing: c.isArabic ? 0 : 1.2,
                            fontWeight: FontWeight.w800,
                            shadows: [
                              Shadow(
                                color: dark ? Colors.black : Colors.white,
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                        w: 125,
                        h: 25,
                      ),
                  ],
                ),
              if (showRoute)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: points,
                      strokeWidth: 5,
                      color: dark ? Colors.white : ink,
                      borderColor: dark ? ink : Colors.white,
                      borderStrokeWidth: 1.5,
                    ),
                    if (approach)
                      Polyline(
                        points: j.approach!.points,
                        strokeWidth: 5,
                        color: gold,
                        borderColor: ink,
                        borderStrokeWidth: 1,
                      ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (!showRoute && !selecting)
                    for (final car in j.fleet.near(origin))
                      badge(
                        car.point,
                        Transform.rotate(
                          angle: car.heading,
                          child: const _CarPin(),
                        ),
                      ),
                  if (!selecting)
                    badge(origin, dot(ink, Icons.person_pin_circle_outlined)),
                  if (j.gps != null && j.gps != origin)
                    badge(
                      j.gps!,
                      dot(const Color(0xff3276c7), Icons.my_location),
                    ),
                  if (showRoute)
                    badge(j.destination!.point, dot(gold, Icons.flag_rounded)),
                  if (tracking && j.stage != RideStage.searching)
                    badge(
                      approach
                          ? j.approach!.at(
                              j.stage == RideStage.arrived ? 1 : j.progress,
                            )
                          : j.path!.at(
                              j.stage == RideStage.completed ? 1 : j.progress,
                            ),
                      const _CarPin(active: true),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (selecting)
          const Center(
            child: FractionalTranslation(
              translation: Offset(0, -.45),
              child: Icon(
                Icons.location_pin,
                size: 45,
                color: Color(0xffdb9a00),
              ),
            ),
          ),
        if (selecting)
          PositionedDirectional(
            start: 12,
            bottom: 25,
            child: Material(
              color: paper(c),
              elevation: 2,
              borderRadius: BorderRadius.circular(14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (icon, label, dx, dy) in [
                    (
                      Icons.west,
                      c.tr('Move pin west', 'حرّك الدبوس غرباً'),
                      -1,
                      0,
                    ),
                    (
                      Icons.north,
                      c.tr('Move pin north', 'حرّك الدبوس شمالاً'),
                      0,
                      1,
                    ),
                    (
                      Icons.south,
                      c.tr('Move pin south', 'حرّك الدبوس جنوباً'),
                      0,
                      -1,
                    ),
                    (
                      Icons.east,
                      c.tr('Move pin east', 'حرّك الدبوس شرقاً'),
                      1,
                      0,
                    ),
                  ])
                    IconButton(
                      tooltip: label,
                      icon: Icon(icon, size: 17),
                      onPressed: () {
                        final camera = controller.camera;
                        final p = camera.center;
                        controller.move(
                          LatLng(
                            (p.latitude + dy * .00045).clamp(-85, 85),
                            ((p.longitude + dx * .00045 + 540) % 360) - 180,
                          ),
                          camera.zoom,
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        PositionedDirectional(start: 12, top: 12, child: const DemoTag()),
        PositionedDirectional(
          end: 12,
          bottom: 25,
          child: Material(
            color: paper(c),
            elevation: 2,
            borderRadius: BorderRadius.circular(14),
            child: IconButton(
              tooltip: c.tr('Recenter map', 'توسيط الخريطة'),
              onPressed: () {
                if (fit != null) {
                  controller.fitCamera(fit);
                } else {
                  controller.move(cameraCenter, 15.5);
                }
              },
              icon: const Icon(Icons.my_location, size: 20),
            ),
          ),
        ),
        PositionedDirectional(
          start: 7,
          bottom: 3,
          child: ColoredBox(
            color: paper(c).withValues(alpha: .9),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: tiles == null
                  ? Text(
                      c.tr(
                        'TaxiGo · Illustrative map',
                        'تاكسي غو · خريطة توضيحية',
                      ),
                      style: const TextStyle(fontSize: 10),
                    )
                  : Wrap(
                      spacing: 4,
                      children: [
                        for (final (label, url) in [
                          (
                            '© OpenStreetMap',
                            'https://www.openstreetmap.org/copyright',
                          ),
                          ('© CARTO', 'https://carto.com/attributions'),
                          ('Geoapify', 'https://www.geoapify.com/'),
                        ])
                          InkWell(
                            onTap: () => launchUrl(Uri.parse(url)),
                            child: Text(
                              label,
                              style: const TextStyle(
                                fontSize: 10,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CarPin extends StatelessWidget {
  const _CarPin({this.active = false});
  final bool active;
  @override
  Widget build(BuildContext c) => Container(
    width: 15,
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
    decoration: BoxDecoration(
      color: active ? gold : const Color(0xfffcfbf2),
      border: Border.all(color: ink, width: 1.4),
      borderRadius: BorderRadius.circular(5),
      boxShadow: const [
        BoxShadow(color: Colors.black38, offset: Offset(1, 2), blurRadius: 3),
      ],
    ),
    child: Column(
      children: [
        Container(
          height: 4,
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const Spacer(),
        Container(height: 3, color: ink),
      ],
    ),
  );
}

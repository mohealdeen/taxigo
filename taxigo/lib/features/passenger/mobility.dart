import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:taxigo_ui/taxigo_ui.dart';

const atlasSize = 2048.0;
LatLng atlasPoint(num x, num y) =>
    LatLng(25.24 - y / atlasSize * .045, 55.25 + x / atlasSize * .05);
const meters = Distance();

class Stop {
  const Stop(this.en, this.ar, this.street, this.streetAr, this.point);
  final String en, ar, street, streetAr;
  final LatLng point;
  String name(BuildContext c) => c.tr(en, ar);
  String address(BuildContext c) => c.tr(street, streetAr);
  Map<String, dynamic> toJson() => {
    'en': en,
    'ar': ar,
    's': street,
    'a': streetAr,
    'lat': point.latitude,
    'lng': point.longitude,
  };
  factory Stop.fromJson(Map j) =>
      Stop(j['en'], j['ar'], j['s'], j['a'], LatLng(j['lat'], j['lng']));
  factory Stop.pin(LatLng p, [String? name]) => Stop(
    name ?? 'Map pin',
    name ?? 'دبوس الخريطة',
    coordinates(p),
    coordinates(p),
    p,
  );
}

String coordinates(LatLng p) =>
    '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}';
final catalog = [
  Stop(
    'Palm Square',
    'ساحة النخيل',
    '18 Palm Avenue',
    '١٨ جادة النخيل',
    atlasPoint(1024, 1024),
  ),
  Stop(
    'Marina Market',
    'سوق المرسى',
    '7 Harbour Street',
    '٧ شارع الميناء',
    atlasPoint(1121, 690),
  ),
  Stop(
    'Central Station',
    'المحطة المركزية',
    '2 Station Road',
    '٢ طريق المحطة',
    atlasPoint(735, 859),
  ),
  Stop(
    'The Glasshouse',
    'البيت الزجاجي',
    '44 Garden Lane',
    '٤٤ ممر الحديقة',
    atlasPoint(681, 1180),
  ),
  Stop(
    'West End Studios',
    'استوديوهات الحي الغربي',
    '8 West Street',
    '٨ شارع الغرب',
    atlasPoint(603, 785),
  ),
  Stop(
    'Crescent Library',
    'مكتبة الهلال',
    '16 Crescent Road',
    '١٦ طريق الهلال',
    atlasPoint(898, 634),
  ),
  Stop(
    'Palm Residences',
    'مساكن النخيل',
    '24 Palm Avenue',
    '٢٤ جادة النخيل',
    atlasPoint(942, 1140),
  ),
  Stop(
    'Harbour Exchange',
    'مركز أعمال الميناء',
    '5 Exchange Square',
    '٥ ساحة الأعمال',
    atlasPoint(1126, 835),
  ),
  Stop(
    'City Museum',
    'متحف المدينة',
    '9 Museum Lane',
    '٩ ممر المتحف',
    atlasPoint(742, 529),
  ),
  Stop(
    'Creek Park',
    'حديقة الخور',
    '3 Park Gate',
    '٣ بوابة الحديقة',
    atlasPoint(1160, 450),
  ),
  Stop(
    'West Clinic',
    'عيادة الغرب',
    '11 West Street',
    '١١ شارع الغرب',
    atlasPoint(540, 791),
  ),
];

class PathEstimate {
  PathEstimate(this.points, {this.live = false, this.duration});
  final List<LatLng> points;
  final bool live;
  final int? duration;
  double get km {
    double sum = 0;
    for (int i = 1; i < points.length; i++) {
      sum += meters(points[i - 1], points[i]);
    }
    return sum / 1000;
  }

  int get minutes => duration ?? math.max(2, (km * 3 + 2).ceil());
  LatLng at(double progress) {
    var remaining = km * 1000 * progress.clamp(0, 1);
    for (int i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i], len = meters(a, b);
      if (remaining <= len && len > 0) {
        final t = remaining / len;
        return LatLng(
          a.latitude + (b.latitude - a.latitude) * t,
          a.longitude + (b.longitude - a.longitude) * t,
        );
      }
      remaining -= len;
    }
    return points.last;
  }
}

abstract interface class MapServices {
  String? tileUrl(bool dark);
  Future<List<Stop>> search(String query, String language);
  Future<Stop> reverse(LatLng point, String language);
  Future<PathEstimate> route(LatLng from, LatLng to);
}

typedef NearbyCar = ({LatLng point, double heading});

abstract interface class VehicleFeed {
  Iterable<NearbyCar> near(LatLng origin);
}

class DemoFleet implements VehicleFeed {
  @override
  Iterable<NearbyCar> near(LatLng origin) sync* {
    for (final (dx, dy, a) in [
      (-.0022, .0014, -.4),
      (.0028, -.0012, .8),
      (.0026, .0023, .3),
      (-.0038, -.0024, .6),
    ]) {
      yield (
        point: LatLng(origin.latitude + dy, origin.longitude + dx),
        heading: a,
      );
    }
  }
}

abstract interface class PositionService {
  Future<LatLng> locate();
}

class DevicePosition implements PositionService {
  @override
  Future<LatLng> locate() async {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.denied ||
        p == LocationPermission.deniedForever) {
      throw const PermissionDeniedException('denied');
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 12),
      ),
    );
    return LatLng(pos.latitude, pos.longitude);
  }
}

class StreetAtlas implements MapServices {
  late final Future<void> _loaded = _load();
  late final List<LatLng> _nodes;
  late final List<List<int>> _links;
  Future<void> _load() async {
    final data = jsonDecode(
      await rootBundle.loadString('assets/dispatch/network.json'),
    );
    _nodes = [for (final xy in data['nodes']) atlasPoint(xy[0], xy[1])];
    _links = List.generate(_nodes.length, (_) => <int>[]);
    for (final edge in data['edges']) {
      _links[edge[0]].add(edge[1]);
      _links[edge[1]].add(edge[0]);
    }
  }

  @override
  String? tileUrl(bool dark) => null;
  @override
  Future<List<Stop>> search(String q, String language) async => catalog
      .where(
        (s) => [
          s.ar,
          s.en,
          s.street,
          s.streetAr,
        ].join(' ').toLowerCase().contains(q.trim().toLowerCase()),
      )
      .toList();
  @override
  Future<Stop> reverse(LatLng p, String language) async {
    for (final s in catalog) {
      if (meters(s.point, p) < 35) return s;
    }
    return Stop.pin(p);
  }

  int nearest(LatLng p) {
    var best = 0;
    var dist = double.infinity;
    for (var i = 0; i < _nodes.length; i++) {
      final d = meters(p, _nodes[i]);
      if (d < dist) {
        dist = d;
        best = i;
      }
    }
    return best;
  }

  @override
  Future<PathEstimate> route(LatLng from, LatLng to) async {
    await _loaded;
    final a = nearest(from), b = nearest(to);
    if (meters(from, _nodes[a]) > 700 || meters(to, _nodes[b]) > 700) {
      return PathEstimate([from, LatLng(from.latitude, to.longitude), to]);
    }
    final parent = <int, int>{a: a},
        cost = <int, double>{a: 0},
        queue = <int>{a};
    while (queue.isNotEmpty) {
      final n = queue.reduce((x, y) => cost[x]! < cost[y]! ? x : y);
      if (n == b) break;
      queue.remove(n);
      for (final k in _links[n]) {
        final d = cost[n]! + meters(_nodes[n], _nodes[k]);
        if (d < (cost[k] ?? double.infinity)) {
          cost[k] = d;
          parent[k] = n;
          queue.add(k);
        }
      }
    }
    if (!parent.containsKey(b)) return PathEstimate([from, to]);
    final path = [_nodes[b]];
    for (var n = b; n != a;) {
      n = parent[n]!;
      path.add(_nodes[n]);
    }
    return PathEstimate([from, ...path.reversed, to]);
  }
}

// Geoapify supports OSM raster tiles, autocomplete, reverse geocoding and routing
// under one operator key. The offline provider never sends address queries.
class Geoapify implements MapServices {
  Geoapify(this.key);
  final String key;
  @override
  String tileUrl(bool dark) =>
      'https://maps.geoapify.com/v1/tile/${dark ? 'dark-matter' : 'positron'}/{z}/{x}/{y}.png?apiKey=$key';
  Future<List> _get(String path, Map<String, String> params) async {
    final r = await http
        .get(Uri.https('api.geoapify.com', path, {...params, 'apiKey': key}))
        .timeout(const Duration(seconds: 5));
    if (r.statusCode != 200) {
      throw StateError('Provider returned ${r.statusCode}');
    }
    return jsonDecode(r.body)['features'];
  }

  Stop _stop(Map f) {
    final p = f['properties'], xy = f['geometry']['coordinates'];
    final n = p['name'] ?? p['address_line1'] ?? p['formatted'];
    final a = p['formatted'] ?? n;
    return Stop(n, n, a, a, LatLng(xy[1], xy[0]));
  }

  @override
  Future<List<Stop>> search(String query, String language) async => (await _get(
    '/v1/geocode/autocomplete',
    {'text': query, 'lang': language, 'limit': '6'},
  )).map((f) => _stop(f)).toList();
  @override
  Future<Stop> reverse(LatLng point, String language) async {
    final results = await _get('/v1/geocode/reverse', {
      'lat': '${point.latitude}',
      'lon': '${point.longitude}',
      'lang': language,
    });
    return results.isEmpty ? Stop.pin(point) : _stop(results.first);
  }

  @override
  Future<PathEstimate> route(LatLng from, LatLng to) async {
    final f = (await _get('/v1/routing', {
      'waypoints':
          '${from.latitude},${from.longitude}|${to.latitude},${to.longitude}',
      'mode': 'drive',
    })).first;
    return PathEstimate(
      [
        for (final section in f['geometry']['coordinates'])
          for (final p in section) LatLng(p[1], p[0]),
      ],
      live: true,
      duration: (f['properties']['time'] / 60).ceil(),
    );
  }
}

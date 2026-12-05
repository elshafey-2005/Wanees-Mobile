import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AirportPlace {
  final String id;
  final String name;
  final String type;
  final int floor;
  final double lat;
  final double lng;
  final Map<String, dynamic> rawProperties;

  const AirportPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.floor,
    required this.lat,
    required this.lng,
    required this.rawProperties,
  });

  IconData get icon {
    switch (type) {
      case 'gate':
        return Icons.door_sliding_outlined;
      case 'restroom':
        return Icons.wc;
      case 'prayer':
        return Icons.mosque_outlined;
      case 'food':
      case 'dining':
        return Icons.local_cafe_outlined;
      case 'shop':
        return Icons.shopping_bag_outlined;
      case 'elevator':
        return Icons.elevator_outlined;
      case 'info':
        return Icons.help_outline;
      case 'baggage':
        return Icons.luggage_outlined;
      case 'atm':
      case 'bank':
        return Icons.payments_outlined;
      default:
        return Icons.place_outlined;
    }
  }

  String get typeLabel {
    switch (type) {
      case 'gate':
        return 'بوابة سفر';
      case 'restroom':
        return 'حمامات';
      case 'prayer':
        return 'مصلى';
      case 'food':
      case 'dining':
        return 'أكل وكافيه';
      case 'shop':
        return 'سوق حرة ومتاجر';
      case 'elevator':
        return 'مصعد / أسانسير';
      case 'info':
        return 'استعلامات';
      case 'baggage':
        return 'استلام الأمتعة';
      case 'atm':
      case 'bank':
        return 'صرافة وبنك';
      default:
        return 'مكان بالصالة';
    }
  }

  String get floorLabel => floor == 1 ? 'الدور الأول' : 'الدور التاني';
}

class MapService {
  static const sourceId = 'airport';
  static const assetPath = 'assets/geojson/airport.geojson';

  static const shellLayer = 'shell';
  static const roomsLayer = 'rooms';
  static const outlineLayer = 'outline';
  static const hereLayer = 'here';
  static const allLayers = [shellLayer, roomsLayer, outlineLayer, hereLayer];

  static List<AirportPlace>? _cachedPlaces;

  static Future<Map<String, dynamic>> loadGeoJson() async {
    final raw = await rootBundle.loadString(assetPath);
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// فلتر كل layer حسب الدور المختار.
  static List<Object> filterFor(String layerId, int floor) {
    final floorEq = ['==', ['get', 'floor'], floor];
    switch (layerId) {
      case shellLayer:
        return ['all', floorEq, ['==', ['get', 'type'], 'hall']];
      case roomsLayer:
        return ['all', floorEq, ['!=', ['get', 'type'], 'hall']];
      case hereLayer:
        return ['all', floorEq, ['==', ['get', 'type'], 'here']];
      default:
        return floorEq;
    }
  }

  static Future<List<AirportPlace>> loadAllPlaces() async {
    if (_cachedPlaces != null) return _cachedPlaces!;
    final geojson = await loadGeoJson();
    final features = (geojson['features'] as List?) ?? [];
    final List<AirportPlace> list = [];

    for (final feat in features) {
      if (feat is Map) {
        final props = Map<String, dynamic>.from((feat['properties'] as Map?) ?? {});
        final geom = feat['geometry'] as Map?;
        final type = props['type']?.toString() ?? '';
        if (type == 'hall' || type == 'here') continue;

        final name = props['name']?.toString() ?? 'مكان';
        final floor = (props['floor'] as num?)?.toInt() ?? 1;
        final id = props['id']?.toString() ?? '';

        double lat = 30.1116;
        double lng = 31.4001;

        if (geom != null) {
          final coords = geom['coordinates'];
          if (coords is List && coords.isNotEmpty) {
            if (geom['type'] == 'Polygon' && coords[0] is List) {
              final pts = coords[0] as List;
              double sumLat = 0, sumLng = 0;
              int count = 0;
              for (final pt in pts) {
                if (pt is List && pt.length >= 2) {
                  sumLng += (pt[0] as num).toDouble();
                  sumLat += (pt[1] as num).toDouble();
                  count++;
                }
              }
              if (count > 0) {
                lat = sumLat / count;
                lng = sumLng / count;
              }
            } else if (geom['type'] == 'Point' && coords.length >= 2) {
              lng = (coords[0] as num).toDouble();
              lat = (coords[1] as num).toDouble();
            }
          }
        }

        list.add(AirportPlace(
          id: id,
          name: name,
          type: type,
          floor: floor,
          lat: lat,
          lng: lng,
          rawProperties: props,
        ));
      }
    }
    _cachedPlaces = list;
    return list;
  }

  static Future<List<AirportPlace>> searchPlaces(String query) async {
    final all = await loadAllPlaces();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;

    return all.where((p) {
      final normName = _normalizeArabic(p.name.toLowerCase());
      final normQuery = _normalizeArabic(q);
      final normType = _normalizeArabic(p.typeLabel.toLowerCase());
      return normName.contains(normQuery) ||
          normType.contains(normQuery) ||
          p.type.toLowerCase().contains(q);
    }).toList();
  }

  static String _normalizeArabic(String text) {
    return text
        .replaceAll(RegExp(r'[أإآآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  static const List<Object> typeColors = [
    'match', ['get', 'type'],
    'gate', '#F2A93B',
    'restroom', '#2A8C96',
    'prayer', '#1B6F7A',
    'food', '#F7D9A0',
    'shop', '#C9D6DC',
    'elevator', '#0B3A4F',
    'info', '#A9C7CF',
    '#DDDDDD',
  ];
}

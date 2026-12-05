import 'dart:math' show Point;
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/theme.dart';
import '../services/map_service.dart';
import '../widgets/help_sheet.dart';
import '../widgets/search_sheet.dart';

class MapScreen extends StatefulWidget {
  final AirportPlace? initialPlace;
  const MapScreen({super.key, this.initialPlace});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _style =
      '{"version":8,"sources":{},"layers":[{"id":"bg","type":"background","paint":{"background-color":"#F7F5F2"}}]}';

  static const _typeLabels = {
    'gate': 'بوابة سفر',
    'restroom': 'حمامات',
    'prayer': 'مصلى',
    'food': 'أكل وكافيه',
    'shop': 'سوق حرة ومتاجر',
    'elevator': 'أسانسير / مصعد',
    'info': 'استعلامات',
    'baggage': 'استلام الأمتعة',
    'bank': 'صرافة وبنك',
  };

  MapLibreMapController? _c;
  int _floor = 1;
  bool _ready = false;
  Map<String, dynamic>? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.initialPlace != null) {
      _floor = widget.initialPlace!.floor;
      _selected = widget.initialPlace!.rawProperties;
    }
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPlace != null && widget.initialPlace != oldWidget.initialPlace) {
      _selectPlace(widget.initialPlace!);
    }
  }

  Future<void> _selectPlace(AirportPlace place) async {
    await _setFloor(place.floor);
    setState(() {
      _selected = place.rawProperties;
    });
    _c?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(place.lat, place.lng), 18.5));
  }

  Future<void> _onStyleLoaded() async {
    final c = _c;
    if (c == null) return;
    final data = await MapService.loadGeoJson();
    await c.addGeoJsonSource(MapService.sourceId, data);

    await c.addFillLayer(MapService.sourceId, MapService.shellLayer,
        const FillLayerProperties(fillColor: '#EDE8E0'),
        filter: MapService.filterFor(MapService.shellLayer, _floor));
    await c.addFillLayer(
        MapService.sourceId,
        MapService.roomsLayer,
        const FillLayerProperties(fillColor: MapService.typeColors, fillOpacity: 0.95),
        filter: MapService.filterFor(MapService.roomsLayer, _floor));
    await c.addLineLayer(MapService.sourceId, MapService.outlineLayer,
        const LineLayerProperties(lineColor: '#0B3A4F', lineWidth: 1.4),
        filter: MapService.filterFor(MapService.outlineLayer, _floor));
    await c.addCircleLayer(
        MapService.sourceId,
        MapService.hereLayer,
        const CircleLayerProperties(
            circleColor: '#F2A93B',
            circleRadius: 9,
            circleStrokeColor: '#FFFFFF',
            circleStrokeWidth: 3),
        filter: MapService.filterFor(MapService.hereLayer, _floor));

    if (mounted) setState(() => _ready = true);

    if (widget.initialPlace != null) {
      _selectPlace(widget.initialPlace!);
    }
  }

  Future<void> _setFloor(int floor) async {
    final c = _c;
    if (c == null || !_ready) return;
    setState(() {
      _floor = floor;
      _selected = null;
    });
    for (final id in MapService.allLayers) {
      await c.setFilter(id, MapService.filterFor(id, floor));
    }
  }

  Future<void> _onMapClick(Point<double> point, LatLng latLng) async {
    final c = _c;
    if (c == null || !_ready) return;
    final feats =
        await c.queryRenderedFeatures(point, [MapService.roomsLayer], null);
    if (!mounted) return;
    setState(() {
      _selected = feats.isEmpty
          ? null
          : Map<String, dynamic>.from((feats.first as Map)['properties'] as Map);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      MapLibreMap(
        styleString: _style,
        initialCameraPosition:
            const CameraPosition(target: LatLng(30.1116, 31.4001), zoom: 17.6),
        onMapCreated: (c) => _c = c,
        onStyleLoadedCallback: _onStyleLoaded,
        onMapClick: _onMapClick,
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        compassEnabled: false,
      ),
      // أزرار تبديل الدور
      PositionedDirectional(
        top: 0,
        end: 16,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(children: [
                _floorBtn(2),
                const Divider(height: 1, color: AppColors.border),
                _floorBtn(1),
              ]),
            ),
          ),
        ),
      ),
      // عنوان + زرار البحث العلوي
      PositionedDirectional(
        top: 0,
        start: 16,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                      color: AppColors.navy, borderRadius: BorderRadius.circular(16)),
                  child: Text('مبنى ٢ · الدور ${_floor == 1 ? 'الأول' : 'التاني'}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => showSearchSheet(context, onPlaceSelected: _selectPlace),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border)),
                    child: const Icon(Icons.search, color: AppColors.navy),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // كارت تفاصيل المكان
      if (_selected != null)
        Positioned(
          left: 16,
          right: 16,
          bottom: 96,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border)),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${_selected!['name']}',
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  Text(_typeLabels['${_selected!['type']}'] ?? 'مكان بالمطار',
                      style: const TextStyle(color: AppColors.muted)),
                ]),
              ),
              IconButton(
                  onPressed: () => setState(() => _selected = null),
                  icon: const Icon(Icons.close)),
            ]),
          ),
        ),
      // زرار المساعدة
      Positioned(
        left: 16,
        right: 16,
        bottom: 16,
        child: GestureDetector(
          onTap: () => showHelpSheet(context,
              location: 'مبنى ٢ · الدور ${_floor == 1 ? 'الأول' : 'التاني'}'),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
                color: AppColors.orange, borderRadius: BorderRadius.circular(22)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
              Icon(Icons.help_outline, color: AppColors.navy),
              SizedBox(width: 10),
              Text('اطلب ونيس',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      ),
      if (!_ready) const Center(child: CircularProgressIndicator(color: AppColors.orange)),
    ]);
  }

  Widget _floorBtn(int f) {
    final on = _floor == f;
    return GestureDetector(
      onTap: () => _setFloor(f),
      child: Container(
        width: 58,
        height: 54,
        decoration: BoxDecoration(
          color: on ? AppColors.navy : Colors.transparent,
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(f == 2 ? 17 : 0),
              bottom: Radius.circular(f == 1 ? 17 : 0)),
        ),
        alignment: Alignment.center,
        child: Text('$f',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: on ? Colors.white : AppColors.navy)),
      ),
    );
  }
}

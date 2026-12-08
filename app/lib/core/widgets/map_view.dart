import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';
import '../utils/geo.dart';

/// A point to show on the map.
class MapPin {
  const MapPin({required this.id, required this.lat, required this.lng, required this.kind, this.title, this.rotation = 0});
  final String id;
  final double lat;
  final double lng;
  final PinKind kind;
  final String? title;
  final double rotation;
}

enum PinKind { pickup, destination, ambulance, patient }

/// Google Map with AMBULINK styling conventions, fit-to-pins and optional route.
class MapView extends StatefulWidget {
  const MapView({
    super.key,
    required this.pins,
    this.encodedRoute,
    this.showMyLocation = true,
    this.onCameraIdle,
    this.onCameraMove,
    this.fitToPins = true,
    this.padding = EdgeInsets.zero,
    this.initialLat,
    this.initialLng,
  });

  final List<MapPin> pins;
  final String? encodedRoute;
  final bool showMyLocation;
  final void Function(double lat, double lng)? onCameraIdle;
  final void Function(double lat, double lng)? onCameraMove;
  final bool fitToPins;
  final EdgeInsets padding;
  final double? initialLat;
  final double? initialLng;

  @override
  State<MapView> createState() => MapViewState();
}

class MapViewState extends State<MapView> {
  GoogleMapController? _controller;
  LatLng? _center;
  String _lastFitKey = '';

  static double _hue(PinKind k) => switch (k) {
        PinKind.pickup => BitmapDescriptor.hueRed,
        PinKind.destination => BitmapDescriptor.hueAzure,
        PinKind.ambulance => BitmapDescriptor.hueOrange,
        PinKind.patient => BitmapDescriptor.hueViolet,
      };

  Future<void> moveTo(double lat, double lng, {double zoom = 15.5}) async {
    await _controller?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(lat, lng), zoom));
  }

  void _fit() {
    final c = _controller;
    if (c == null || !widget.fitToPins || widget.pins.isEmpty) return;
    // Refit only when the set of pins changes meaningfully (not on every GPS tick).
    final key = widget.pins.map((p) => '${p.id}:${p.lat.toStringAsFixed(2)},${p.lng.toStringAsFixed(2)}').join('|');
    if (key == _lastFitKey) return;
    _lastFitKey = key;
    if (widget.pins.length == 1) {
      c.animateCamera(CameraUpdate.newLatLngZoom(LatLng(widget.pins.first.lat, widget.pins.first.lng), 15));
      return;
    }
    var minLat = 90.0, maxLat = -90.0, minLng = 180.0, maxLng = -180.0;
    for (final p in widget.pins) {
      minLat = math.min(minLat, p.lat);
      maxLat = math.max(maxLat, p.lat);
      minLng = math.min(minLng, p.lng);
      maxLng = math.max(maxLng, p.lng);
    }
    if ((maxLat - minLat).abs() < 0.002 && (maxLng - minLng).abs() < 0.002) {
      c.animateCamera(CameraUpdate.newLatLngZoom(LatLng(minLat, minLng), 16));
      return;
    }
    c.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng)),
      72,
    ));
  }

  @override
  void didUpdateWidget(covariant MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.pins.isNotEmpty ? widget.pins.first : null;
    final start = LatLng(
      widget.initialLat ?? first?.lat ?? AppConfig.defaultLat,
      widget.initialLng ?? first?.lng ?? AppConfig.defaultLng,
    );
    final route = widget.encodedRoute;
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: start, zoom: 14.5),
      myLocationEnabled: widget.showMyLocation,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      padding: widget.padding,
      onMapCreated: (c) {
        _controller = c;
        _fit();
      },
      onCameraMove: (p) {
        _center = p.target;
        widget.onCameraMove?.call(p.target.latitude, p.target.longitude);
      },
      onCameraIdle: () {
        final c = _center;
        if (c != null) widget.onCameraIdle?.call(c.latitude, c.longitude);
      },
      markers: {
        for (final p in widget.pins)
          Marker(
            markerId: MarkerId(p.id),
            position: LatLng(p.lat, p.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(_hue(p.kind)),
            rotation: p.rotation,
            flat: p.kind == PinKind.ambulance,
            infoWindow: p.title == null ? InfoWindow.noText : InfoWindow(title: p.title),
          ),
      },
      polylines: {
        if (route != null && route.isNotEmpty)
          Polyline(
            polylineId: const PolylineId('route'),
            color: AppColors.navy,
            width: 5,
            points: [for (final (lat, lng) in decodePolyline(route)) LatLng(lat, lng)],
          ),
      },
    );
  }
}

/// Fixed pin drawn over the map centre for "move the map to choose" pickers.
class CenterPin extends StatelessWidget {
  const CenterPin({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: Icon(Icons.location_on, size: 48, color: color, shadows: const [Shadow(blurRadius: 8, color: Colors.black26)]),
        ),
      ),
    );
  }
}

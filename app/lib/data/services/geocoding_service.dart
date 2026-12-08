import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geo;

import '../models/models.dart';

/// Uses the device's platform geocoder (no API key, no data sent to our servers).
class GeocodingService {
  final _geocoding = geo.Geocoding();

  Future<String> addressFor(double lat, double lng) async {
    try {
      final marks = await _geocoding.placemarkFromCoordinates(lat, lng);
      if (marks.isEmpty) return '';
      final p = marks.first;
      final parts = <String?>[p.name, p.street, p.subLocality, p.locality]
          .whereType<String>()
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty && !RegExp(r'^[A-Z0-9]{4}\+[A-Z0-9]{2,3}').hasMatch(s))
          .toSet()
          .toList();
      return parts.take(3).join(', ');
    } catch (_) {
      return '';
    }
  }

  /// Searches for places; results are biased to Nepal.
  Future<List<Place>> search(String query) async {
    final q = query.trim();
    if (q.length < 3) return const [];
    try {
      final locs = await _geocoding.locationFromAddress(q.toLowerCase().contains('nepal') ? q : '$q, Nepal');
      final results = <Place>[];
      for (final l in locs.take(5)) {
        final addr = await addressFor(l.latitude, l.longitude);
        results.add(Place(lat: l.latitude, lng: l.longitude, address: addr.isEmpty ? q : '$q — $addr'));
      }
      return results;
    } catch (_) {
      return const [];
    }
  }
}

final geocodingServiceProvider = Provider<GeocodingService>((ref) => GeocodingService());

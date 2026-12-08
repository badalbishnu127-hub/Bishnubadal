import 'dart:math' as math;

/// Geohash encoding (same algorithm as geofire-common used on the server).
class Geohash {
  Geohash._();
  static const _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  static String encode(double lat, double lng, {int precision = 10}) {
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      throw ArgumentError('Invalid coordinates: $lat,$lng');
    }
    var latMin = -90.0, latMax = 90.0, lngMin = -180.0, lngMax = 180.0;
    final buffer = StringBuffer();
    var bit = 0, ch = 0;
    var even = true;
    while (buffer.length < precision) {
      if (even) {
        final mid = (lngMin + lngMax) / 2;
        if (lng >= mid) {
          ch = (ch << 1) | 1;
          lngMin = mid;
        } else {
          ch = ch << 1;
          lngMax = mid;
        }
      } else {
        final mid = (latMin + latMax) / 2;
        if (lat >= mid) {
          ch = (ch << 1) | 1;
          latMin = mid;
        } else {
          ch = ch << 1;
          latMax = mid;
        }
      }
      even = !even;
      if (++bit == 5) {
        buffer.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }
    return buffer.toString();
  }
}

class GeoMath {
  GeoMath._();
  static const _earthKm = 6371.0088;

  /// Must match functions/src/domain/geo.ts.
  static const roadDetourFactor = 1.35;
  static const approxSpeedKmh = 25.0;

  static double haversineKm(double lat1, double lng1, double lat2, double lng2) {
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLng = rad(lng2 - lng1);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * _earthKm * math.asin(math.min(1, math.sqrt(h)));
  }

  /// Approximate ETA in minutes for live display (clearly labelled "approx." in UI).
  static int approxEtaMinutes(double straightKm) {
    final road = straightKm * roadDetourFactor;
    return math.max(1, (road / approxSpeedKmh * 60).round());
  }
}

/// Decodes a Google encoded polyline into (lat, lng) pairs.
List<(double, double)> decodePolyline(String encoded) {
  final points = <(double, double)>[];
  var index = 0, lat = 0, lng = 0;
  while (index < encoded.length) {
    var shift = 0, result = 0, b = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20 && index < encoded.length);
    lat += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    shift = 0;
    result = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20 && index < encoded.length);
    lng += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    points.add((lat / 1e5, lng / 1e5));
  }
  return points;
}

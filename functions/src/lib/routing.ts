import { logger } from 'firebase-functions';
import { defineString } from 'firebase-functions/params';
import { approxEtaMinutes, approxRoadKm } from '../domain/geo';
import { LatLng } from '../domain/types';

/**
 * Server-side Google Routes API key. Kept on the server (functions/.env.<project>
 * or `firebase functions:config`) and never shipped in the mobile app. Optional:
 * without it, distances and ETAs are approximate and flagged as such.
 */
const routesApiKey = defineString('GOOGLE_ROUTES_API_KEY', { default: '' });

export interface RouteResult {
  distanceKm: number;
  durationMinutes: number;
  encodedPolyline: string | null;
  approximate: boolean;
}

export function approximateRoute(origin: LatLng, destination: LatLng): RouteResult {
  const km = approxRoadKm(origin, destination);
  return {
    distanceKm: Math.round(km * 10) / 10,
    durationMinutes: approxEtaMinutes(km),
    encodedPolyline: null,
    approximate: true,
  };
}

export async function computeRoute(origin: LatLng, destination: LatLng): Promise<RouteResult> {
  const key = routesApiKey.value();
  if (!key) return approximateRoute(origin, destination);
  try {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 6000);
    const res = await fetch('https://routes.googleapis.com/directions/v2:computeRoutes', {
      method: 'POST',
      signal: controller.signal,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': key,
        'X-Goog-FieldMask': 'routes.distanceMeters,routes.duration,routes.polyline.encodedPolyline',
      },
      body: JSON.stringify({
        origin: { location: { latLng: { latitude: origin.lat, longitude: origin.lng } } },
        destination: { location: { latLng: { latitude: destination.lat, longitude: destination.lng } } },
        travelMode: 'DRIVE',
        routingPreference: 'TRAFFIC_AWARE',
      }),
    });
    clearTimeout(timer);
    if (!res.ok) throw new Error(`Routes API HTTP ${res.status}`);
    const json = (await res.json()) as {
      routes?: { distanceMeters?: number; duration?: string; polyline?: { encodedPolyline?: string } }[];
    };
    const r = json.routes?.[0];
    if (!r || typeof r.distanceMeters !== 'number') throw new Error('No route');
    const seconds = parseInt(String(r.duration ?? '0').replace('s', ''), 10) || 0;
    return {
      distanceKm: Math.round((r.distanceMeters / 1000) * 10) / 10,
      durationMinutes: Math.max(1, Math.round(seconds / 60)),
      encodedPolyline: r.polyline?.encodedPolyline ?? null,
      approximate: false,
    };
  } catch (err) {
    logger.warn('Routes API failed, using approximation', { err: String(err) });
    return approximateRoute(origin, destination);
  }
}

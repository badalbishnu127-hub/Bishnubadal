import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/failure.dart';
import 'firebase_providers.dart';

/// Thin wrapper over Cloud Functions callables: timeouts, retries for
/// idempotent reads, and conversion of errors to [AppFailure].
class FunctionsService {
  FunctionsService(this._functions);
  final FirebaseFunctions _functions;

  Future<Map<String, dynamic>> call(
    String name, [
    Map<String, dynamic> data = const {},
    bool idempotent = false,
    Duration timeout = const Duration(seconds: 30),
  ]) async {
    final attempts = idempotent ? 3 : 1;
    Object? lastError;
    for (var i = 0; i < attempts; i++) {
      try {
        final callable = _functions.httpsCallable(name, options: HttpsCallableOptions(timeout: timeout));
        final res = await callable.call<Object?>(data);
        final v = res.data;
        if (v is Map) return Map<String, dynamic>.from(v);
        return <String, dynamic>{'value': v};
      } on FirebaseFunctionsException catch (e) {
        lastError = e;
        final transient = e.code == 'unavailable' || e.code == 'deadline-exceeded';
        if (!transient || i == attempts - 1) break;
      } catch (e) {
        lastError = e;
        if (i == attempts - 1) break;
      }
      await Future<void>.delayed(Duration(milliseconds: 600 * (i + 1)));
    }
    throw AppFailure.from(lastError ?? 'unknown');
  }
}

final functionsServiceProvider = Provider<FunctionsService>(
  (ref) => FunctionsService(ref.watch(functionsProvider)),
);

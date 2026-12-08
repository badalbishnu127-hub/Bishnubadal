import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// A user-presentable error. `message` is already safe to show.
class AppFailure implements Exception {
  const AppFailure(this.message, {this.code, this.details});
  final String message;
  final String? code;
  final Object? details;

  bool get isNetwork => code == 'unavailable' || code == 'network' || code == 'deadline-exceeded';

  /// Maps Firebase / platform exceptions to readable messages. Server callable
  /// errors already carry localised-safe messages from the backend.
  static AppFailure from(Object error, {String fallback = 'Something went wrong. Please try again.'}) {
    if (error is AppFailure) return error;
    if (error is FirebaseFunctionsException) {
      final msg = (error.message?.isNotEmpty ?? false) && error.code != 'internal' ? error.message! : fallback;
      return AppFailure(msg, code: error.code, details: error.details);
    }
    if (error is FirebaseAuthException) {
      return AppFailure(error.message ?? fallback, code: error.code);
    }
    if (error is FirebaseException) {
      if (error.code == 'unavailable') {
        return const AppFailure('No connection to the server. Check your internet.', code: 'unavailable');
      }
      if (error.code == 'permission-denied') {
        return const AppFailure('You do not have access to this.', code: 'permission-denied');
      }
      return AppFailure(fallback, code: error.code);
    }
    if (error is SocketException || error is TimeoutException) {
      return const AppFailure('No internet connection. Please try again.', code: 'network');
    }
    return AppFailure(fallback);
  }

  @override
  String toString() => message;
}

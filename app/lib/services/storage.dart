import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'vault.dart';

/// Local, on-device storage. Contacts and history stay on the phone; they are
/// sent to the backend only as part of an emergency.
class Storage {
  static const _kSettings = 'gpvc.settings';
  static const _kContacts = 'gpvc.contacts';
  static const _kHistory = 'gpvc.history';
  static const _kVault = 'gpvc.vault';
  static const _kLockout = 'gpvc.lockout';

  late SharedPreferences _p;

  Future<void> init() async => _p = await SharedPreferences.getInstance();

  AppSettings loadSettings() {
    final raw = _p.getString(_kSettings);
    if (raw == null) return AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings s) => _p.setString(_kSettings, s.encode());

  List<TrustedContact> loadContacts() {
    final raw = _p.getString(_kContacts);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => TrustedContact.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveContacts(List<TrustedContact> c) =>
      _p.setString(_kContacts, jsonEncode(c.map((e) => e.toJson()).toList()));

  List<AlertRecord> loadHistory() {
    final raw = _p.getString(_kHistory);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => AlertRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<AlertRecord> h) => _p.setString(
      _kHistory, jsonEncode(h.take(100).map((e) => e.toJson()).toList()));

  SealedVault? loadVault() {
    final raw = _p.getString(_kVault);
    if (raw == null) return null;
    try {
      return SealedVault.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveVault(SealedVault? v) =>
      v == null ? _p.remove(_kVault) : _p.setString(_kVault, jsonEncode(v.toJson()));

  Lockout loadLockout() {
    final raw = _p.getString(_kLockout);
    try {
      return Lockout.fromJson(raw == null ? null : jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Lockout();
    }
  }

  Future<void> saveLockout(Lockout l) => _p.setString(_kLockout, jsonEncode(l.toJson()));

  Future<void> wipe() async {
    await _p.remove(_kVault);
    await _p.remove(_kLockout);
    await _p.remove(_kSettings);
    await _p.remove(_kContacts);
    await _p.remove(_kHistory);
  }
}

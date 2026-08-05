import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/error/api_exception.dart';
import '../core/models/bank_user.dart';
import '../core/network/api_client.dart';
import '../core/services/bank_api.dart';

class AppUser {
  const AppUser({
    required this.phoneNumber,
    this.name,
    this.title = 'Veegil Customer',
    this.profilePhotoPath,
    this.balance = 0,
    this.created,
  });

  final String phoneNumber;
  final String? name;
  final String title;
  final String? profilePhotoPath;
  final double balance;
  final DateTime? created;

  String get displayName {
    final n = name?.trim();
    if (n != null && n.isNotEmpty) return n;
    return phoneNumber;
  }

  /// Kept for existing screens that read `email`.
  String get email => phoneNumber;

  AppUser copyWith({
    String? phoneNumber,
    String? name,
    String? title,
    String? profilePhotoPath,
    double? balance,
    DateTime? created,
    bool clearPhoto = false,
  }) {
    return AppUser(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      title: title ?? this.title,
      profilePhotoPath: clearPhoto ? null : (profilePhotoPath ?? this.profilePhotoPath),
      balance: balance ?? this.balance,
      created: created ?? this.created,
    );
  }

  String get initials {
    final label = displayName.trim();
    final parts = label.split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final s = parts.first.replaceAll(RegExp(r'\D'), '');
      if (s.length >= 2) return s.substring(s.length - 2);
      if (parts.first.length >= 2) return parts.first.substring(0, 2).toUpperCase();
      return parts.first.toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory AppUser.fromBankUser(BankUser user, {String? name, String? photo, String? title}) {
    return AppUser(
      phoneNumber: user.phoneNumber,
      name: name,
      title: title ?? 'Veegil Customer',
      profilePhotoPath: photo,
      balance: user.balance,
      created: user.created,
    );
  }
}

class AuthProvider extends ChangeNotifier {
  AuthProvider({ApiClient? apiClient})
      : _client = apiClient ?? ApiClient() {
    _authApi = AuthApi(_client);
    _client.setTokenReader(() async => _token);
    _client.onUnauthorized = _handleUnauthorized;
    _restore();
  }

  static const _kToken = 'auth_token';
  static const _kPhone = 'auth_phone';
  static const _kName = 'auth_name';
  static const _kTitle = 'auth_title';
  static const _kPhoto = 'auth_profile_photo_path';
  static const _kBalance = 'auth_balance';

  final ApiClient _client;
  late final AuthApi _authApi;

  AppUser? _user;
  String? _token;
  bool _isLoggedIn = false;
  bool _ready = false;
  bool _busy = false;
  String? _lastError;

  ApiClient get client => _client;
  bool get isReady => _ready;
  bool get isLoggedIn => _isLoggedIn;
  bool get isBusy => _busy;
  String? get lastError => _lastError;
  String? get token => _token;
  AppUser? get user => _user;

  Future<void> _restore() async {
    try {
      final p = await SharedPreferences.getInstance();
      _token = p.getString(_kToken);
      if (_token != null && _token!.isNotEmpty) {
        final phone = p.getString(_kPhone) ?? '';
        final name = p.getString(_kName);
        final titleRaw = p.getString(_kTitle) ?? 'Veegil Customer';
        final title = titleRaw.contains('FinPay') ? 'Veegil Customer' : titleRaw;
        if (title != titleRaw) await p.setString(_kTitle, title);
        final photo = p.getString(_kPhoto);
        final balance = p.getDouble(_kBalance) ?? 0;
        _user = AppUser(
          phoneNumber: phone,
          name: name,
          title: title,
          profilePhotoPath: photo,
          balance: balance,
        );
        _isLoggedIn = true;
        // Refresh profile in background; logout on hard auth failure.
        unawaited(_refreshProfileQuietly());
      }
    } catch (_) {
      _isLoggedIn = false;
      _token = null;
      _user = null;
    } finally {
      _ready = true;
      notifyListeners();
    }
  }

  Future<void> _refreshProfileQuietly() async {
    try {
      final me = await _authApi.me();
      if (_token == null) return;
      await _persistSession(token: _token!, user: me, keepLocalProfile: true);
      notifyListeners();
    } on ApiException catch (e) {
      // Expired/invalid token → force re-login. Timeouts keep the cached session.
      if (e.isUnauthorized) {
        await logout();
      }
    } catch (_) {
      // Keep cached session offline; screens can retry.
    }
  }

  Future<bool> login({
    required String phoneNumber,
    required String password,
  }) async {
    return _authenticate(
      () => _authApi.login(phoneNumber: phoneNumber, password: password),
    );
  }

  Future<bool> signup({
    required String phoneNumber,
    required String password,
    String? name,
  }) async {
    final ok = await _authenticate(
      () => _authApi.signup(phoneNumber: phoneNumber, password: password),
    );
    if (ok && name != null && name.trim().isNotEmpty) {
      await updateProfile(name: name.trim());
    }
    return ok;
  }

  Future<bool> _authenticate(Future<AuthSession> Function() call) async {
    _busy = true;
    _lastError = null;
    notifyListeners();
    try {
      final session = await call();
      if (session.token.isEmpty) {
        throw const ApiException(message: 'Login succeeded but no token was returned.');
      }
      await _persistSession(token: session.token, user: session.user);
      return true;
    } on ApiException catch (e) {
      _lastError = e.message;
      return false;
    } catch (e) {
      _lastError = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _persistSession({
    required String token,
    required BankUser user,
    bool keepLocalProfile = false,
  }) async {
    final p = await SharedPreferences.getInstance();
    final existingName = keepLocalProfile ? p.getString(_kName) : p.getString(_kName);
    final existingTitle = p.getString(_kTitle) ?? 'Veegil Customer';
    final photo = p.getString(_kPhoto);

    _token = token;
    _isLoggedIn = true;
    _user = AppUser.fromBankUser(
      user,
      name: existingName,
      photo: photo,
      title: existingTitle,
    );

    await p.setString(_kToken, token);
    await p.setString(_kPhone, user.phoneNumber);
    await p.setDouble(_kBalance, user.balance);
    if (existingName != null) await p.setString(_kName, existingName);
    await p.setString(_kTitle, existingTitle);
  }

  Future<BankUser?> refreshProfile() async {
    try {
      final me = await _authApi.me();
      if (_token != null) {
        await _persistSession(token: _token!, user: me, keepLocalProfile: true);
      }
      return me;
    } on ApiException catch (e) {
      _lastError = e.message;
      if (e.isUnauthorized) {
        await logout();
      }
      return null;
    } catch (_) {
      _lastError = 'Could not refresh profile. Please try again.';
      return null;
    } finally {
      notifyListeners();
    }
  }

  void updateBalance(double balance) {
    if (_user == null) return;
    _user = _user!.copyWith(balance: balance);
    SharedPreferences.getInstance().then((p) => p.setDouble(_kBalance, balance));
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? title,
    String? profilePhotoPath,
    bool clearPhoto = false,
  }) async {
    if (_user == null) return;
    final p = await SharedPreferences.getInstance();
    final next = _user!.copyWith(
      name: name,
      phoneNumber: email ?? _user!.phoneNumber,
      title: title,
      profilePhotoPath: profilePhotoPath,
      clearPhoto: clearPhoto,
    );
    _user = next;
    if (name != null) await p.setString(_kName, name);
    await p.setString(_kPhone, next.phoneNumber);
    await p.setString(_kTitle, next.title);
    if (clearPhoto || profilePhotoPath != null) {
      if (clearPhoto) {
        await p.remove(_kPhoto);
      } else if (profilePhotoPath != null) {
        await p.setString(_kPhoto, profilePhotoPath);
      }
    }
    notifyListeners();
  }

  Future<void> _handleUnauthorized() async {
    await logout();
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    _isLoggedIn = false;
    _token = null;
    _user = null;
    _busy = false;
    _lastError = null;
    await p.remove(_kToken);
    await p.remove(_kPhone);
    await p.remove(_kBalance);
    notifyListeners();
  }

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }
}

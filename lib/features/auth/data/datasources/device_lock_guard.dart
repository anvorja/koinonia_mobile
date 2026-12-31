import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/repositories/lock_guard.dart';

/// The answers come from MainActivity.kt and AppDelegate.swift.
class DeviceLockGuard implements LockGuard {
  const DeviceLockGuard();

  static const _channel = MethodChannel('com.koinonia.app/lock');

  @override
  Future<void> remember() => _ask('remember');

  @override
  Future<bool> changed() async => await _ask('changed') ?? false;

  @override
  Future<void> forget() => _ask('forget');

  Future<bool?> _ask(String what) async {
    try {
      return await _channel
          .invokeMethod<bool>(what)
          .timeout(const Duration(seconds: 3));
    } on TimeoutException {
      return null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

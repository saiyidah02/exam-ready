import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  BiometricService._();
  static final instance = BiometricService._();
  final _auth = LocalAuthentication();
  final busy = ValueNotifier<bool>(false);

  Future<bool> authenticate(String reason) async {
    if (busy.value) return false;
    busy.value = true;
    try {
      if (!await _auth.isDeviceSupported()) return false;
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: false,
      );
    } catch (error) {
      debugPrint('Device authentication failed: $error');
      return false;
    } finally {
      busy.value = false;
    }
  }
}

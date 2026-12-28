import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../../domain/repositories/phone_lock.dart';

class DevicePhoneLock implements PhoneLock {
  final _auth = LocalAuthentication();

  @override
  Future<Unlock> ask() async {
    try {
      final done = await _auth.authenticate(
        localizedReason: 'Usa tu huella o la clave de este celular.',
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'Abrir la administración',
            signInHint: '',
            cancelButton: 'Volver',
          ),
        ],
      );
      return done ? Unlock.done : Unlock.refused;
    } on LocalAuthException catch (failure) {
      return switch (failure.code) {
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware => Unlock.missing,
        _ => Unlock.refused,
      };
    }
  }
}

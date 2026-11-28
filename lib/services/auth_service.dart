import 'package:local_auth/local_auth.dart';

class AuthService {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> autenticar() async {
    final soportado = await _auth.isDeviceSupported();
    if (!soportado) {
      throw Exception('Este teléfono no tiene seguridad biométrica disponible');
    }

    try {
      return await _auth.authenticate(
        localizedReason: 'Usa tu huella para ver tus reportes',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
          return false;
        case LocalAuthExceptionCode.noCredentialsSet:
          throw Exception(
            'Configura un PIN o huella en tu teléfono para proteger tus reportes',
          );
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          throw Exception('Demasiados intentos fallidos. Espera un momento.');
        default:
          throw Exception('No se pudo verificar tu identidad (${e.code.name})');
      }
    }
  }
}

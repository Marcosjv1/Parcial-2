// local_auth es el paquete que usa la huella / PIN
import 'package:local_auth/local_auth.dart';

// LOGIN BIOMÉTRICO — Usa el paquete local_auth
// SOLID (S): esta clase solo se encarga del login biométrico
class AuthService {
  // Objeto del paquete que hace todo el trabajo
  static final LocalAuthentication _auth = LocalAuthentication();

  // Regresa true si el usuario se identificó correctamente
  static Future<bool> autenticar() async {
    // ¿El teléfono tiene algún método de seguridad
    final soportado = await _auth.isDeviceSupported();
    if (!soportado) {
      // throw = "aviento" el error para que la pantalla de login
      throw Exception('Este teléfono no tiene seguridad biométrica disponible');
    }

    try {
      // Aquí sale la ventanita de Android pidiendo la huella
      return await _auth.authenticate(
        localizedReason: 'Usa tu huella para ver tus reportes', // texto de la ventanita
        biometricOnly: false, // si no hay huella registrada, acepta el PIN
        persistAcrossBackgrounding: true, // si minimizas la app, no se cancela
      );
    } on LocalAuthException catch (e) {
      // Cada error tiene un código
      switch (e.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
          return false; // el usuario cerró el diálogo
        case LocalAuthExceptionCode.noCredentialsSet:
          // El teléfono no tiene ni PIN ni huella configurados
          throw Exception(
            'Configura un PIN o huella en tu teléfono para proteger tus reportes',
          );
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          // Android bloquea la huella un rato si fallas muchas veces
          throw Exception('Demasiados intentos fallidos. Espera un momento.');
        default:
          // Cualquier otro error
          throw Exception('No se pudo verificar tu identidad (${e.code.name})');
      }
    }
  }
}

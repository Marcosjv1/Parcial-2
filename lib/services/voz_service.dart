// speech_to_text convierte lo que hablas en texto
import 'package:speech_to_text/speech_to_text.dart';

// GADGET 2: MICRÓFONO (VOZ A TEXTO)
// SOLID (S): un servicio por gadget
class VozService {
  // El objeto del paquete que controla el micrófono
  final SpeechToText _speech = SpeechToText();

  // Prepara el micrófono (pide permiso la primera vez)
  Future<bool> iniciar({required Function() alTerminar}) async {
    return await _speech.initialize(
      // onStatus se llama cada vez que cambia el estado
      onStatus: (estado) {
        // "done" o "notListening" = el usuario dejó de hablar
        if (estado == 'done' || estado == 'notListening') {
          alTerminar();
        }
      },
      onError: (error) => alTerminar(), // si hay error, también paramos
    );
  }

  // Empieza a escuchar y manda el texto reconocido
  Future<void> escuchar(Function(String texto) alReconocer) async {
    await _speech.listen(
      // Cada vez que reconoce palabras nuevas
      onResult: (resultado) => alReconocer(resultado.recognizedWords),
      // ignore: deprecated_member_use
      localeId: 'es_MX', // reconocer en español de México
    );
  }

  // Apaga el micrófono
  Future<void> detener() async {
    await _speech.stop();
  }
}

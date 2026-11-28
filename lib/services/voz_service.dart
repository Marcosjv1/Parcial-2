import 'package:speech_to_text/speech_to_text.dart';

class VozService {
  final SpeechToText _speech = SpeechToText();

  Future<bool> iniciar({required Function() alTerminar}) async {
    return await _speech.initialize(
      onStatus: (estado) {
        if (estado == 'done' || estado == 'notListening') {
          alTerminar();
        }
      },
      onError: (error) => alTerminar(),
    );
  }

  Future<void> escuchar(Function(String texto) alReconocer) async {
    await _speech.listen(
      onResult: (resultado) => alReconocer(resultado.recognizedWords),
      // ignore: deprecated_member_use
      localeId: 'es_MX',
    );
  }

  Future<void> detener() async {
    await _speech.stop();
  }
}

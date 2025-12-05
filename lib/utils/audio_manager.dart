import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioManager {
  final SpeechToText _speech = SpeechToText();
  bool _isAvailable = false;

  // O erro dizia que 'init' não existia. Aqui está ele:
  Future<bool> init() async {
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      return false;
    }

    _isAvailable = await _speech.initialize(
      onError: (val) => print('Erro Voz: $val'),
      onStatus: (val) => print('Status Voz: $val'),
    );
    return _isAvailable;
  }

  // O erro dizia que 'listen' não existia. Aqui está ele:
  void listen(Function(String) onResult) {
    if (_isAvailable) {
      _speech.listen(
        onResult: (val) => onResult(val.recognizedWords),
        localeId: 'pt_BR',
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        cancelOnError: true,
      );
    }
  }

  // O erro dizia que 'stop' não existia. Aqui está ele:
  Future<void> stop() async {
    await _speech.stop();
  }
  
  bool get isListening => _speech.isListening;
}
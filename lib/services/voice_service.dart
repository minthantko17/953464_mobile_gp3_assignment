import 'dart:async';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceService {
  final SpeechToText _speechToText = SpeechToText();
  Timer? _timer;

  bool get isAvailable => _speechToText.isAvailable;
  bool get isListening => _speechToText.isListening;

  Future<bool> initialize() async {
    return _speechToText.initialize(
      debugLogging: false,
    );
  }

  Future<void> startListening({
    required void Function(SpeechRecognitionResult result) onResult,
    void Function(String errorMessage)? onError,
  }) async {
    if (!isAvailable) {
      final initialized = await initialize();
      if (!initialized) {
        onError?.call('Speech recognition is not available on this device.');
        return;
      }
    }

    await _speechToText.listen(
      onResult: onResult,
      listenMode: ListenMode.confirmation,
      partialResults: true,
      cancelOnError: true,
      localeId: 'en_US',
    );

    // Start 10-second timer for automatic stopping
    _timer = Timer(Duration(seconds: 10), () {
      stopListening();
    });
  }

  Future<void> stopListening() async {
    // Cancel the timer if it's active
    _timer?.cancel();
    _timer = null;

    if (!isListening) {
      return;
    }
    await _speechToText.stop();
  }
}

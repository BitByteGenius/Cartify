import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceSearchController extends GetxController {
  VoiceSearchController({SpeechToText? speech})
      : _speech = speech ?? SpeechToText();

  static VoiceSearchController get instance => Get.find();

  final SpeechToText _speech;

  final RxBool isListening = false.obs;
  final RxBool isInitialized = false.obs;
  final RxString lastRecognizedWords = ''.obs;
  final RxString feedbackMessage = ''.obs;

  Future<bool> _ensureInitialized() async {
    if (isInitialized.value) return true;
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
          }
        },
        onError: (error) {
          isListening.value = false;
          feedbackMessage.value =
              error.errorMsg.isNotEmpty ? error.errorMsg : 'Voice search unavailable';
        },
      );
      isInitialized.value = available;
      return available;
    } catch (_) {
      isInitialized.value = false;
      return false;
    }
  }

  Future<void> startListening({
    required ValueChanged<String> onResult,
  }) async {
    feedbackMessage.value = '';
    final ready = await _ensureInitialized();
    if (!ready) {
      isListening.value = false;
      feedbackMessage.value =
          'Microphone permission is required for voice search.';
      return;
    }

    try {
      isListening.value = true;
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (result) {
          final words = result.recognizedWords.trim();
          lastRecognizedWords.value = words;
          if (words.isNotEmpty) {
            onResult(words);
          }
          if (result.finalResult) {
            isListening.value = false;
          }
        },
      );
    } catch (_) {
      isListening.value = false;
      feedbackMessage.value = 'Unable to start voice recognition.';
    }
  }

  Future<void> stopListening() async {
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
    } catch (_) {}
    isListening.value = false;
  }

  @override
  void onClose() {
    stopListening();
    super.onClose();
  }
}

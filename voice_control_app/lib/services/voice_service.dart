import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter/foundation.dart';

class VoiceService {
  final SpeechToText _speech = SpeechToText();
  bool _isAvailable = false;

  Future<bool> init() async {
    _isAvailable = await _speech.initialize(
      onStatus: (status) => debugPrint('Speech status: $status'),
      onError: (error) => debugPrint('Speech error: $error'),
    );
    return _isAvailable;
  }

  void startListening(Function(String) onResult) {
    if (_isAvailable) {
      _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            onResult(result.recognizedWords);
          }
        },
      );
    }
  }

  void stopListening() {
    _speech.stop();
  }

  bool get isListening => _speech.isListening;

  /// Processes recognized words and returns the corresponding command character/string
  String? parseCommand(String text) {
    String lowerText = text.toLowerCase();

    // Hand Commands (Full Open / Full Close)
    if (lowerText.contains('open hand') ||
        lowerText.contains('open all') ||
        lowerText.contains('full open')) {
      return 'O';
    }
    if (lowerText.contains('close hand') ||
        lowerText.contains('close all') ||
        lowerText.contains('full close')) {
      return 'C';
    }

    // Gesture Commands
    if (lowerText.contains('thumbs up') || lowerText.contains('thumb up')) {
      return 'T';
    }
    if (lowerText.contains('peace')) {
      return 'P';
    }
    if (lowerText.contains('ok') || lowerText.contains('okay')) {
      return 'K';
    }
    if (lowerText.contains('rock')) {
      return 'X';
    }

    // Five Finger Commands
    if (lowerText.contains('thumb')) {
      if (lowerText.contains('open') || lowerText.contains('up')) return '1';
      if (lowerText.contains('close') || lowerText.contains('down')) return 'a';
    }
    if (lowerText.contains('index')) {
      if (lowerText.contains('open') || lowerText.contains('up')) return '2';
      if (lowerText.contains('close') || lowerText.contains('down')) return 'b';
    }
    if (lowerText.contains('middle')) {
      if (lowerText.contains('open') || lowerText.contains('up')) return '3';
      if (lowerText.contains('close') || lowerText.contains('down')) return 'c';
    }
    if (lowerText.contains('ring')) {
      if (lowerText.contains('open') || lowerText.contains('up')) return '4';
      if (lowerText.contains('close') || lowerText.contains('down')) return 'd';
    }
    if (lowerText.contains('pinky') || lowerText.contains('little')) {
      if (lowerText.contains('open') || lowerText.contains('up')) return '5';
      if (lowerText.contains('close') || lowerText.contains('down')) return 'e';
    }

    return null;
  }
}

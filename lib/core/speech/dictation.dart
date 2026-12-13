import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// One dictation into a text box that submits by itself when the user stops
/// speaking (search, chat).
///
/// Android's recognizer doesn't always end cleanly, so the words are kept
/// whatever happens:
/// - [onWords] gets the words as they are recognized, and never an empty
///   string: some devices send an empty final result after the partial ones,
///   which would otherwise wipe the box.
/// - [onFinished] fires exactly once per session with the last words heard:
///   on the final result, on the recognizer's `done`, on an error that comes
///   after speech (`error_no_match` / `error_speech_timeout` after a pause
///   cancel the session without a final result), or [settleTime] after the
///   microphone closed when nothing else arrives.
/// - [onError] fires only when the session failed before any word was heard.
class Dictation {
  Dictation(
    this._speech, {
    required this.onWords,
    required this.onListening,
    required this.onFinished,
    required this.onError,
    this.settleTime = defaultSettleTime,
  });

  final SpeechToText _speech;
  final void Function(String words) onWords;
  final void Function(bool listening) onListening;
  final void Function(String words) onFinished;
  final void Function(SpeechRecognitionError error) onError;

  /// How long to wait for the final words after the microphone closed.
  static const Duration defaultSettleTime = Duration(seconds: 3);

  final Duration settleTime;

  bool _active = false;
  String _heard = '';
  Timer? _settle;

  /// True from [start] until the session finished or was cancelled.
  bool get isActive => _active;

  /// Starts listening. Returns false when speech recognition isn't available
  /// on the device; throws when listening couldn't start.
  Future<bool> start({required Duration listenFor, required Duration pauseFor}) async {
    final speech = _speech
      // The plugin is a singleton that keeps the listeners of its first
      // initialize: point them here for this screen.
      ..statusListener = handleStatus
      ..errorListener = handleError;
    final available = await speech.initialize(onStatus: handleStatus, onError: handleError);
    if (!available) return false;
    _settle?.cancel();
    _heard = '';
    _active = true;
    onListening(true);
    try {
      await speech.listen(
        onResult: _onResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenFor: listenFor,
          pauseFor: pauseFor,
        ),
      );
    } catch (_) {
      _end();
      onListening(false);
      rethrow;
    }
    return true;
  }

  /// Stops listening early; the words heard so far are submitted.
  Future<void> stop() async {
    if (!_active) return;
    await _speech.stop();
    // Without a final result the settle timer submits them.
    _settle ??= Timer(settleTime, _finish);
  }

  /// Stops without submitting anything.
  Future<void> cancel() async {
    final wasActive = _active;
    _end();
    if (wasActive) onListening(false);
    await _speech.cancel();
  }

  /// Call from the screen's `dispose`.
  void dispose() {
    _end();
    if (_speech.isListening) _speech.cancel();
    _speech
      ..statusListener = null
      ..errorListener = null;
  }

  void _onResult(SpeechRecognitionResult result) => handleResult(result.recognizedWords, isFinal: result.finalResult);

  @visibleForTesting
  void handleResult(String words, {required bool isFinal}) {
    if (!_active) return;
    final trimmed = words.trim();
    if (trimmed.isNotEmpty && trimmed != _heard) {
      _heard = trimmed;
      onWords(trimmed);
    }
    if (isFinal) _finish();
  }

  @visibleForTesting
  void handleStatus(String status) {
    if (!_active) return;
    switch (status) {
      case SpeechToText.doneStatus:
        _finish();
      case SpeechToText.notListeningStatus:
        onListening(false);
        _settle ??= Timer(settleTime, _finish);
    }
  }

  @visibleForTesting
  void handleError(SpeechRecognitionError error) {
    if (!_active) return;
    if (_heard.isNotEmpty) {
      // It stopped after the user spoke ("no match" after a pause): keep
      // what was heard and submit it.
      _finish();
      return;
    }
    _end();
    onListening(false);
    onError(error);
  }

  void _finish() {
    if (!_active) return;
    _end();
    onListening(false);
    onFinished(_heard);
  }

  void _end() {
    _active = false;
    _settle?.cancel();
    _settle = null;
  }
}

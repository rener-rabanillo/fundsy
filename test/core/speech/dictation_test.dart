import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/speech/dictation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// A recognizer that never touches the platform; the test plays its events.
class _FakeSpeech extends SpeechToText {
  _FakeSpeech({this.available = true}) : super.withMethodChannel();

  final bool available;
  SpeechResultListener? onResult;
  int stops = 0;
  int cancels = 0;

  @override
  bool get isListening => false;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async => available;

  @override
  Future listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    cancelOnError = false,
    partialResults = true,
    onDevice = false,
    ListenMode listenMode = ListenMode.confirmation,
    sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    this.onResult = onResult;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> cancel() async => cancels++;

  void say(String words, {bool isFinal = false}) => onResult!(
    SpeechRecognitionResult([
      SpeechRecognitionWords(words, null, 0.9),
    ], (isFinal ? ResultType.finalResult : ResultType.partial).value),
  );
}

const _settle = Duration(milliseconds: 20);

void main() {
  late _FakeSpeech speech;
  late Dictation dictation;
  late List<String> shown;
  late List<String> finished;
  late List<SpeechRecognitionError> errors;
  late List<bool> listening;

  Dictation build(_FakeSpeech fake) => Dictation(
    fake,
    onWords: shown.add,
    onListening: listening.add,
    onFinished: finished.add,
    onError: errors.add,
    settleTime: _settle,
  );

  setUp(() {
    shown = [];
    finished = [];
    errors = [];
    listening = [];
    speech = _FakeSpeech();
    dictation = build(speech);
  });

  Future<bool> start() => dictation.start(listenFor: const Duration(seconds: 30), pauseFor: const Duration(seconds: 3));

  test('shows the words as they come and submits the final ones once', () async {
    await start();
    expect(dictation.isActive, isTrue);
    expect(listening, [true]);

    speech.say('coffee');
    speech.say('coffee shop', isFinal: true);
    dictation.handleStatus(SpeechToText.doneStatus);

    expect(shown, ['coffee', 'coffee shop']);
    expect(finished, ['coffee shop']);
    expect(dictation.isActive, isFalse);
    expect(listening.last, isFalse);
  });

  test('an empty final result keeps the words heard before it', () async {
    await start();
    speech.say('groceries');
    speech.say('', isFinal: true);

    expect(shown, ['groceries']);
    expect(finished, ['groceries']);
  });

  test('done without a final result submits what was heard', () async {
    await start();
    speech.say('rent');
    dictation.handleStatus(SpeechToText.doneStatus);

    expect(finished, ['rent']);
  });

  test('an error after speech submits the words instead of reporting it', () async {
    await start();
    speech.say('electric bill');
    dictation.handleError(SpeechRecognitionError('error_no_match', true));

    expect(finished, ['electric bill']);
    expect(errors, isEmpty);
  });

  test('an error before any word is reported and nothing is submitted', () async {
    await start();
    dictation.handleError(SpeechRecognitionError('error_no_match', true));

    expect(errors.single.errorMsg, 'error_no_match');
    expect(finished, isEmpty);
    expect(listening.last, isFalse);
  });

  test('when the microphone closes and nothing else arrives, the words are submitted after a while', () async {
    await start();
    speech.say('salary');
    dictation.handleStatus(SpeechToText.notListeningStatus);
    expect(listening.last, isFalse);
    expect(finished, isEmpty);

    await Future<void>.delayed(_settle * 2);
    expect(finished, ['salary']);
  });

  test('stopping early submits the words heard so far', () async {
    await start();
    speech.say('transport');
    await dictation.stop();
    expect(speech.stops, 1);
    expect(finished, isEmpty);

    await Future<void>.delayed(_settle * 2);
    expect(finished, ['transport']);
  });

  test('a final result after the microphone closed submits once, not again when the wait ends', () async {
    await start();
    speech.say('rent');
    dictation.handleStatus(SpeechToText.notListeningStatus);
    speech.say('rent payment', isFinal: true);
    await Future<void>.delayed(_settle * 2);

    expect(finished, ['rent payment']);
  });

  test('cancelling submits nothing, and later events are ignored', () async {
    await start();
    speech.say('food');
    await dictation.cancel();
    speech.say('food court', isFinal: true);
    dictation.handleStatus(SpeechToText.doneStatus);

    expect(speech.cancels, 1);
    expect(finished, isEmpty);
    expect(shown, ['food']);
  });

  test('unavailable recognition does not start a session', () async {
    final fake = _FakeSpeech(available: false);
    dictation = build(fake);
    expect(await start(), isFalse);
    expect(dictation.isActive, isFalse);
    expect(listening, isEmpty);
  });
}

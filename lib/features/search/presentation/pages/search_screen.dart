import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/search/domain/entities/search_result.dart';
import 'package:fundsy/features/search/domain/services/search_index.dart';
import 'package:fundsy/features/search/presentation/providers/search_providers.dart';
import 'package:fundsy/features/search/presentation/widgets/search_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';

/// `/search`: a search box in the app bar (with dictation) over accounts,
/// categories, goals and transactions. While typing, the body suggests
/// matching names; submitting (the keyboard's search key, a suggestion, or
/// the end of dictation) shows the results, with kind chips when they span
/// more than one kind.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  /// The query results are shown for; null while typing (suggestions).
  String? _submitted;

  /// The selected chip; null is "All".
  SearchKind? _kind;
  bool _listening = false;

  /// Read once here: `ref` can't be used in [dispose].
  late final SpeechToText _speech;

  @override
  void initState() {
    super.initState();
    _speech = ref.read(speechToTextProvider);
  }

  @override
  void dispose() {
    final speech = _speech;
    if (speech.isListening) speech.cancel();
    speech
      ..statusListener = null
      ..errorListener = null;
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String _) => setState(() {
    _submitted = null;
    _kind = null;
  });

  void _submit(String query) {
    if (query.trim().isEmpty) return;
    _setText(query);
    _focus.unfocus();
    setState(() {
      _submitted = query.trim();
      _kind = null;
    });
  }

  void _setText(String text) => _controller.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  Future<void> _toggleDictation() async {
    final speech = _speech;
    if (_listening) {
      // Stopping early still delivers the final words, which submit.
      await speech.stop();
      return;
    }
    speech
      ..statusListener = _onSpeechStatus
      ..errorListener = _onSpeechError;
    final available = await speech.initialize(onStatus: _onSpeechStatus, onError: _onSpeechError);
    if (!mounted) return;
    if (!available) {
      _message(context.l10n.voiceUnavailable);
      return;
    }
    _focus.unfocus();
    setState(() {
      _listening = true;
      _submitted = null;
    });
    try {
      await speech.listen(
        onResult: _onSpeechResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          // Ends after 30 s at most, or after 3 s without speech.
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        ),
      );
    } catch (_) {
      // Never leave the overlay up if listening couldn't start.
      if (!mounted) return;
      setState(() => _listening = false);
      _message(context.l10n.voiceStopped);
    }
  }

  /// Shows the words as they are recognized; submits once the user is done.
  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    _setText(result.recognizedWords);
    if (result.finalResult) {
      setState(() => _listening = false);
      _submit(result.recognizedWords);
    } else {
      setState(() {});
    }
  }

  void _onSpeechStatus(String status) {
    if (!mounted) return;
    if (status == SpeechToText.doneStatus || status == SpeechToText.notListeningStatus) {
      setState(() => _listening = false);
    }
  }

  void _onSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
    setState(() => _listening = false);
    _message(switch (error.errorMsg) {
      'error_no_match' || 'error_speech_timeout' => context.l10n.voiceNoMatch,
      'error_permission' || 'error_insufficient_permissions' => context.l10n.voiceAllowMic,
      'error_network' || 'error_network_timeout' => context.l10n.voiceNeedsConnection,
      _ => context.l10n.voiceStopped,
    });
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(searchIndexProvider);
    final text = _controller.text;

    final screen = Scaffold(
      appBar: AppBar(
        titleSpacing: 0.0,
        title: TextField(
          controller: _controller,
          focusNode: _focus,
          autofocus: true,
          readOnly: _listening,
          onTapOutside: unfocusOnTapOutside,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: _submit,
          style: context.textStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: _listening ? context.l10n.listeningEllipsis : context.l10n.searchFundsy,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: text.isEmpty || _listening
                ? null
                : IconButton(
                    tooltip: context.l10n.commonClear,
                    onPressed: () {
                      _controller.clear();
                      _onChanged('');
                      _focus.requestFocus();
                    },
                    icon: const Icon(Symbols.close_rounded),
                  ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: _listening ? context.l10n.stopListening : context.l10n.searchByVoice,
            onPressed: _toggleDictation,
            isSelected: _listening,
            icon: const Icon(Symbols.mic_rounded),
            selectedIcon: Icon(Symbols.mic_rounded, fill: 1.0, color: context.colors.error),
          ),
        ],
      ),
      body: switch (index) {
        AsyncData(:final value) => _body(value),
        AsyncError() => Padding(
          padding: AppSpacing.pagePadding,
          child: RetryMessage(
            message: context.l10n.searchLoadFailed,
            onRetry: () => ref.invalidate(searchIndexProvider),
          ),
        ),
        _ => Center(child: CircularProgressIndicator(color: context.accent)),
      },
    );

    // While dictating, a blocking overlay covers the screen until the user
    // finishes or the recognizer stops hearing anything. Back cancels it.
    return PopScope(
      canPop: !_listening,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _listening) _cancelDictation();
      },
      child: Stack(
        children: [
          screen,
          if (_listening) const Positioned.fill(child: ListeningOverlay()),
        ],
      ),
    );
  }

  /// Stops listening without submitting.
  Future<void> _cancelDictation() async {
    await _speech.cancel();
    if (mounted) setState(() => _listening = false);
  }

  Widget _body(SearchIndex index) {
    final submitted = _submitted;
    if (submitted != null) {
      return SearchResultsView(
        results: index.search(submitted),
        kind: _kind,
        onKindSelected: (kind) => setState(() => _kind = kind),
      );
    }
    final query = _controller.text;
    if (query.trim().isEmpty) {
      return SearchHint(listening: _listening);
    }
    return SearchSuggestions(query: query.trim(), suggestions: index.suggest(query), onSelected: _submit);
  }
}

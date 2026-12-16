import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:fundsy/core/speech/dictation.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/search/domain/entities/search_result.dart';
import 'package:fundsy/features/search/domain/services/search_index.dart';
import 'package:fundsy/features/search/presentation/providers/search_providers.dart';
import 'package:fundsy/features/search/presentation/widgets/search_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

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

  late final Dictation _dictation;

  @override
  void initState() {
    super.initState();
    _dictation = Dictation(
      ref.read(speechToTextProvider),
      onWords: (words) => setState(() => _setText(words)),
      onListening: (listening) {
        if (mounted && listening != _listening) setState(() => _listening = listening);
      },
      // The user stopped speaking: the words stay in the box and run as the query.
      onFinished: (words) {
        if (!mounted) return;
        if (words.isNotEmpty) _submit(words);
      },
      onError: _onSpeechError,
    );
  }

  @override
  void dispose() {
    _dictation.dispose();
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
    if (_dictation.isActive) {
      // Stopping early still submits the words heard so far.
      await _dictation.stop();
      return;
    }
    _focus.unfocus();
    setState(() => _submitted = null);
    try {
      // Ends after 30 s at most, or after 3 s without speech.
      final available = await _dictation.start(
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      );
      if (!available && mounted) _message(context.l10n.voiceUnavailable);
    } catch (_) {
      if (mounted) _message(context.l10n.voiceStopped);
    }
  }

  void _onSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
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
      body: ResponsiveCenter(
        child: switch (index) {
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
      ),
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
    await _dictation.cancel();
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

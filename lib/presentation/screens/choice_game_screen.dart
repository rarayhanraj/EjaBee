import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../core/utils/stopwatch_tracker.dart';
import '../../data/models/answer_log_model.dart';
import '../../data/models/word_model.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/logic/attempt_lock_state_machine.dart';
import '../../domain/logic/distractor_generator.dart';
import '../../domain/logic/word_selector.dart';
import '../../services/lifecycle_service.dart';
import '../../services/tts_service.dart';
import '../providers/game_providers.dart';
import '../widgets/audio_pulse_button.dart';
import '../widgets/exit_confirmation_dialog.dart';
import 'feedback_screen.dart';

/// Multiple Choice Game Screen conforming to Modern Clean Educational Bento (docs/DESIGN.md & FigCraft).
class ChoiceGameScreen extends ConsumerStatefulWidget {
  const ChoiceGameScreen({super.key});

  @override
  ConsumerState<ChoiceGameScreen> createState() => _ChoiceGameScreenState();
}

class _ChoiceGameScreenState extends ConsumerState<ChoiceGameScreen> {
  final StopwatchTracker _stopwatchTracker = StopwatchTracker();
  final AttemptLockStateMachine _lockStateMachine = AttemptLockStateMachine();
  DistractorGenerator? _distractorGenerator;

  WordSelector? _wordSelector;
  WordModel? _currentWord;
  List<String> _shuffledOptions = [];
  final Set<String> _eliminatedOptions = {};
  bool _hintUsed = false;
  bool _isAudioPlaying = false;

  late final TtsService _ttsService;
  late final LifecycleService _lifecycleService;

  @override
  void initState() {
    super.initState();
    _ttsService = ref.read(ttsServiceProvider);
    _lifecycleService = ref.read(lifecycleServiceProvider);

    _ttsService.addErrorListener(_handleAudioError);
    _lifecycleService.registerGameSession(
      onPause: () => _stopwatchTracker.pause(),
      onResume: () => _stopwatchTracker.resume(),
      isWaitingForAnswer: () =>
          !_lockStateMachine.isLocked && _currentWord != null,
    );
    _initGameSession();
  }

  void _handleAudioError(String msg) {
    if (!mounted) return;
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: colorScheme.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _initGameSession() async {
    final level = ref.read(selectedLevelProvider);
    final wordRepo = ref.read(wordRepositoryProvider);
    final logRepo = ref.read(answerLogRepositoryProvider);
    final words = await wordRepo.getActiveWordsByLevel(level.id);
    final mistakes = await logRepo.getMistakeCountsByWord();

    // Load SCOWL dictionary and learning dataset for runtime distractor validation per PRD §6.3
    final scowlSet = await ref.read(scowlDictionaryProvider.future);
    final datasetSet = await ref.read(learningDatasetProvider.future);

    if (words.isNotEmpty && mounted) {
      setState(() {
        _wordSelector = WordSelector(wordsPool: words, mistakeCounts: mistakes);
        _distractorGenerator = DistractorGenerator(
          scowlDictionary: scowlSet,
          learningDataset: datasetSet,
        );
      });
      _nextWordRound();
    }
  }

  void _nextWordRound() {
    if (_wordSelector == null || _distractorGenerator == null) return;
    final next = _wordSelector!.nextWord();
    if (next == null) return;

    final options = _distractorGenerator!.createShuffledOptions(next);
    ref.read(ttsServiceProvider).resetRoundStatus();
    _lockStateMachine.startNewRound();

    setState(() {
      _currentWord = next;
      _shuffledOptions = options;
      _eliminatedOptions.clear();
      _hintUsed = false;
    });

    _playWordAudio();

    // Start stopwatch after screen transition and frame rendering
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _stopwatchTracker.start();
      }
    });
  }

  Future<void> _playWordAudio() async {
    if (_currentWord == null) return;
    setState(() => _isAudioPlaying = true);
    final tts = ref.read(ttsServiceProvider);
    final rate = ref.read(speechRateSettingProvider);
    await tts.setSpeechRate(rate);
    await tts.speak(_currentWord!.word);
    if (mounted) {
      setState(() => _isAudioPlaying = false);
    }
  }

  void _triggerHint() {
    if (_hintUsed || _currentWord == null) return;
    // Eliminate 1 wrong distractor from view
    final wrongOptions = _shuffledOptions
        .where((opt) => opt != _currentWord!.word.toLowerCase().trim())
        .toList();

    if (wrongOptions.isNotEmpty) {
      wrongOptions.shuffle();
      setState(() {
        _hintUsed = true;
        _eliminatedOptions.add(wrongOptions.first);
      });
    }
  }

  Future<void> _triggerSkip() async {
    if (_currentWord == null) return;
    if (!_lockStateMachine.lockRound()) return;
    final durationMs = _stopwatchTracker.stop();

    final log = AnswerLogModel(
      attemptId: _lockStateMachine.currentAttemptId,
      wordId: _currentWord!.word,
      mode: GameMode.choice.id,
      level: ref.read(selectedLevelProvider).id,
      result: AttemptResult.skipped.id,
      hintUsed: _hintUsed,
      durationMs: durationMs,
      answeredAt: DateTime.now().millisecondsSinceEpoch,
    );

    final logRepo = ref.read(answerLogRepositoryProvider);
    await logRepo.logAnswer(log);

    if (mounted && _lockStateMachine.tryTransitionToNext()) {
      _nextWordRound();
    }
  }

  Future<void> _onOptionSelected(String chosenOption) async {
    if (_currentWord == null) return;
    if (_eliminatedOptions.contains(chosenOption)) return;

    // Attempt Lock State Machine: Synchronously lock round before any async work
    if (!_lockStateMachine.lockRound()) return;
    setState(() {});
    final durationMs = _stopwatchTracker.stop();
    final isCorrect = chosenOption == _currentWord!.word.toLowerCase().trim();

    // Sound effect & haptic feedback
    if (isCorrect) {
      ref.read(soundEffectsServiceProvider).playCorrect();
    } else {
      ref.read(soundEffectsServiceProvider).playWrong();
    }

    final log = AnswerLogModel(
      attemptId: _lockStateMachine.currentAttemptId,
      wordId: _currentWord!.word,
      mode: GameMode.choice.id,
      level: ref.read(selectedLevelProvider).id,
      result: isCorrect ? AttemptResult.correct.id : AttemptResult.wrong.id,
      hintUsed: _hintUsed,
      durationMs: durationMs,
      answeredAt: DateTime.now().millisecondsSinceEpoch,
    );

    final logRepo = ref.read(answerLogRepositoryProvider);
    await logRepo.logAnswer(
      log,
      onDatabaseError: (msg) {
        if (mounted) {
          final colorScheme = Theme.of(context).colorScheme;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: colorScheme.error),
          );
          // Unlock round on non-duplicate error
          _lockStateMachine.unlockRound();
          setState(() {});
        }
      },
    );

    if (!mounted) return;

    final autoAdvanceSeconds = ref.read(autoAdvanceDelaySettingProvider);

    // Navigate to feedback overlay with 200ms slide/fade transition
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(
          milliseconds: AppConstants.screenTransitionDurationMs,
        ),
        pageBuilder: (context, anim, _) => FadeTransition(
          opacity: anim,
          child: FeedbackScreen(
            isCorrect: isCorrect,
            word: _currentWord!,
            userInput: chosenOption,
            mode: GameMode.choice,
            options: _shuffledOptions,
            autoAdvanceSeconds: autoAdvanceSeconds,
            onNextWord: () {
              if (!_lockStateMachine.tryTransitionToNext()) return;
              Navigator.of(context).pop();
              _nextWordRound();
            },
            onReplayAudio: _playWordAudio,
          ),
        ),
      ),
    );
  }

  Future<bool> _handleBackPress() async {
    _stopwatchTracker.pause();
    final shouldExit = await ExitConfirmationDialog.show(context);
    if (!shouldExit) {
      _stopwatchTracker.resume();
    }
    return shouldExit;
  }

  @override
  void dispose() {
    _ttsService.removeErrorListener(_handleAudioError);
    _lifecycleService.unregisterGameSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme =
        theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    if (_currentWord == null || _distractorGenerator == null) {
      return Scaffold(
        backgroundColor: colorScheme.surface,
        body: Center(
          child: CircularProgressIndicator(color: colorScheme.primary),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldExit = await _handleBackPress();
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context, colorScheme, textTheme, appTheme),
              const SizedBox(height: 8),
              _buildActionPills(colorScheme, textTheme, appTheme),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      // Audio Core Orb
                      AudioPulseButton(
                        onPressed: _playWordAudio,
                        isPlaying: _isAudioPlaying,
                      ),
                      const SizedBox(height: 12),
                      // Pill Capsule "Dengarkan Kata"
                      _buildAudioCapsulePill(colorScheme, textTheme, appTheme),
                      const SizedBox(height: 20),
                      // Prompt Label
                      Text(
                        'Pilih ejaan yang tepat',
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // 4 Option Cards
                      ...List.generate(_shuffledOptions.length, (index) {
                        final option = _shuffledOptions[index];
                        final isEliminated = _eliminatedOptions.contains(option);
                        final optionLetter = String.fromCharCode(65 + index);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildOptionCard(
                            index: index,
                            letter: optionLetter,
                            optionText: option,
                            isEliminated: isEliminated,
                            colorScheme: colorScheme,
                            textTheme: textTheme,
                            appTheme: appTheme,
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: appTheme.surfaceElevated,
              shape: const CircleBorder(),
              elevation: 0,
              child: InkWell(
                onTap: () async {
                  final shouldExit = await _handleBackPress();
                  if (shouldExit && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: appTheme.borderHairline.withValues(alpha: 0.5),
                      width: 1.0,
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: colorScheme.onSurface,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              'Sesi Bermain',
              style: textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          const Align(
            alignment: Alignment.centerRight,
            child: SizedBox(width: 44, height: 44),
          ),
        ],
      ),
    );
  }

  Widget _buildActionPills(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hint Button
          Semantics(
            button: true,
            label: 'Petunjuk',
            child: Material(
              color: _hintUsed
                  ? appTheme.surfaceElevated.withValues(alpha: 0.5)
                  : appTheme.surfaceCard,
              borderRadius: BorderRadius.circular(24),
              elevation: 0,
              child: InkWell(
                onTap: _hintUsed ? null : _triggerHint,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _hintUsed
                          ? Colors.transparent
                          : appTheme.borderHairline.withValues(alpha: 0.6),
                      width: 1.0,
                    ),
                    boxShadow: _hintUsed ? [] : appTheme.cardAmbientShadow,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: _hintUsed
                            ? colorScheme.outline
                            : colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Petunjuk',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: _hintUsed
                              ? colorScheme.outline
                              : colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Skip Button
          Semantics(
            button: true,
            label: 'Lewati',
            child: Material(
              color: appTheme.surfaceCard,
              borderRadius: BorderRadius.circular(24),
              elevation: 0,
              child: InkWell(
                onTap: _triggerSkip,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: appTheme.borderHairline.withValues(alpha: 0.6),
                      width: 1.0,
                    ),
                    boxShadow: appTheme.cardAmbientShadow,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lewati',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.fast_forward_rounded,
                        size: 16,
                        color: colorScheme.onSurface,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioCapsulePill(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: appTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: appTheme.borderHairline.withValues(alpha: 0.5),
          width: 1.0,
        ),
        boxShadow: appTheme.cardAmbientShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.graphic_eq_rounded,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Text(
            'Dengarkan Kata',
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required int index,
    required String letter,
    required String optionText,
    required bool isEliminated,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppThemeExtension appTheme,
  }) {
    final isLocked = _lockStateMachine.isLocked;

    return Semantics(
      button: true,
      label: 'Opsi $letter: $optionText',
      child: Material(
        color: isEliminated
            ? appTheme.surfaceElevated.withValues(alpha: 0.5)
            : appTheme.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        elevation: 0,
        child: InkWell(
          onTap: isEliminated || isLocked
              ? null
              : () => _onOptionSelected(optionText),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints: const BoxConstraints(minHeight: 60.0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isEliminated
                    ? Colors.transparent
                    : appTheme.borderHairline.withValues(alpha: 0.6),
                width: 1.0,
              ),
              boxShadow: isEliminated ? [] : appTheme.cardAmbientShadow,
            ),
            child: Row(
              children: [
                // Option Letter Circle
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isEliminated
                        ? appTheme.surfaceHighest
                        : appTheme.selectedCardBg,
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isEliminated
                            ? colorScheme.outline
                            : colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Option Word Text
                Expanded(
                  child: Text(
                    optionText,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isEliminated
                          ? colorScheme.outline
                          : colorScheme.onSurface,
                      decoration: isEliminated
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/stopwatch_tracker.dart';
import '../../data/models/answer_log_model.dart';
import '../../data/models/word_model.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/logic/attempt_lock_state_machine.dart';
import '../../domain/logic/distractor_generator.dart';
import '../../domain/logic/word_selector.dart';
import '../providers/game_providers.dart';
import '../widgets/audio_pulse_button.dart';
import '../widgets/exit_confirmation_dialog.dart';
import 'feedback_screen.dart';

/// Multiple Choice Game Screen matching stitch_prd_app_design/game_pilihan_ganda_sedang_bermain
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
  Set<String> _eliminatedOptions = {};
  bool _hintUsed = false;
  bool _isAudioPlaying = false;

  @override
  void initState() {
    super.initState();
    ref.read(ttsServiceProvider).addErrorListener(_handleAudioError);
    ref.read(lifecycleServiceProvider).registerGameSession(
      onPause: () => _stopwatchTracker.pause(),
      onResume: () => _stopwatchTracker.resume(),
      isWaitingForAnswer: () => !_lockStateMachine.isLocked && _currentWord != null,
    );
    _initGameSession();
  }

  void _handleAudioError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.error),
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
        transitionDuration: const Duration(milliseconds: AppConstants.screenTransitionDurationMs),
        pageBuilder: (context, anim, _) => FadeTransition(
          opacity: anim,
          child: FeedbackScreen(
            isCorrect: isCorrect,
            word: _currentWord!,
            userInput: chosenOption,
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
    ref.read(ttsServiceProvider).removeErrorListener(_handleAudioError);
    ref.read(lifecycleServiceProvider).unregisterGameSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWord == null || _distractorGenerator == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await _handleBackPress();
        if (shouldExit && mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          title: Text(
            'Pilihan Ganda · ${ref.watch(selectedLevelProvider).displayName}',
            style: AppTypography.titleMd,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () async {
              final shouldExit = await _handleBackPress();
              if (shouldExit && mounted) Navigator.of(context).pop();
            },
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // Hint (kiri atas) and Lewati (kanan atas) buttons bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: _hintUsed ? null : _triggerHint,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: _hintUsed
                                    ? AppColors.surfaceContainerHighest.withOpacity(0.5)
                                    : AppColors.primaryFixed,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.lightbulb_rounded,
                                    size: 16,
                                    color: _hintUsed ? AppColors.outline : AppColors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Hint',
                                    style: AppTypography.labelMd.copyWith(
                                      color: _hintUsed ? AppColors.outline : AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: _triggerSkip,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Lewati',
                                    style: AppTypography.labelMd.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Speaker Orb with concentric pulse animation
                      AudioPulseButton(
                        onPressed: _playWordAudio,
                        isPlaying: _isAudioPlaying,
                      ),
                      const SizedBox(height: 12),

                      Text(
                        'Pilih Ejaan yang Benar',
                        style: AppTypography.headlineSm.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap speaker untuk mendengar ulang kata',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.outline,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // 4 Multiple Choice Option Cards
                      ...List.generate(_shuffledOptions.length, (index) {
                        final option = _shuffledOptions[index];
                        final isEliminated = _eliminatedOptions.contains(option);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: isEliminated || _lockStateMachine.isLocked
                                ? null
                                : () => _onOptionSelected(option),
                            borderRadius: BorderRadius.circular(18),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              decoration: BoxDecoration(
                                color: isEliminated
                                    ? AppColors.surfaceContainerHigh.withOpacity(0.4)
                                    : AppColors.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isEliminated
                                      ? Colors.transparent
                                      : AppColors.outlineVariant.withOpacity(0.5),
                                ),
                                boxShadow: [
                                  if (!isEliminated)
                                    BoxShadow(
                                      color: AppColors.onSurface.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isEliminated
                                          ? AppColors.surfaceContainerHighest
                                          : AppColors.primaryFixed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(65 + index), // A, B, C, D
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isEliminated
                                              ? AppColors.outline
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      option,
                                      style: AppTypography.titleMd.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: isEliminated
                                            ? AppColors.outline
                                            : AppColors.onSurface,
                                        decoration: isEliminated
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                  if (!isEliminated)
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.outline,
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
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
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/stopwatch_tracker.dart';
import '../../data/models/answer_log_model.dart';
import '../../data/models/word_model.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/logic/attempt_lock_state_machine.dart';
import '../../domain/logic/word_selector.dart';
import '../providers/game_providers.dart';
import '../widgets/audio_pulse_button.dart';
import '../widgets/exit_confirmation_dialog.dart';
import '../widgets/tactile_button.dart';
import 'feedback_screen.dart';

/// Typing Game Screen matching stitch_prd_app_design/game_mode_ketik_sedang_bermain
class TypeGameScreen extends ConsumerStatefulWidget {
  const TypeGameScreen({super.key});

  @override
  ConsumerState<TypeGameScreen> createState() => _TypeGameScreenState();
}

class _TypeGameScreenState extends ConsumerState<TypeGameScreen> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final StopwatchTracker _stopwatchTracker = StopwatchTracker();
  final AttemptLockStateMachine _lockStateMachine = AttemptLockStateMachine();

  WordSelector? _wordSelector;
  WordModel? _currentWord;
  bool _hintUsed = false;
  bool _isAudioPlaying = false;
  String? _revealedHint;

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

    if (words.isNotEmpty && mounted) {
      setState(() {
        _wordSelector = WordSelector(wordsPool: words, mistakeCounts: mistakes);
      });
      _nextWordRound();
    }
  }

  void _nextWordRound() {
    if (_wordSelector == null) return;
    final next = _wordSelector!.nextWord();
    if (next == null) return;

    ref.read(ttsServiceProvider).resetRoundStatus();
    _lockStateMachine.startNewRound();

    setState(() {
      _currentWord = next;
      _textController.clear();
      _hintUsed = false;
      _revealedHint = null;
    });

    _playWordAudio();

    // Start stopwatch after screen transition and post frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _stopwatchTracker.start();
        _focusNode.requestFocus();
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
    setState(() {
      _hintUsed = true;
      _revealedHint = 'Petunjuk: Huruf pertama "${_currentWord!.word[0].toUpperCase()}"';
    });
  }

  Future<void> _triggerSkip() async {
    if (_currentWord == null) return;
    if (!_lockStateMachine.lockRound()) return;
    final durationMs = _stopwatchTracker.stop();

    final log = AnswerLogModel(
      attemptId: _lockStateMachine.currentAttemptId,
      wordId: _currentWord!.word,
      mode: GameMode.type.id,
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

  Future<void> _submitAnswer() async {
    if (_currentWord == null) return;
    final answer = _textController.text.trim().toLowerCase();
    if (answer.isEmpty) return;

    // Attempt Lock State Machine: Synchronously lock round before any async work
    if (!_lockStateMachine.lockRound()) return;
    setState(() {});
    final durationMs = _stopwatchTracker.stop();
    final isCorrect = answer == _currentWord!.word.toLowerCase().trim();

    // Sound effect & haptic feedback
    if (isCorrect) {
      ref.read(soundEffectsServiceProvider).playCorrect();
    } else {
      ref.read(soundEffectsServiceProvider).playWrong();
    }

    final log = AnswerLogModel(
      attemptId: _lockStateMachine.currentAttemptId,
      wordId: _currentWord!.word,
      mode: GameMode.type.id,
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
            userInput: answer,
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
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentWord == null) {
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
            'Mode Ketik · ${ref.watch(selectedLevelProvider).displayName}',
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

                      // Big Tactile Audio Speaker Orb with concentric soundwave pulse rings
                      AudioPulseButton(
                        onPressed: _playWordAudio,
                        isPlaying: _isAudioPlaying,
                      ),
                      const SizedBox(height: 12),

                      Text(
                        'Dengarkan Kata',
                        style: AppTypography.headlineSm.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Hint Banner
                      if (_revealedHint != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _revealedHint!,
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.onPrimaryFixedVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        Text(
                          'Aksen Standar US (en-US)',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.outline,
                          ),
                        ),
                      const SizedBox(height: 32),

                      // Active Word Typing Slot Box
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.outlineVariant.withOpacity(0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.onSurface.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _textController,
                          focusNode: _focusNode,
                          autocorrect: false,
                          enableSuggestions: false,
                          textCapitalization: TextCapitalization.none,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submitAnswer(),
                          onChanged: (text) {
                            // Automatic lowercase conversion and filter letters
                            final clean = text.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
                            if (clean != text) {
                              _textController.value = TextEditingValue(
                                text: clean,
                                selection: TextSelection.collapsed(offset: clean.length),
                              );
                            }
                            setState(() {});
                          },
                          textAlign: TextAlign.center,
                          style: AppTypography.displayLgMobile.copyWith(
                            letterSpacing: 4.0,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: 'ketik di sini...',
                            hintStyle: AppTypography.titleMd.copyWith(
                              color: AppColors.outlineVariant,
                              letterSpacing: 0,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            suffixIcon: _textController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _textController.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom Check Answer Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: TactileButton(
                  onPressed: _textController.text.isNotEmpty && !_lockStateMachine.isLocked
                      ? _submitAnswer
                      : null,
                  height: 56,
                  gradient: _textController.text.isNotEmpty
                      ? const LinearGradient(
                          colors: [
                            AppColors.secondaryContainer,
                            AppColors.primary,
                          ],
                        )
                      : null,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  foregroundColor: _textController.text.isNotEmpty
                      ? Colors.white
                      : AppColors.outline,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Cek',
                        style: AppTypography.labelLg.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _textController.text.isNotEmpty
                              ? Colors.white
                              : AppColors.outline,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: _textController.text.isNotEmpty
                            ? Colors.white
                            : AppColors.outline,
                      ),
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

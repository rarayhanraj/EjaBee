import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../core/utils/stopwatch_tracker.dart';
import '../../data/models/answer_log_model.dart';
import '../../data/models/word_model.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/logic/attempt_lock_state_machine.dart';
import '../../domain/logic/word_selector.dart';
import '../../services/lifecycle_service.dart';
import '../../services/tts_service.dart';
import '../providers/game_providers.dart';
import '../widgets/audio_pulse_button.dart';
import '../widgets/exit_confirmation_dialog.dart';
import '../widgets/virtual_keyboard.dart';
import 'feedback_screen.dart';

/// Typing Game Screen matching FigCraft & docs/DESIGN.md §9.4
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
      isWaitingForAnswer: () => !_lockStateMachine.isLocked && _currentWord != null,
    );
    _initGameSession();
  }

  void _handleAudioError(String msg) {
    if (!mounted) return;
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: theme.colorScheme.error,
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

  void _onVirtualKeyTap(String key) {
    if (_lockStateMachine.isLocked) return;
    final clean = key.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (clean.isEmpty) return;
    setState(() {
      _textController.text = '${_textController.text}$clean';
    });
  }

  void _onVirtualBackspace() {
    if (_lockStateMachine.isLocked) return;
    if (_textController.text.isNotEmpty) {
      setState(() {
        _textController.text = _textController.text.substring(
          0,
          _textController.text.length - 1,
        );
      });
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
          final theme = Theme.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: theme.colorScheme.error),
          );
          // Unlock round on non-duplicate error
          _lockStateMachine.unlockRound();
          setState(() {});
        }
      },
    );

    if (!mounted) return;

    final autoAdvanceSeconds = ref.read(autoAdvanceDelaySettingProvider);

    // Navigate to feedback overlay with screen transition
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: AppConstants.screenTransitionDurationMs),
        pageBuilder: (context, anim, _) => FadeTransition(
          opacity: anim,
          child: FeedbackScreen(
            isCorrect: isCorrect,
            word: _currentWord!,
            userInput: answer,
            mode: GameMode.type,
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
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme =
        theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    if (_currentWord == null) {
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
                      // Concentric Soundwave Audio Core Orb
                      AudioPulseButton(
                        onPressed: _playWordAudio,
                        isPlaying: _isAudioPlaying,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Dengarkan Kata',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Helper Chip / Hint Banner
                      _buildHelperChip(colorScheme, textTheme, appTheme),
                      const SizedBox(height: 20),
                      // Input Field Slot Box
                      _buildInputSlot(colorScheme, textTheme, appTheme),
                      const SizedBox(height: 14),
                      // Action CTA Pill: "Cek Jawaban ->"
                      _buildCtaButton(colorScheme, textTheme, appTheme),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              // Virtual Keyboard
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: VirtualKeyboard(
                  isEnabled: !_lockStateMachine.isLocked,
                  uppercase: false,
                  onKeyTap: _onVirtualKeyTap,
                  onBackspace: _onVirtualBackspace,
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
                  if (shouldExit && context.mounted) Navigator.of(context).pop();
                },
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: appTheme.borderHairline.withValues(alpha: 0.08),
                    ),
                    boxShadow: appTheme.cardAmbientShadow,
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: colorScheme.onSurface,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              'Sesi Bermain',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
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
          // Petunjuk Pill
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _hintUsed ? null : _triggerHint,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: appTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: appTheme.borderHairline.withValues(alpha: 0.08),
                  ),
                  boxShadow: appTheme.cardAmbientShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lightbulb_rounded,
                      size: 16,
                      color: _hintUsed
                          ? colorScheme.onSurfaceVariant.withValues(alpha: 0.4)
                          : colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Petunjuk',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _hintUsed
                            ? colorScheme.onSurfaceVariant.withValues(alpha: 0.4)
                            : colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Lewati Pill
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _triggerSkip,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: appTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: appTheme.borderHairline.withValues(alpha: 0.08),
                  ),
                  boxShadow: appTheme.cardAmbientShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lewati',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_double_arrow_right_rounded,
                      size: 18,
                      color: colorScheme.onSurface,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelperChip(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    if (_revealedHint != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lightbulb_rounded,
              size: 16,
              color: colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 6),
            Text(
              _revealedHint!,
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: appTheme.stepperPillBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.hearing_rounded,
            size: 16,
            color: appTheme.stepperPillFg,
          ),
          const SizedBox(width: 6),
          Text(
            'Kata diganti! Dengarkan kembali...',
            style: textTheme.labelMedium?.copyWith(
              color: appTheme.stepperPillFg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSlot(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Container(
      width: double.infinity,
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: appTheme.surfaceCard,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: appTheme.borderHairline.withValues(alpha: 0.12),
          width: 1.5,
        ),
        boxShadow: appTheme.cardAmbientShadow,
      ),
      child: Center(
        child: TextField(
          controller: _textController,
          focusNode: _focusNode,
          readOnly: true,
          showCursor: true,
          cursorColor: colorScheme.primary,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
            letterSpacing: 4.0,
          ),
          decoration: InputDecoration(
            hintText: 'ketik di sini...',
            hintStyle: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            suffixIcon: _textController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(
                      Icons.clear_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () {
                      _textController.clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildCtaButton(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    final hasInput = _textController.text.isNotEmpty;
    final isEnabled = hasInput && !_lockStateMachine.isLocked;

    final bgColor = hasInput ? colorScheme.primary : appTheme.selectedCardBg;
    final fgColor = hasInput
        ? appTheme.heroCtaFg
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.6);

    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: hasInput ? appTheme.primaryCtaShadow : const [],
      ),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: isEnabled ? _submitAnswer : null,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Cek Jawaban',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: fgColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

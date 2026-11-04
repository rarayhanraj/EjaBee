import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/word_model.dart';
import '../../domain/logic/letter_diff_aligner.dart';
import '../widgets/bento_card.dart';
import '../widgets/exit_confirmation_dialog.dart';
import '../widgets/letter_tile.dart';
import '../widgets/tactile_button.dart';

/// Feedback Screen handling both Correct (fluid bar timer) and Wrong (visual letter diff)
class FeedbackScreen extends StatefulWidget {
  final bool isCorrect;
  final WordModel word;
  final String? userInput;
  final VoidCallback onNextWord;
  final VoidCallback onReplayAudio;
  final int autoAdvanceSeconds;

  const FeedbackScreen({
    super.key,
    required this.isCorrect,
    required this.word,
    this.userInput,
    required this.onNextWord,
    required this.onReplayAudio,
    this.autoAdvanceSeconds = AppConstants.defaultFeedbackTimerSeconds,
  });

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _timerController;
  late AnimationController _entranceController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  Timer? _holdFreezeTimer;
  bool _isFreezing = false;
  bool _hasTriggeredNext = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timerController = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.autoAdvanceSeconds),
    );

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = CurvedAnimation(parent: _entranceController, curve: Curves.easeIn);
    _entranceController.forward();

    if (widget.isCorrect) {
      _timerController.addStatusListener((status) {
        if (status == AnimationStatus.completed && !_hasTriggeredNext) {
          _triggerNext();
        }
      });
      _timerController.forward();
    }
  }

  void _triggerNext() {
    if (_hasTriggeredNext) return;
    _hasTriggeredNext = true;
    _timerController.stop();
    widget.onNextWord();
  }

  void _handleTapDown(TapDownDetails _) {
    if (!widget.isCorrect) return;
    _holdFreezeTimer?.cancel();
    _holdFreezeTimer = Timer(
      const Duration(milliseconds: AppConstants.feedbackTimerHoldThresholdMs),
      () {
        if (mounted) {
          setState(() {
            _isFreezing = true;
            _timerController.stop();
          });
        }
      },
    );
  }

  void _handleTapUp(TapUpDetails _) {
    if (!widget.isCorrect) return;
    _holdFreezeTimer?.cancel();
    if (_isFreezing) {
      // Resume timer on release
      setState(() {
        _isFreezing = false;
        _timerController.forward();
      });
    } else {
      // Fast tap triggers immediate next
      _triggerNext();
    }
  }

  void _handleTapCancel() {
    _holdFreezeTimer?.cancel();
    if (_isFreezing && mounted) {
      setState(() {
        _isFreezing = false;
        _timerController.forward();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isCorrect) return;
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _timerController.stop();
        break;
      case AppLifecycleState.resumed:
        if (!_isFreezing && !_hasTriggeredNext) {
          _timerController.forward();
        }
        break;
      default:
        break;
    }
  }

  Future<void> _handleBackPress() async {
    if (widget.isCorrect) {
      _timerController.stop();
    }
    final shouldExit = await ExitConfirmationDialog.show(context);
    if (shouldExit && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (!shouldExit && mounted && widget.isCorrect && !_isFreezing && !_hasTriggeredNext) {
      _timerController.forward();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timerController.dispose();
    _entranceController.dispose();
    _holdFreezeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _handleBackPress();
      },
      child: widget.isCorrect ? _buildCorrectFeedback() : _buildWrongFeedback(),
    );
  }

  Widget _buildCorrectFeedback() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Instagram Story Bar Timer
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: AnimatedBuilder(
                  animation: _timerController,
                  builder: (context, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _timerController.value,
                        backgroundColor: AppColors.surfaceContainerHigh,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.tertiary),
                        minHeight: 5,
                      ),
                    );
                  },
                ),
              ),

              // Tap hint note
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isFreezing ? 'Tahan aktif (dijeda)' : 'Tap untuk lanjut · Tahan untuk jeda',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.outline,
                        fontSize: 11,
                      ),
                    ),
                    const Icon(Icons.touch_app_rounded, size: 14, color: AppColors.outline),
                  ],
                ),
              ),
              const Spacer(),

              // Success Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.tertiary.withOpacity(0.12),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Joyful Check Icon Badge
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: AppColors.tertiaryFixed,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.tertiary,
                              size: 44,
                            ),
                          ),
                          const SizedBox(height: 18),

                          Text(
                            'EJAAN BENAR!',
                            style: AppTypography.labelLg.copyWith(
                              color: AppColors.tertiary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Correct Word
                          Text(
                            widget.word.word.toLowerCase(),
                            style: AppTypography.displayLgMobile.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Part of speech
                          if (widget.word.pos.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 4, bottom: 12),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                widget.word.pos,
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),

                          const Divider(height: 24),

                          // Indonesian Meaning
                          Text(
                            widget.word.meaningId,
                            style: AppTypography.titleMd.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),

                          // Indonesian Definition
                          Text(
                            widget.word.definitionId,
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          // Example sentence subtle container
                          if (widget.word.exampleEn.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.outlineVariant.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '"${widget.word.exampleEn}"',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.onSurface,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (widget.word.exampleId.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.word.exampleId,
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onSurfaceVariant.withOpacity(0.85),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const Spacer(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWrongFeedback() {
    final alignment = LetterDiffAligner.align(
      userInput: widget.userInput ?? '',
      targetWord: widget.word.word,
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Audio Replay Pill Button at Top (Matching stitch_prd_app_design)
              Center(
                child: InkWell(
                  onTap: widget.onReplayAudio,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryFixed,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.onSurface.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.tertiary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.volume_up_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dengar Ulang',
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.onTertiaryFixed,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              widget.word.word.toLowerCase(),
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.onTertiaryFixedVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Visual Spell Comparison Section (PRD 6.5 Dual-Row Alignment Diff)
              BentoCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Row 1: Ketikan Kamu
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.close_rounded, size: 16, color: AppColors.error),
                            const SizedBox(width: 4),
                            Text(
                              'KETIKAN KAMU',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            alignment.feedbackTag,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onErrorContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Stream of LetterTiles for User Row
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 4,
                        runSpacing: 4,
                        children: alignment.userInputSegments
                            .map((seg) => LetterTile.fromDiffSegment(
                                  seg,
                                  isTargetRow: false,
                                  totalLetters: alignment.userInputSegments.length,
                                ))
                            .toList(),
                      ),
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1, color: AppColors.surfaceContainerHigh),
                    ),

                    // Row 2: Ejaan Benar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.secondary),
                            const SizedBox(width: 4),
                            Text(
                              'EJAAN BENAR',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'KUNCI JAWABAN',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onSecondaryFixed,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Stream of LetterTiles for Target Row (highlighted)
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 4,
                        runSpacing: 4,
                        children: alignment.targetWordSegments
                            .map((seg) => LetterTile.fromDiffSegment(
                                  seg,
                                  isTargetRow: true,
                                  totalLetters: alignment.targetWordSegments.length,
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Word Details BentoCard
              BentoCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.word.word.toLowerCase(),
                          style: AppTypography.displayLgMobile.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        if (widget.word.pos.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryFixed,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              widget.word.pos.toUpperCase(),
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSecondaryFixed,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Arti: ${widget.word.meaningId}',
                      style: AppTypography.bodyLg.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.word.definitionId,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    if (widget.word.exampleEn.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1),
                      ),
                      Text(
                        'Contoh Kalimat:',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.outline,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '"${widget.word.exampleEn}"',
                        style: AppTypography.bodyMd.copyWith(
                          fontStyle: FontStyle.italic,
                          color: AppColors.onSurface,
                        ),
                      ),
                      if (widget.word.exampleId.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.word.exampleId,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Button: Lanjut Kata Berikutnya
              TactileButton(
                onPressed: _triggerNext,
                height: 56,
                gradient: const LinearGradient(
                  colors: [
                    AppColors.secondaryContainer,
                    AppColors.primary,
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lanjut',
                      style: AppTypography.labelLg.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

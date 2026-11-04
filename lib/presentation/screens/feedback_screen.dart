import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../data/models/word_model.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/logic/letter_diff_aligner.dart';
import '../providers/game_providers.dart';
import '../widgets/exit_confirmation_dialog.dart';
import '../widgets/letter_tile.dart';

/// Feedback Screen conforming to Modern Clean Educational Bento (docs/DESIGN.md §10 & FigCraft).
/// Handles 3 distinct visual states:
/// 1. State A: Jawaban Benar (Auto-advance progress bar, 32dp Bento Card)
/// 2. State B: Mode Ketik Salah (Audio Replay Pill, Dual-Row Diff, Meaning & Example)
/// 3. State C: Mode Pilihan Ganda Salah (Purple Audio Core, 4 Option Outcome Cards, Trap Breakdown)
class FeedbackScreen extends ConsumerStatefulWidget {
  final bool isCorrect;
  final WordModel word;
  final String? userInput;
  final GameMode? mode;
  final List<String>? options;
  final VoidCallback onNextWord;
  final VoidCallback onReplayAudio;
  final int autoAdvanceSeconds;

  const FeedbackScreen({
    super.key,
    required this.isCorrect,
    required this.word,
    this.userInput,
    this.mode,
    this.options,
    required this.onNextWord,
    required this.onReplayAudio,
    this.autoAdvanceSeconds = AppConstants.defaultFeedbackTimerSeconds,
  });

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen>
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
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeIn,
    );
    _entranceController.forward();

    // Auto-advance timer only on correct answers per DESIGN.md §10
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
      setState(() {
        _isFreezing = false;
        _timerController.forward();
      });
    } else {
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
    } else if (!shouldExit &&
        mounted &&
        widget.isCorrect &&
        !_isFreezing &&
        !_hasTriggeredNext) {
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

  GameMode _resolveEffectiveMode() {
    if (widget.mode != null) return widget.mode!;
    return ref.watch(selectedModeProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme =
        theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final effectiveMode = _resolveEffectiveMode();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleBackPress();
      },
      child: widget.isCorrect
          ? _buildCorrectFeedback(colorScheme, textTheme, appTheme)
          : (effectiveMode == GameMode.choice
                ? _buildChoiceWrongFeedback(colorScheme, textTheme, appTheme)
                : _buildTypeWrongFeedback(colorScheme, textTheme, appTheme)),
    );
  }

  // ---------------------------------------------------------------------------
  // Top App Bar
  // ---------------------------------------------------------------------------
  Widget _buildTopBar(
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
                onTap: _handleBackPress,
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

  // ---------------------------------------------------------------------------
  // STATE A: Jawaban Benar (FigCraft: feedback_benar.png)
  // ---------------------------------------------------------------------------
  Widget _buildCorrectFeedback(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBar(colorScheme, textTheme, appTheme),
              const SizedBox(height: 4),

              // Animated Countdown Progress Bar (Fluid Orange Line per DESIGN.md §10)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedBuilder(
                  animation: _timerController,
                  builder: (context, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: _timerController.value,
                        backgroundColor:
                            colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.primary,
                        ),
                        minHeight: 5,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),

              // Tap hint subtext
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isFreezing
                          ? 'Tahan aktif (dijeda)'
                          : 'Tap untuk lanjut • Tahan untuk jeda',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: colorScheme.outline,
                      ),
                    ),
                    Icon(
                      Icons.touch_app_rounded,
                      size: 14,
                      color: colorScheme.outline,
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 1),

              // Center Audio Orb (tap manual to replay)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: appTheme.heroCtaBg,
                      shape: const CircleBorder(),
                      elevation: 0,
                      child: InkWell(
                        onTap: widget.onReplayAudio,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: appTheme.heroCardShadow,
                          ),
                          child: Icon(
                            Icons.volume_up_rounded,
                            size: 40,
                            color: appTheme.heroCtaFg,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // 3 decorative dots
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.primary.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.primary.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 1),

              // Bento Card Besar (Radius 32dp per DESIGN.md §10)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      decoration: BoxDecoration(
                        color: appTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: appTheme.borderHairline.withValues(alpha: 0.5),
                          width: 1.0,
                        ),
                        boxShadow: appTheme.cardAmbientShadow,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Status Badge "Benar Sekali!"
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: appTheme.readyBadgeBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 16,
                                  color: appTheme.readyBadgeFg,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Benar Sekali!',
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: appTheme.readyBadgeFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Target Word in Large Uppercase
                          Text(
                            widget.word.word.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: textTheme.headlineLarge?.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Part of Speech & Phonetic
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.word.pos.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: appTheme.selectedCardBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    widget.word.pos.toUpperCase(),
                                    style: textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                '/${widget.word.word.toLowerCase()}/',
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Inner Box (Arti & Definisi)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: appTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  widget.word.meaningId,
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.word.definitionId,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 13,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Bottom Double Check + Target Word
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.done_all_rounded,
                                size: 18,
                                color: appTheme.readyBadgeFg,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                widget.word.word.toLowerCase(),
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: appTheme.readyBadgeFg,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STATE B: Mode Ketik Salah (FigCraft: feedback_ketik_salah.png)
  // ---------------------------------------------------------------------------
  Widget _buildTypeWrongFeedback(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    final alignment = LetterDiffAligner.align(
      userInput: widget.userInput ?? '',
      targetWord: widget.word.word,
    );

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(colorScheme, textTheme, appTheme),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    // Audio Replay Pill Button (FigCraft §10)
                    Center(
                      child: Material(
                        color: appTheme.statOrbBg,
                        borderRadius: BorderRadius.circular(24),
                        child: InkWell(
                          onTap: widget.onReplayAudio,
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: appTheme.statOrbFg.withValues(alpha: 0.2),
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: appTheme.statOrbFg,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.volume_up_rounded,
                                    size: 16,
                                    color: colorScheme.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Dengar Ulang',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: appTheme.statOrbFg,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '/${widget.word.word.toLowerCase()}/',
                                      style: textTheme.bodySmall?.copyWith(
                                        fontSize: 11,
                                        color: appTheme.statOrbFg
                                            .withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kartu Analisis Diff (Dual-Row Alignment)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: appTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: appTheme.borderHairline.withValues(alpha: 0.6),
                          width: 1.0,
                        ),
                        boxShadow: appTheme.cardAmbientShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Baris 1: KETIKKAN KAMU
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: colorScheme.error,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'KETIKKAN KAMU',
                                    style: textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: appTheme.coralOrbBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  alignment.feedbackTag,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: appTheme.coralOrbFg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 6,
                              runSpacing: 6,
                              children: alignment.userInputSegments
                                  .map((seg) => LetterTile.fromDiffSegment(
                                        seg,
                                        isTargetRow: false,
                                        totalLetters:
                                            alignment.userInputSegments.length,
                                      ))
                                  .toList(),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Divider(
                              height: 1,
                              color:
                                  appTheme.borderHairline.withValues(alpha: 0.4),
                            ),
                          ),

                          // Baris 2: EJAAN BENAR
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: appTheme.readyBadgeFg,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'EJAAN BENAR',
                                    style: textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: appTheme.readyBadgeBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Kunci Jawaban',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: appTheme.readyBadgeFg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 6,
                              runSpacing: 6,
                              children: alignment.targetWordSegments
                                  .map((seg) => LetterTile.fromDiffSegment(
                                        seg,
                                        isTargetRow: true,
                                        totalLetters:
                                            alignment.targetWordSegments.length,
                                      ))
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kartu Definisi & Contoh
                    _buildDefinitionAndExampleCard(
                      colorScheme,
                      textTheme,
                      appTheme,
                    ),
                    const SizedBox(height: 24),

                    // Tombol CTA "Lanjut ->"
                    _buildNextButton(colorScheme, textTheme, appTheme),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STATE C: Mode Pilihan Ganda Salah (FigCraft: feedback_pilihan_ganda.png)
  // ---------------------------------------------------------------------------
  Widget _buildChoiceWrongFeedback(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    // Generate list of 4 options if not supplied
    final effectiveOptions = widget.options ??
        [
          widget.userInput ?? 'salah',
          widget.word.word.toLowerCase(),
          ...widget.word.fallbackDistractors.take(2),
        ];

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(colorScheme, textTheme, appTheme),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    // Audio Hero Orb (Tap manual to replay audio)
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Material(
                            color: appTheme.statOrbBg,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: widget.onReplayAudio,
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.volume_up_rounded,
                                  size: 32,
                                  color: appTheme.statOrbFg,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Phonetic capsule
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: appTheme.selectedCardBg,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.graphic_eq_rounded,
                                  size: 14,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '/${widget.word.word.toLowerCase()}/',
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dengarkan dan pilih ejaan yang benar',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 4 Hasil Pilihan Ganda Cards
                    ...effectiveOptions.map((opt) {
                      final isUserChosen =
                          opt.toLowerCase().trim() ==
                          (widget.userInput ?? '').toLowerCase().trim();
                      final isCorrectOption =
                          opt.toLowerCase().trim() ==
                          widget.word.word.toLowerCase().trim();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildChoiceResultCard(
                          optionText: opt,
                          isUserWrongChoice: isUserChosen && !isCorrectOption,
                          isCorrectKey: isCorrectOption,
                          colorScheme: colorScheme,
                          textTheme: textTheme,
                          appTheme: appTheme,
                        ),
                      );
                    }),
                    const SizedBox(height: 12),

                    // Double consonant / spelling trap breakdown chip
                    _buildSpellingTrapBreakdown(
                      widget.word.word,
                      colorScheme,
                      textTheme,
                      appTheme,
                    ),
                    const SizedBox(height: 14),

                    // Kartu Definisi & Contoh
                    _buildDefinitionAndExampleCard(
                      colorScheme,
                      textTheme,
                      appTheme,
                    ),
                    const SizedBox(height: 24),

                    // Tombol CTA "Lanjut ->"
                    _buildNextButton(colorScheme, textTheme, appTheme),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Card Helper: 4 Outcome Option Cards for Choice Wrong Feedback
  // ---------------------------------------------------------------------------
  Widget _buildChoiceResultCard({
    required String optionText,
    required bool isUserWrongChoice,
    required bool isCorrectKey,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppThemeExtension appTheme,
  }) {
    Color cardBg;
    Color borderCol;
    Color textCol;
    Widget trailingIcon;

    if (isUserWrongChoice) {
      cardBg = appTheme.coralOrbBg;
      borderCol = appTheme.coralOrbFg.withValues(alpha: 0.3);
      textCol = appTheme.coralOrbFg;
      trailingIcon = Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: appTheme.coralOrbFg.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.close_rounded,
          size: 18,
          color: appTheme.coralOrbFg,
        ),
      );
    } else if (isCorrectKey) {
      cardBg = appTheme.readyBadgeBg;
      borderCol = appTheme.readyBadgeFg.withValues(alpha: 0.3);
      textCol = appTheme.readyBadgeFg;
      trailingIcon = Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: appTheme.readyBadgeFg,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check_rounded,
          size: 18,
          color: colorScheme.onPrimary,
        ),
      );
    } else {
      cardBg = appTheme.surfaceElevated.withValues(alpha: 0.6);
      borderCol = appTheme.borderHairline.withValues(alpha: 0.4);
      textCol = colorScheme.outline;
      trailingIcon = Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: colorScheme.outline.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 56.0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderCol, width: 1.0),
        boxShadow: (isUserWrongChoice || isCorrectKey)
            ? appTheme.cardAmbientShadow
            : [],
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  optionText,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textCol,
                  ),
                ),
                if (isCorrectKey) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: appTheme.readyBadgeFg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Benar',
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          trailingIcon,
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Double Consonant / Spelling Trap Breakdown Chip (FigCraft §10)
  // ---------------------------------------------------------------------------
  Widget _buildSpellingTrapBreakdown(
    String word,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    final lower = word.toLowerCase();
    // Parse double consonants (e.g. "cc", "mm", "ss", etc.)
    final reg = RegExp(r'([b-df-hj-np-tv-z])\1');
    final matches = reg.allMatches(lower).toList();

    List<Widget> children = [];
    int lastEnd = 0;

    for (final match in matches) {
      if (match.start > lastEnd) {
        final regularPart = lower.substring(lastEnd, match.start);
        children.add(
          Text(
            regularPart.split('').join(' '),
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: colorScheme.onSurface,
            ),
          ),
        );
      }

      // Highlight double consonants in mint badge
      final doubleConsonant = match.group(0)!;
      children.add(
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: appTheme.readyBadgeBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            doubleConsonant,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: appTheme.readyBadgeFg,
            ),
          ),
        ),
      );

      lastEnd = match.end;
    }

    if (lastEnd < lower.length) {
      final remaining = lower.substring(lastEnd);
      children.add(
        Text(
          remaining.split('').join(' '),
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: colorScheme.onSurface,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: appTheme.selectedCardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: children,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bento Card: Definisi & Contoh Penggunaan
  // ---------------------------------------------------------------------------
  Widget _buildDefinitionAndExampleCard(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: appTheme.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: appTheme.borderHairline.withValues(alpha: 0.6),
          width: 1.0,
        ),
        boxShadow: appTheme.cardAmbientShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.word.word.toLowerCase(),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: colorScheme.onSurface,
                ),
              ),
              if (widget.word.pos.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: appTheme.readyBadgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.word.pos.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      color: appTheme.readyBadgeFg,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            'ARTI',
            style: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 0.8,
              color: colorScheme.outline,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.word.meaningId,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            'DEFINISI',
            style: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 0.8,
              color: colorScheme.outline,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.word.definitionId,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: colorScheme.onSurfaceVariant,
            ),
          ),

          if (widget.word.exampleEn.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: appTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '” CONTOH PENGGUNAAN',
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 0.8,
                          color: appTheme.heroCtaFg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '“${widget.word.exampleEn}”',
                    style: textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      fontSize: 14,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  if (widget.word.exampleId.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Terjemahan: “${widget.word.exampleId}”',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Action CTA Button: "Lanjut ->" (Amber 56dp, radius 28dp)
  // ---------------------------------------------------------------------------
  Widget _buildNextButton(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Semantics(
      button: true,
      label: 'Lanjut ke kata berikutnya',
      child: Material(
        color: appTheme.heroCtaBg,
        borderRadius: BorderRadius.circular(28),
        elevation: 0,
        child: InkWell(
          onTap: _triggerNext,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: appTheme.primaryCtaShadow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Lanjut',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: appTheme.heroCtaFg,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: appTheme.heroCtaFg,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

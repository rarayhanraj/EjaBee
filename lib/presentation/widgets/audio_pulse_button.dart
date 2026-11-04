import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme_extension.dart';

/// Big Tactile Audio Speaker Orb with Concentric Soundwave Pulse Animation
/// Conforming strictly to docs/DESIGN.md §9.4
class AudioPulseButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isPlaying;
  final double size;
  final String tooltip;
  final IconData icon;

  const AudioPulseButton({
    super.key,
    required this.onPressed,
    this.isPlaying = false,
    this.size = 96.0,
    this.tooltip = 'Dengarkan Pengucapan Kata',
    this.icon = Icons.volume_up_rounded,
  });

  @override
  State<AudioPulseButton> createState() => _AudioPulseButtonState();
}

class _AudioPulseButtonState extends State<AudioPulseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _waveAnimation;
  late Animation<double> _fadeAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    // 1200ms loop with Curves.easeInOutSine per DESIGN.md §7 & §9.4
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _waveAnimation = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    _fadeAnimation = Tween<double>(begin: 0.40, end: 0.10).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    if (widget.isPlaying) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AudioPulseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.animateTo(0.0, duration: const Duration(milliseconds: 300));
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onPressed == null) return;
    HapticFeedback.mediumImpact();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    const double outerWaveDiameter = 144.0;
    const double innerRingDiameter = 112.0;
    final double coreOrbDiameter = widget.size; // 96dp default
    final double centerIconSize = (widget.size * (33.0 / 96.0)).roundToDouble(); // 33dp

    // Color resolution
    final Color haloColor = colorScheme.primaryContainer;
    final Color orbColor = colorScheme.primary;
    final Color iconColor = colorScheme.onPrimaryContainer;

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: SizedBox(
          width: outerWaveDiameter,
          height: outerWaveDiameter,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Lapisan 1 & 2: Concentric Pulse Soundwave Rings (Active when isPlaying)
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Lapisan 1: Outer Halo Wave (144dp, 10-20% opacity)
                      Opacity(
                        opacity: widget.isPlaying ? _fadeAnimation.value : 0.0,
                        child: Transform.scale(
                          scale: _waveAnimation.value,
                          child: Container(
                            width: outerWaveDiameter,
                            height: outerWaveDiameter,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: haloColor.withValues(alpha: 0.20),
                            ),
                          ),
                        ),
                      ),
                      // Lapisan 2: Inner Halo Ring (112dp, 30-40% opacity)
                      Opacity(
                        opacity: widget.isPlaying ? (_fadeAnimation.value * 1.5).clamp(0.0, 0.40) : 0.0,
                        child: Transform.scale(
                          scale: 1.0 + (_waveAnimation.value - 1.0) * 0.5,
                          child: Container(
                            width: innerRingDiameter,
                            height: innerRingDiameter,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: haloColor.withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              // Lapisan 3 & 4: Core Speaker Orb & Center Icon
              GestureDetector(
                onTapDown: widget.onPressed != null
                    ? (_) => setState(() => _isPressed = true)
                    : null,
                onTapUp: widget.onPressed != null
                    ? (_) => setState(() => _isPressed = false)
                    : null,
                onTapCancel: () => setState(() => _isPressed = false),
                onTap: _handleTap,
                child: AnimatedScale(
                  scale: _isPressed ? 0.94 : (widget.isPlaying ? 1.04 : 1.0),
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    width: coreOrbDiameter,
                    height: coreOrbDiameter,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: orbColor,
                      boxShadow: _isPressed
                          ? const []
                          : (widget.isPlaying ? themeExt.primaryCtaShadow : themeExt.heroCardShadow),
                    ),
                    child: Center(
                      child: Icon(
                        widget.icon,
                        size: centerIconSize,
                        color: iconColor,
                      ),
                    ),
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

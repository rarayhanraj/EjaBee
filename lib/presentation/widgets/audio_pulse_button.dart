import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Big Tactile Audio Speaker Orb with Concentric Soundwave Pulse Animation
/// Conforming to stitch_prd_app_design & DESIGN.md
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
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.45).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutQuad),
    );

    _fadeAnimation = Tween<double>(begin: 0.6, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutQuad),
    );

    if (widget.isPlaying) {
      _pulseController.repeat();
    }
  }

  @override
  void didUpdateWidget(AudioPulseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _pulseController.repeat();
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

  @override
  Widget build(BuildContext context) {
    final double buttonSize = widget.size;
    final double ringSize = buttonSize * 1.5;

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: SizedBox(
          width: ringSize,
          height: ringSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Concentric Pulse Soundwave Rings (Active when isPlaying)
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer ring
                      Opacity(
                        opacity: widget.isPlaying ? _fadeAnimation.value : 0.0,
                        child: Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Container(
                            width: buttonSize * 1.35,
                            height: buttonSize * 1.35,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryFixed.withOpacity(0.35),
                            ),
                          ),
                        ),
                      ),
                      // Inner soft ring
                      Opacity(
                        opacity: widget.isPlaying ? (_fadeAnimation.value * 0.8) : 0.0,
                        child: Transform.scale(
                          scale: 1.0 + (_scaleAnimation.value - 1.0) * 0.6,
                          child: Container(
                            width: buttonSize * 1.18,
                            height: buttonSize * 1.18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryContainer.withOpacity(0.2),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              // Main Squishy Tactile Audio Speaker Orb
              GestureDetector(
                onTapDown: widget.onPressed != null
                    ? (_) => setState(() => _isPressed = true)
                    : null,
                onTapUp: widget.onPressed != null
                    ? (_) => setState(() => _isPressed = false)
                    : null,
                onTapCancel: () => setState(() => _isPressed = false),
                onTap: widget.onPressed,
                child: AnimatedScale(
                  scale: _isPressed ? 0.94 : (widget.isPlaying ? 1.04 : 1.0),
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: buttonSize,
                    height: buttonSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.secondaryContainer,
                          AppColors.primaryContainer,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(_isPressed ? 0.2 : 0.35),
                          offset: Offset(0, _isPressed ? 3 : 8),
                          blurRadius: _isPressed ? 8 : 20,
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(0.25),
                          offset: const Offset(-2, -2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedScale(
                        scale: widget.isPlaying ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        child: Icon(
                          widget.icon,
                          size: buttonSize * 0.46,
                          color: Colors.white,
                        ),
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

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/audio_readiness_service.dart';

/// Top Offline Status Pill indicating Google TTS offline readiness status
/// Conforming to stitch_prd_app_design & DESIGN.md
class OfflineStatusPill extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isSuccess;
  final VoidCallback? onTap;

  const OfflineStatusPill({
    super.key,
    this.label = '100% Offline · Google TTS Siap',
    this.icon = Icons.cloud_off_rounded,
    this.isSuccess = true,
    this.onTap,
  });

  factory OfflineStatusPill.fromStatus(
    AudioReadinessStatus status, {
    VoidCallback? onTap,
  }) {
    return OfflineStatusPill(
      label: status.isReady ? '100% Offline · Google TTS Siap' : status.userMessage,
      isSuccess: status.isReady,
      icon: status.isReady ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
      onTap: onTap,
    );
  }

  @override
  State<OfflineStatusPill> createState() => _OfflineStatusPillState();
}

class _OfflineStatusPillState extends State<OfflineStatusPill> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isSuccess ? AppColors.tertiaryFixed : AppColors.errorContainer;
    final fgColor = widget.isSuccess ? AppColors.onTertiaryFixed : AppColors.onErrorContainer;
    final iconColor = widget.isSuccess ? AppColors.tertiary : AppColors.error;

    Widget pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.icon,
            size: 15,
            color: iconColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              widget.label,
              style: AppTypography.labelMd.copyWith(
                color: fgColor,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (widget.onTap == null) return pill;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: pill,
      ),
    );
  }
}

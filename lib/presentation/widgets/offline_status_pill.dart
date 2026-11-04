import 'package:flutter/material.dart';
import '../../services/audio_readiness_service.dart';
import 'status_pill.dart';

/// Legacy adapter for StatusPill to maintain compatibility across callsites
class OfflineStatusPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSuccess;
  final VoidCallback? onTap;

  const OfflineStatusPill({
    super.key,
    this.label = 'Siap Bermain',
    this.icon = Icons.check_circle_rounded,
    this.isSuccess = true,
    this.onTap,
  });

  factory OfflineStatusPill.fromStatus(
    AudioReadinessStatus status, {
    VoidCallback? onTap,
  }) {
    return OfflineStatusPill(
      label: status.isReady ? 'Siap Bermain' : status.userMessage,
      isSuccess: status.isReady,
      icon: status.isReady ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: label,
      icon: icon,
      isSuccess: isSuccess,
      onTap: onTap,
    );
  }
}

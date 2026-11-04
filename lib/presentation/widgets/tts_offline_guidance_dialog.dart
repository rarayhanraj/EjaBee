import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../core/theme/app_typography.dart';
import '../../services/audio_readiness_service.dart';
import 'tactile_button.dart';

/// Modal dialog providing step-by-step guidance to download Google TTS offline voice data
class TtsOfflineGuidanceDialog extends StatefulWidget {
  final AudioReadinessStatus initialStatus;
  final AudioReadinessService readinessService;

  const TtsOfflineGuidanceDialog({
    super.key,
    required this.initialStatus,
    required this.readinessService,
  });

  static Future<bool> show(
    BuildContext context, {
    required AudioReadinessStatus initialStatus,
    required AudioReadinessService readinessService,
  }) async {
    final theme = Theme.of(context);
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: themeExt.modalBarrierColor,
      builder: (context) => TtsOfflineGuidanceDialog(
        initialStatus: initialStatus,
        readinessService: readinessService,
      ),
    );
    return result ?? false;
  }

  @override
  State<TtsOfflineGuidanceDialog> createState() => _TtsOfflineGuidanceDialogState();
}

class _TtsOfflineGuidanceDialogState extends State<TtsOfflineGuidanceDialog> {
  late AudioReadinessStatus _currentStatus;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.initialStatus;
  }

  Future<void> _handleRecheck() async {
    setState(() => _isChecking = true);
    try {
      final status = await widget.readinessService.checkReadiness();
      if (!mounted) return;

      setState(() {
        _currentStatus = status;
        _isChecking = false;
      });

      if (status.isReady) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: themeExt.surfaceElevated,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: themeExt.borderHairline),
          boxShadow: themeExt.modalDialogShadow,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Speaker / Voice Badge Accent
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: _currentStatus == AudioReadinessStatus.missingEngine
                      ? colorScheme.errorContainer
                      : colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _currentStatus == AudioReadinessStatus.missingEngine
                      ? Icons.settings_voice_rounded
                      : Icons.record_voice_over_rounded,
                  size: 32,
                  color: _currentStatus == AudioReadinessStatus.missingEngine
                      ? colorScheme.error
                      : colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                _currentStatus.dialogTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Description status
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _currentStatus.userMessage,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Step-by-Step Offline Setup Guide
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Petunjuk Pengaturan di Android:',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              _buildStepItem(
                context: context,
                step: '1',
                title: 'Buka Pengaturan HP',
                desc: 'Buka Pengaturan (Settings) > Aksesibilitas atau Sistem > Bahasa & Masukan.',
              ),
              _buildStepItem(
                context: context,
                step: '2',
                title: 'Pilih Keluaran Teks-ke-Suara',
                desc: 'Pilih Text-to-Speech (TTS) dan pastikan "Mesin Pilihan" adalah Google Text-to-Speech.',
              ),
              _buildStepItem(
                context: context,
                step: '3',
                title: 'Unduh Paket Suara en-US',
                desc: 'Ketuk ikon setelan Google TTS > Pasang data suara > pilih English (United States) dan unduh data suaranya.',
              ),
              _buildStepItem(
                context: context,
                step: '4',
                title: 'Periksa Ulang di EjaBee',
                desc: 'Setelah terunduh, kembali ke aplikasi EjaBee dan tekan tombol "Periksa Lagi".',
                isLast: true,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              TactileButton(
                onPressed: _isChecking ? null : _handleRecheck,
                variant: TactileButtonVariant.primary,
                height: 48,
                borderRadius: 24,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isChecking)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
                        ),
                      )
                    else ...[
                      Icon(Icons.refresh_rounded, size: 22, color: colorScheme.onPrimary),
                      const SizedBox(width: 8),
                      Text(
                        'Periksa Lagi',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),

              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Kembali',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepItem({
    required BuildContext context,
    required String step,
    required String title,
    required String desc,
    bool isLast = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Text(
              step,
              style: AppTypography.labelSm.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  desc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/audio_readiness_service.dart';
import 'tactile_button.dart';

/// Modal dialog providing step-by-step guidance to download Google TTS offline voice data
/// Conforming to PRD §6.2 & Tahap 5
class TtsOfflineGuidanceDialog extends StatefulWidget {
  final AudioReadinessStatus initialStatus;
  final AudioReadinessService readinessService;

  const TtsOfflineGuidanceDialog({
    super.key,
    required this.initialStatus,
    required this.readinessService,
  });

  /// Shows the guidance dialog. Returns `true` if re-check succeeded (TTS is ready),
  /// or `false` if user dismissed / tapped Kembali.
  static Future<bool> show(
    BuildContext context, {
    required AudioReadinessStatus initialStatus,
    required AudioReadinessService readinessService,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: AppColors.inverseSurface.withOpacity(0.6),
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
        // If ready, close dialog returning true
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
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.onSurface.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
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
                      ? AppColors.errorContainer
                      : AppColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _currentStatus == AudioReadinessStatus.missingEngine
                      ? Icons.settings_voice_rounded
                      : Icons.record_voice_over_rounded,
                  size: 32,
                  color: _currentStatus == AudioReadinessStatus.missingEngine
                      ? AppColors.error
                      : AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                _currentStatus.dialogTitle,
                style: AppTypography.headlineSm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Description status
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _currentStatus.userMessage,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.onErrorContainer,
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
                  style: AppTypography.labelLg.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              _buildStepItem(
                step: '1',
                title: 'Buka Pengaturan HP',
                desc: 'Buka Pengaturan (Settings) > Aksesibilitas atau Sistem > Bahasa & Masukan.',
              ),
              _buildStepItem(
                step: '2',
                title: 'Pilih Keluaran Teks-ke-Suara',
                desc: 'Pilih Text-to-Speech (TTS) dan pastikan "Mesin Pilihan" adalah Google Text-to-Speech.',
              ),
              _buildStepItem(
                step: '3',
                title: 'Unduh Paket Suara en-US',
                desc: 'Ketuk ikon setelan Google TTS > Pasang data suara > pilih English (United States) dan unduh data suaranya.',
              ),
              _buildStepItem(
                step: '4',
                title: 'Periksa Ulang di EjaBee',
                desc: 'Setelah terunduh, kembali ke aplikasi EjaBee dan tekan tombol "Periksa Lagi".',
                isLast: true,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              // Primary: Periksa Lagi
              TactileButton(
                onPressed: _isChecking ? null : _handleRecheck,
                height: 52,
                borderRadius: 999,
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isChecking)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.onPrimaryContainer),
                        ),
                      )
                    else ...[
                      const Icon(Icons.refresh_rounded, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Periksa Lagi',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Secondary: Kembali ke layar Play
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Kembali',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.onSurfaceVariant,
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
    required String step,
    required String title,
    required String desc,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Text(
              step,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.primary,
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
                  style: AppTypography.labelMd.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  desc,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../providers/game_providers.dart';
import '../widgets/bento_card.dart';

/// Settings Screen (Phase 2 - PRD §6.9)
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speechRate = ref.watch(speechRateSettingProvider);
    final themeMode = ref.watch(themeModeSettingProvider);
    final autoAdvanceDelay = ref.watch(autoAdvanceDelaySettingProvider);
    final sfxEnabled = ref.watch(sfxEnabledSettingProvider);
    final hapticEnabled = ref.watch(hapticEnabledSettingProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Pengaturan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Audio Speed Section
              _buildSectionTitle('Kecepatan Suara'),
              const SizedBox(height: 8),
              BentoCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildRadioRow<double>(
                      title: 'Lambat (0.75x)',
                      value: 0.75,
                      groupValue: speechRate,
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(speechRateSettingProvider.notifier).setRate(val);
                        }
                      },
                    ),
                    const Divider(height: 16),
                    _buildRadioRow<double>(
                      title: 'Normal (1.0x)',
                      value: 1.0,
                      groupValue: speechRate,
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(speechRateSettingProvider.notifier).setRate(val);
                        }
                      },
                    ),
                    const Divider(height: 16),
                    _buildRadioRow<double>(
                      title: 'Cepat (1.25x)',
                      value: 1.25,
                      groupValue: speechRate,
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(speechRateSettingProvider.notifier).setRate(val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 2. Theme Mode (Dark Mode) Section
              _buildSectionTitle('Tema Tampilan'),
              const SizedBox(height: 8),
              BentoCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildRadioRow<ThemeMode>(
                      title: 'Terang',
                      value: ThemeMode.light,
                      groupValue: themeMode,
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(themeModeSettingProvider.notifier).setThemeMode(val);
                        }
                      },
                    ),
                    const Divider(height: 16),
                    _buildRadioRow<ThemeMode>(
                      title: 'Gelap',
                      value: ThemeMode.dark,
                      groupValue: themeMode,
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(themeModeSettingProvider.notifier).setThemeMode(val);
                        }
                      },
                    ),
                    const Divider(height: 16),
                    _buildRadioRow<ThemeMode>(
                      title: 'Ikuti Sistem',
                      value: ThemeMode.system,
                      groupValue: themeMode,
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(themeModeSettingProvider.notifier).setThemeMode(val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 3. Auto-Advance Delay Section
              _buildSectionTitle('Jeda Otomatis'),
              const SizedBox(height: 8),
              BentoCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildRadioRow<int>(
                      title: '1.5 Detik (Cepat)',
                      value: 1,
                      groupValue: autoAdvanceDelay == 1 ? 1 : (autoAdvanceDelay == 2 ? 1 : 0),
                      onChanged: (_) {
                        ref.read(autoAdvanceDelaySettingProvider.notifier).setDelay(2);
                      },
                    ),
                    const Divider(height: 16),
                    _buildRadioRow<int>(
                      title: '3.0 Detik (Normal)',
                      value: 3,
                      groupValue: autoAdvanceDelay == 3 ? 3 : 0,
                      onChanged: (_) {
                        ref.read(autoAdvanceDelaySettingProvider.notifier).setDelay(3);
                      },
                    ),
                    const Divider(height: 16),
                    _buildRadioRow<int>(
                      title: '5.0 Detik (Santai)',
                      value: 5,
                      groupValue: autoAdvanceDelay >= 5 ? 5 : 0,
                      onChanged: (_) {
                        ref.read(autoAdvanceDelaySettingProvider.notifier).setDelay(5);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 4. Sound & Haptic Feedback Section
              _buildSectionTitle('Efek & Getaran'),
              const SizedBox(height: 8),
              BentoCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Efek Suara',
                        style: AppTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      value: sfxEnabled,
                      activeColor: AppColors.primary,
                      onChanged: (_) {
                        ref.read(sfxEnabledSettingProvider.notifier).toggle();
                      },
                    ),
                    const Divider(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Getaran (Haptic)',
                        style: AppTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      value: hapticEnabled,
                      activeColor: AppColors.primary,
                      onChanged: (_) {
                        ref.read(hapticEnabledSettingProvider.notifier).toggle();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 5. Reset Data Section
              _buildSectionTitle('Data & Progres'),
              const SizedBox(height: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _confirmResetData(context, ref),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.error.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Reset Riwayat & Statistik',
                            style: AppTypography.titleMd.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // About minimal info
              Center(
                child: Text(
                  '${AppConstants.appName} v${AppConstants.appVersion}',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.outline.withOpacity(0.6),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTypography.labelMd.copyWith(
        color: AppColors.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildRadioRow<T>({
    required String title,
    required T value,
    required T groupValue,
    required ValueChanged<T?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTypography.titleMd.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            Radio<T>(
              value: value,
              groupValue: groupValue,
              activeColor: AppColors.primary,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmResetData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Data?'),
        content: const Text(
          'Seluruh riwayat percobaan dan statistik belajar akan dihapus permanen. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(answerLogRepositoryProvider).clearAnswerLogs();
      ref.invalidate(overallStatsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Riwayat dan statistik berhasil direset.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

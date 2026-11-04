import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../providers/game_providers.dart';
import '../widgets/bento_card.dart';
import '../widgets/exit_confirmation_dialog.dart';

/// Settings Screen conforming to Modern Clean Educational Bento (docs/DESIGN.md §10 & Layar 8)
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final speechRate = ref.watch(speechRateSettingProvider);
    final themeMode = ref.watch(themeModeSettingProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: 44dp circular back button + centered "Pengaturan"
            _buildTopBar(context, theme, colorScheme, themeExt),

            // Scrollable Bento Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Bento 1: Tema Tampilan
                    _buildThemeBento(context, ref, theme, colorScheme, themeExt, themeMode),
                    const SizedBox(height: 16),

                    // Bento 2: Kecepatan Pelafalan & Uji Suara
                    _buildSpeechRateBento(context, ref, theme, colorScheme, themeExt, speechRate),
                    const SizedBox(height: 16),

                    // Bento 3: Manajemen Data Latihan (Reset Riwayat)
                    _buildDataManagementBento(context, ref, theme, colorScheme, themeExt),
                    const SizedBox(height: 32),

                    // Footer: EjaBee v2.0.0 • 100% Offline Build
                    _buildFooter(theme, colorScheme),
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

  Widget _buildTopBar(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    AppThemeExtension themeExt,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Circular Back Button 44dp
          Material(
            color: themeExt.surfaceCard,
            shape: CircleBorder(
              side: BorderSide(color: themeExt.borderHairline, width: 1.0),
            ),
            elevation: 0,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pop();
              },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),

          // Centered Title
          Text(
            'Pengaturan',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),

          // Symmetrical spacer
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildThemeBento(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    AppThemeExtension themeExt,
    ThemeMode currentMode,
  ) {
    return BentoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.palette_outlined,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tema Tampilan',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pilih nuansa kontras aplikasi',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Segmented Control: Terang | Gelap | Ikuti Sistem
          Container(
            height: 44,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                _buildThemeSegmentOption(
                  label: 'Terang',
                  mode: ThemeMode.light,
                  currentMode: currentMode,
                  onSelect: () => ref.read(themeModeSettingProvider.notifier).setThemeMode(ThemeMode.light),
                  theme: theme,
                  colorScheme: colorScheme,
                  themeExt: themeExt,
                ),
                _buildThemeSegmentOption(
                  label: 'Gelap',
                  mode: ThemeMode.dark,
                  currentMode: currentMode,
                  onSelect: () => ref.read(themeModeSettingProvider.notifier).setThemeMode(ThemeMode.dark),
                  theme: theme,
                  colorScheme: colorScheme,
                  themeExt: themeExt,
                ),
                _buildThemeSegmentOption(
                  label: 'Ikuti Sistem',
                  mode: ThemeMode.system,
                  currentMode: currentMode,
                  onSelect: () => ref.read(themeModeSettingProvider.notifier).setThemeMode(ThemeMode.system),
                  theme: theme,
                  colorScheme: colorScheme,
                  themeExt: themeExt,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSegmentOption({
    required String label,
    required ThemeMode mode,
    required ThemeMode currentMode,
    required VoidCallback onSelect,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required AppThemeExtension themeExt,
  }) {
    final isSelected = currentMode == mode;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onSelect();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? themeExt.surfaceCard : Colors.transparent,
            borderRadius: BorderRadius.circular(19),
            border: isSelected
                ? Border.all(color: themeExt.borderHairline, width: 1.0)
                : null,
            boxShadow: isSelected ? themeExt.cardAmbientShadow : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeechRateBento(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    AppThemeExtension themeExt,
    double currentRate,
  ) {
    return BentoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: themeExt.streakBadgeBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.speed_rounded,
                  size: 20,
                  color: themeExt.streakBadgeFg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kecepatan Pelafalan',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Sesuaikan tempo bicara penutur',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Segmented Button 3 opsi: 0.75x (Lambat) | 1.0x (Normal) | 1.25x (Cepat)
          Container(
            height: 44,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                _buildRateSegmentOption(
                  rate: 0.75,
                  label: '0.75x Lambat',
                  currentRate: currentRate,
                  onSelect: () => ref.read(speechRateSettingProvider.notifier).setRate(0.75),
                  theme: theme,
                  colorScheme: colorScheme,
                  themeExt: themeExt,
                ),
                _buildRateSegmentOption(
                  rate: 1.0,
                  label: '1.0x Normal',
                  currentRate: currentRate,
                  onSelect: () => ref.read(speechRateSettingProvider.notifier).setRate(1.0),
                  theme: theme,
                  colorScheme: colorScheme,
                  themeExt: themeExt,
                ),
                _buildRateSegmentOption(
                  rate: 1.25,
                  label: '1.25x Cepat',
                  currentRate: currentRate,
                  onSelect: () => ref.read(speechRateSettingProvider.notifier).setRate(1.25),
                  theme: theme,
                  colorScheme: colorScheme,
                  themeExt: themeExt,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action Button: Uji Suara Pelafalan
          Material(
            color: themeExt.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(ttsServiceProvider).speak('Apotek');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: themeExt.borderHairline, width: 1.0),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.volume_up_rounded,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Uji Suara Pelafalan',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_arrow_rounded,
                            size: 16,
                            color: colorScheme.onPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Dengarkan',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildRateSegmentOption({
    required double rate,
    required String label,
    required double currentRate,
    required VoidCallback onSelect,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required AppThemeExtension themeExt,
  }) {
    final isSelected = (currentRate - rate).abs() < 0.05;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onSelect();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? themeExt.surfaceCard : Colors.transparent,
            borderRadius: BorderRadius.circular(19),
            border: isSelected
                ? Border.all(color: themeExt.borderHairline, width: 1.0)
                : null,
            boxShadow: isSelected ? themeExt.cardAmbientShadow : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataManagementBento(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    ColorScheme colorScheme,
    AppThemeExtension themeExt,
  ) {
    return BentoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: themeExt.coralOrbBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.storage_rounded,
                  size: 20,
                  color: themeExt.coralOrbFg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manajemen Data Latihan',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Database tersimpan 100% lokal di perangkat',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Tombol Outlined Destruktif: "Reset Seluruh Riwayat Latihan"
          Material(
            color: themeExt.coralOrbBg.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _confirmResetData(context, ref),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colorScheme.error, width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Reset Seluruh Riwayat Latihan',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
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

  Future<void> _confirmResetData(BuildContext context, WidgetRef ref) async {
    final confirmed = await ExitConfirmationDialog.show(
      context,
      title: 'Reset Seluruh Riwayat?',
      message: 'Seluruh riwayat percobaan dan statistik belajar akan dihapus permanen dari perangkat lokal.',
      confirmLabel: 'Hapus Semua',
      cancelLabel: 'Batal',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );

    if (confirmed && context.mounted) {
      await ref.read(answerLogRepositoryProvider).clearAnswerLogs();
      ref.invalidate(overallStatsProvider);

      if (context.mounted) {
        final colorScheme = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Seluruh riwayat latihan berhasil dibersihkan.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onInverseSurface,
              ),
            ),
            backgroundColor: colorScheme.inverseSurface,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Widget _buildFooter(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Text(
        '${AppConstants.appName} v${AppConstants.appVersion} • 100% Offline Build',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../core/utils/data_licenses.dart';
import '../providers/game_providers.dart';
import '../widgets/app_screen_header.dart';
import '../widgets/bento_card.dart';
import '../widgets/exit_confirmation_dialog.dart';

/// Settings Screen conforming to Modern Clean Educational Bento & v3.1.0 cleanups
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

            // Scrollable Content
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

                    // Bento 3: Lisensi Sumber Data
                    _buildLicensesBento(context, theme, colorScheme, themeExt),
                    const SizedBox(height: 20),

                    // Manajemen Data Latihan: Hanya tombol merah "Reset Riwayat Latihan"
                    _buildDataManagementBento(context, ref, theme, colorScheme, themeExt),
                    const SizedBox(height: 32),

                    // Footer: EjaBee v3.1.0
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
    return const AppScreenHeader(
      title: 'Pengaturan',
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

          // Smooth sliding segmented control
          _buildSlidingSegmentControl<ThemeMode>(
            values: const [ThemeMode.light, ThemeMode.dark, ThemeMode.system],
            labels: const ['Terang', 'Gelap', 'Ikuti Sistem'],
            selectedValue: currentMode,
            onSelect: (mode) =>
                ref.read(themeModeSettingProvider.notifier).setThemeMode(mode),
            colorScheme: colorScheme,
            themeExt: themeExt,
            theme: theme,
          ),
        ],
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

          // Smooth sliding segmented control for speed
          _buildSlidingSegmentControl<double>(
            values: const [0.75, 1.0, 1.25],
            labels: const ['0.75x Lambat', '1.0x Normal', '1.25x Cepat'],
            selectedValue: currentRate,
            onSelect: (rate) =>
                ref.read(speechRateSettingProvider.notifier).setRate(rate),
            colorScheme: colorScheme,
            themeExt: themeExt,
            theme: theme,
          ),
          const SizedBox(height: 16),

          // Action Button: Uji Suara (Centered, functional, clean)
          Material(
            color: themeExt.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                final tts = ref.read(ttsServiceProvider);
                await tts.setSpeechRate(currentRate);
                await tts.speak('apple');
              },
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: themeExt.borderHairline, width: 1.0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.volume_up_rounded,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Uji Suara',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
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

  Widget _buildSlidingSegmentControl<T>({
    required List<T> values,
    required List<String> labels,
    required T selectedValue,
    required void Function(T) onSelect,
    required ColorScheme colorScheme,
    required AppThemeExtension themeExt,
    required ThemeData theme,
  }) {
    int selectedIndex = values.indexOf(selectedValue);
    if (selectedIndex < 0) {
      if (selectedValue is double) {
        selectedIndex = values.indexWhere(
            (v) => ((v as double) - selectedValue).abs() < 0.05);
      }
      if (selectedIndex < 0) selectedIndex = 0;
    }
    final count = values.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final pillWidth = (totalWidth - 6) / count;

        return Container(
          height: 44,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: themeExt.borderHairline.withValues(alpha: 0.5),
              width: 1.0,
            ),
          ),
          child: Stack(
            children: [
              // Gliding indicator pill
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: selectedIndex * pillWidth,
                top: 0,
                bottom: 0,
                width: pillWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: themeExt.surfaceCard,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: themeExt.borderHairline,
                      width: 1.0,
                    ),
                    boxShadow: themeExt.cardAmbientShadow,
                  ),
                ),
              ),

              // Clickable option text buttons
              Row(
                children: List.generate(count, (index) {
                  final isSelected = selectedIndex == index;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(values[index]),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeInOut,
                          style: (theme.textTheme.bodySmall ??
                                  const TextStyle())
                              .copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant,
                          ),
                          child: Text(labels[index]),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLicensesBento(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    AppThemeExtension themeExt,
  ) {
    return BentoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      onTap: () => showDataLicensesDialog(context),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: colorScheme.onPrimaryContainer,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lisensi Sumber Data',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Atribusi kamus fonetik IPA terbuka (MIT & BSD)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: colorScheme.outline,
            size: 24,
          ),
        ],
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
    return Material(
      color: themeExt.coralOrbBg.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _confirmResetData(context, ref),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                'Reset Riwayat Latihan',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmResetData(BuildContext context, WidgetRef ref) async {
    final confirmed = await ExitConfirmationDialog.show(
      context,
      title: 'Reset Seluruh Riwayat?',
      message:
          'Seluruh riwayat percobaan dan statistik belajar akan dihapus permanen dari perangkat lokal.',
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
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Widget _buildFooter(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Text(
        '${AppConstants.appName} v${AppConstants.appVersion}',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

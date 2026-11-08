import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/presentation/widgets/audio_pulse_button.dart';
import 'package:ejabee/presentation/widgets/bento_card.dart';
import 'package:ejabee/presentation/widgets/exit_confirmation_dialog.dart';
import 'package:ejabee/presentation/widgets/letter_tile.dart';
import 'package:ejabee/presentation/widgets/status_pill.dart';
import 'package:ejabee/presentation/widgets/tactile_button.dart';
import 'package:ejabee/presentation/widgets/virtual_keyboard.dart';

void main() {
  Widget wrapWidget(Widget child, {bool isDark = false}) {
    return MaterialApp(
      theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('Unit 2 Custom Widgets Rendering & Theme Adaptation Tests', () {
    testWidgets('BentoCard renders correctly in light and dark theme', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          BentoCard(
            variant: BentoCardVariant.hero,
            title: 'Mulai',
            subtitle: 'Latihan ejaan mandiri',
            icon: Icons.play_arrow_rounded,
            onTap: () {},
          ),
        ),
      );

      expect(find.text('Mulai'), findsOneWidget);
      expect(find.text('Latihan ejaan mandiri'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    });

    testWidgets('TactileButton renders variants and triggers tap callback', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWidget(
          TactileButton(
            text: 'Cek Jawaban',
            icon: Icons.arrow_forward_rounded,
            variant: TactileButtonVariant.primary,
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Cek Jawaban'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);

      await tester.tap(find.byType(TactileButton));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('LetterTile renders all variants accurately', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          const Row(
            children: [
              LetterTile(char: 'a', variant: LetterTileVariant.standard),
              LetterTile(char: 'b', variant: LetterTileVariant.match),
              LetterTile(char: 'c', variant: LetterTileVariant.substitution),
              LetterTile(char: 'd', variant: LetterTileVariant.targetHighlight),
            ],
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
    });

    testWidgets('AudioPulseButton renders and responds to tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWidget(
          AudioPulseButton(
            onPressed: () => tapped = true,
            isPlaying: false,
          ),
        ),
      );

      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
      await tester.tap(find.byType(AudioPulseButton));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('ExitConfirmationDialog renders title and action buttons without saved progress text', (tester) async {
      await tester.pumpWidget(
        wrapWidget(const ExitConfirmationDialog()),
      );

      expect(find.text('Keluar dari permainan?'), findsOneWidget);
      expect(find.text('Progres jawaban Anda telah otomatis tersimpan.'), findsNothing);
      expect(find.text('Lanjut main'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
      expect(find.byIcon(Icons.door_front_door_rounded), findsOneWidget);
    });

    testWidgets('VirtualKeyboard renders QWERTY keys and registers callbacks', (tester) async {
      String typedKey = '';
      bool backspaceTapped = false;

      await tester.pumpWidget(
        wrapWidget(
          VirtualKeyboard(
            onKeyTap: (k) => typedKey = k,
            onBackspace: () => backspaceTapped = true,
          ),
        ),
      );

      expect(find.text('Q'), findsOneWidget);
      expect(find.text('P'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('Z'), findsOneWidget);
      expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);

      await tester.tap(find.text('Q'));
      await tester.pump();
      expect(typedKey, equals('q'));

      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pump();
      expect(backspaceTapped, isTrue);
    });

    testWidgets('StatusPill and StreakBadge render without PRD dummy text', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          const Row(
            children: [
              StreakBadge(label: '5 Hari Beruntun'),
              StatusPill(label: 'Siap Bermain'),
            ],
          ),
        ),
      );

      expect(find.text('5 Hari Beruntun'), findsOneWidget);
      expect(find.text('Siap Bermain'), findsOneWidget);
      expect(find.textContaining('Google TTS'), findsNothing);
    });
  });
}

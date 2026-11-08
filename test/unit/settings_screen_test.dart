import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/data/repositories/answer_log_repository.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/settings_screen.dart';
import 'package:ejabee/services/tts_service.dart';

class FakeTtsService extends TtsService {
  @override
  String? lastSpokenText;

  @override
  Future<void> speak(String text, {bool focus = false}) async {
    lastSpokenText = text;
  }

  @override
  Future<void> stop({bool markAsInterrupted = false}) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  void resetRoundStatus() {}

  @override
  void addErrorListener(void Function(String msg) listener) {}

  @override
  void removeErrorListener(void Function(String msg) listener) {}
}

class FakeAnswerLogRepository implements AnswerLogRepository {
  bool cleared = false;

  @override
  Future<void> clearAnswerLogs() async {
    cleared = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (MethodCall methodCall) async => null,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (MethodCall methodCall) async => null,
    );
  });

  late SharedPreferences prefs;
  late FakeTtsService fakeTts;
  late FakeAnswerLogRepository fakeLogRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    fakeTts = FakeTtsService();
    fakeLogRepo = FakeAnswerLogRepository();
  });

  Widget buildSettingsApp({
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        speechRateSettingProvider.overrideWith((ref) => SpeechRateNotifier(prefs)),
        themeModeSettingProvider.overrideWith((ref) => ThemeModeNotifier(prefs)),
        ttsServiceProvider.overrideWithValue(fakeTts),
        answerLogRepositoryProvider.overrideWithValue(fakeLogRepo),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const SettingsScreen(),
      ),
    );
  }

  group('SettingsScreen Unit & Interaction Tests', () {
    testWidgets('renders all 3 Bento cards and components in Light Mode', (tester) async {
      await tester.pumpWidget(buildSettingsApp());
      await tester.pump(const Duration(milliseconds: 300));

      // Top bar
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      // Bento 1: Tema Tampilan
      expect(find.text('Tema Tampilan'), findsOneWidget);
      expect(find.text('Pilih nuansa kontras aplikasi'), findsOneWidget);
      expect(find.text('Terang'), findsOneWidget);
      expect(find.text('Gelap'), findsOneWidget);
      expect(find.text('Ikuti Sistem'), findsOneWidget);

      // Bento 2: Kecepatan Pelafalan & Uji Suara
      expect(find.text('Kecepatan Pelafalan'), findsOneWidget);
      expect(find.text('Sesuaikan tempo bicara penutur'), findsOneWidget);
      expect(find.text('0.75x Lambat'), findsOneWidget);
      expect(find.text('1.0x Normal'), findsOneWidget);
      expect(find.text('1.25x Cepat'), findsOneWidget);
      expect(find.text('Uji Suara'), findsOneWidget);

      // Manajemen Data Latihan (Hanya tombol merah tanpa card/deskripsi)
      expect(find.text('Reset Riwayat Latihan'), findsOneWidget);
      expect(find.text('Manajemen Data Latihan'), findsNothing);

      // Footer
      expect(find.text('EjaBee v3.1.2'), findsOneWidget);
    });

    testWidgets('renders properly in Dark Mode without overflowing', (tester) async {
      await tester.pumpWidget(buildSettingsApp(themeMode: ThemeMode.dark));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Tema Tampilan'), findsOneWidget);
      expect(find.text('Kecepatan Pelafalan'), findsOneWidget);
      expect(find.text('Reset Riwayat Latihan'), findsOneWidget);
    });

    testWidgets('tapping Uji Suara triggers TTS speech', (tester) async {
      await tester.pumpWidget(buildSettingsApp());
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeTts.lastSpokenText, isNull);

      final testBtn = find.text('Uji Suara');
      await tester.ensureVisible(testBtn);
      await tester.tap(testBtn);
      await tester.pump(const Duration(milliseconds: 100));

      expect(fakeTts.lastSpokenText, equals('apple'));
    });

    testWidgets('tapping speech rate options updates setting', (tester) async {
      await tester.pumpWidget(buildSettingsApp());
      await tester.pump(const Duration(milliseconds: 300));

      final fastOption = find.text('1.25x Cepat');
      await tester.ensureVisible(fastOption);
      await tester.tap(fastOption);
      await tester.pump(const Duration(milliseconds: 100));

      expect(prefs.getDouble(AppConstants.prefKeySpeechRate), equals(1.25));
    });

    testWidgets('tapping theme mode option updates setting', (tester) async {
      await tester.pumpWidget(buildSettingsApp());
      await tester.pump(const Duration(milliseconds: 300));

      final darkOption = find.text('Gelap');
      await tester.ensureVisible(darkOption);
      await tester.tap(darkOption);
      await tester.pump(const Duration(milliseconds: 100));

      expect(prefs.getString(AppConstants.prefKeyDarkMode), equals('dark'));
    });

    testWidgets('reset button triggers destructive confirmation dialog and can cancel', (tester) async {
      await tester.pumpWidget(buildSettingsApp());
      await tester.pump(const Duration(milliseconds: 300));

      final resetBtn = find.text('Reset Riwayat Latihan');
      await tester.ensureVisible(resetBtn);
      await tester.tap(resetBtn);
      await tester.pump(const Duration(milliseconds: 300));

      // Verify destructive dialog is shown
      expect(find.text('Reset Seluruh Riwayat?'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Hapus Semua'), findsOneWidget);

      // Tap Batal
      await tester.tap(find.text('Batal'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeLogRepo.cleared, isFalse);
      expect(find.text('Reset Seluruh Riwayat?'), findsNothing);
    });

    testWidgets('reset button confirmation triggers clearAnswerLogs and shows snackbar', (tester) async {
      await tester.pumpWidget(buildSettingsApp());
      await tester.pump(const Duration(milliseconds: 300));

      final resetBtn = find.text('Reset Riwayat Latihan');
      await tester.ensureVisible(resetBtn);
      await tester.tap(resetBtn);
      await tester.pump(const Duration(milliseconds: 300));

      // Tap Hapus Semua
      await tester.tap(find.text('Hapus Semua'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeLogRepo.cleared, isTrue);
      expect(find.text('Seluruh riwayat latihan berhasil dibersihkan.'), findsOneWidget);
    });

    testWidgets('renders Lisensi Sumber Data bento card and opens license dialog', (tester) async {
      await tester.pumpWidget(buildSettingsApp());
      await tester.pump(const Duration(milliseconds: 300));

      final licenseBento = find.text('Lisensi Sumber Data');
      expect(licenseBento, findsOneWidget);
      await tester.ensureVisible(licenseBento);
      await tester.tap(licenseBento);
      await tester.pumpAndSettle();

      // Verify modal dialog appears with attributions
      expect(find.text('Transkripsi Fonetik IPA'), findsOneWidget);
      expect(find.text('ipa-dict (en_US)'), findsOneWidget);
      expect(find.text('CMUdict (0.7b)'), findsOneWidget);
      expect(find.text('Semua Lisensi Aplikasi'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);

      // Tap Tutup
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      expect(find.text('Transkripsi Fonetik IPA'), findsNothing);
    });
  });
}

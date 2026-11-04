import sys
import unittest

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')


class MockFlutterTts:
    def __init__(self, engines=None, is_installed=1, voices=None):
        self.engines = engines if engines is not None else ['com.google.android.tts']
        self.is_installed = is_installed
        self.voices = voices if voices is not None else [{'name': 'en-us-x-local', 'locale': 'en-US', 'network_required': False}]
        self.active_engine = None
        self.language = 'en-US'
        self.speech_rate = 0.5
        self.volume = 1.0
        self.pitch = 1.0
        self.speaking = False
        self.speak_calls = []
        self.stop_calls = 0

        # Handlers
        self.start_handler = None
        self.completion_handler = None
        self.cancel_handler = None
        self.error_handler = None

    def get_engines(self):
        return self.engines

    def set_engine(self, engine):
        if engine in self.engines:
            self.active_engine = engine
            return 1
        return 0

    def is_language_installed(self, locale):
        return self.is_installed

    def get_voices(self):
        return self.voices

    def set_language(self, locale):
        self.language = locale

    def set_speech_rate(self, rate):
        self.speech_rate = rate

    def set_volume(self, volume):
        self.volume = volume

    def set_pitch(self, pitch):
        self.pitch = pitch

    def speak(self, text):
        self.speaking = True
        self.speak_calls.append(text)
        if self.start_handler:
            self.start_handler()
        return 1

    def stop(self):
        self.speaking = False
        self.stop_calls += 1
        if self.cancel_handler:
            self.cancel_handler()
        return 1

    def complete_speech(self):
        self.speaking = False
        if self.completion_handler:
            self.completion_handler()

    def fail_speech(self, err_msg):
        self.speaking = False
        if self.error_handler:
            self.error_handler(err_msg)


class AudioReadinessStatus:
    READY = 'ready'
    MISSING_ENGINE = 'missingEngine'
    MISSING_LANGUAGE = 'missingLanguage'
    REQUIRES_NETWORK = 'requiresNetwork'
    UNKNOWN_ERROR = 'unknownError'


class AudioReadinessServiceLogic:
    def __init__(self, mock_tts):
        self._tts = mock_tts

    def check_readiness(self):
        try:
            engines = self._tts.get_engines()
            if not engines:
                return AudioReadinessStatus.MISSING_ENGINE

            if 'com.google.android.tts' in engines:
                self._tts.set_engine('com.google.android.tts')

            is_installed = self._tts.is_language_installed('en-US')
            if not (is_installed == 1 or is_installed is True or is_installed == 'true'):
                return AudioReadinessStatus.MISSING_LANGUAGE

            try:
                voices = self._tts.get_voices()
                if voices:
                    found_en_us = False
                    has_offline_voice = False
                    for v in voices:
                        if isinstance(v, dict):
                            loc = str(v.get('locale', v.get('lang', ''))).lower().replace('_', '-')
                            if loc == 'en-us':
                                found_en_us = True
                                net_req = v.get('network_required', v.get('networkRequired'))
                                if net_req is False or net_req == 'false' or net_req == 0:
                                    has_offline_voice = True
                                    break
                    if found_en_us and not has_offline_voice:
                        return AudioReadinessStatus.REQUIRES_NETWORK
            except Exception:
                pass

            return AudioReadinessStatus.READY
        except Exception:
            return AudioReadinessStatus.UNKNOWN_ERROR


class TtsServiceLogic:
    def __init__(self, mock_tts):
        self._tts = mock_tts
        self._is_speaking = False
        self._was_interrupted = False
        self._is_completed = False
        self._last_spoken_text = None
        self._speech_rate = 0.5
        self._error_listeners = []
        self._init_tts()

    def _init_tts(self):
        def on_start():
            self._is_speaking = True
            self._was_interrupted = False
            self._is_completed = False
        self._tts.start_handler = on_start

        def on_complete():
            self._is_speaking = False
            self._was_interrupted = False
            self._is_completed = True
        self._tts.completion_handler = on_complete

        def on_cancel():
            self._is_speaking = False
            self._was_interrupted = True
        self._tts.cancel_handler = on_cancel

        def on_error(msg):
            self._is_speaking = False
            self._was_interrupted = True
            for listener in self._error_listeners:
                listener("Audio gagal, coba lagi")
        self._tts.error_handler = on_error

        engines = self._tts.get_engines()
        if 'com.google.android.tts' in engines:
            self._tts.set_engine('com.google.android.tts')

    def add_error_listener(self, listener):
        self._error_listeners.append(listener)

    def speak(self, text):
        if not text:
            return
        self.stop()
        self._last_spoken_text = text
        self._was_interrupted = False
        self._is_completed = False
        self._tts.speak(text)

    def stop(self, mark_as_interrupted=False):
        if self._is_speaking and mark_as_interrupted:
            self._was_interrupted = True
        self._tts.stop()
        self._is_speaking = False

    def replay_if_interrupted(self):
        if self._was_interrupted and not self._is_completed and self._last_spoken_text:
            self._was_interrupted = False  # Reset guard
            self.speak(self._last_spoken_text)
            return True
        return False

    def reset_round_status(self):
        self._was_interrupted = False
        self._is_completed = False
        self._last_spoken_text = None


class LifecycleServiceLogic:
    def __init__(self, tts_service):
        self._tts = tts_service
        self.game_pause_called = 0
        self.game_resume_called = 0
        self.is_waiting_for_answer = lambda: False

    def on_pause(self):
        self._tts.stop(mark_as_interrupted=True)
        self.game_pause_called += 1

    def on_resume(self):
        self.game_resume_called += 1
        if self.is_waiting_for_answer() and self._tts._was_interrupted:
            self._tts.replay_if_interrupted()


class TestServiceLayer(unittest.TestCase):
    def test_audio_readiness_all_ok(self):
        mock_tts = MockFlutterTts(
            engines=['com.google.android.tts'],
            is_installed=1,
            voices=[{'name': 'en-us-voice', 'locale': 'en-US', 'network_required': False}]
        )
        service = AudioReadinessServiceLogic(mock_tts)
        status = service.check_readiness()
        self.assertEqual(status, AudioReadinessStatus.READY)
        self.assertEqual(mock_tts.active_engine, 'com.google.android.tts')

    def test_audio_readiness_missing_engine(self):
        mock_tts = MockFlutterTts(engines=[])
        service = AudioReadinessServiceLogic(mock_tts)
        status = service.check_readiness()
        self.assertEqual(status, AudioReadinessStatus.MISSING_ENGINE)

    def test_audio_readiness_missing_language(self):
        mock_tts = MockFlutterTts(engines=['com.google.android.tts'], is_installed=0)
        service = AudioReadinessServiceLogic(mock_tts)
        status = service.check_readiness()
        self.assertEqual(status, AudioReadinessStatus.MISSING_LANGUAGE)

    def test_audio_readiness_requires_network(self):
        mock_tts = MockFlutterTts(
            engines=['com.google.android.tts'],
            is_installed=1,
            voices=[{'name': 'en-us-cloud', 'locale': 'en-US', 'network_required': True}]
        )
        service = AudioReadinessServiceLogic(mock_tts)
        status = service.check_readiness()
        self.assertEqual(status, AudioReadinessStatus.REQUIRES_NETWORK)

    def test_tts_service_speak_and_completion(self):
        mock_tts = MockFlutterTts()
        tts = TtsServiceLogic(mock_tts)

        tts.speak('elephant')
        self.assertTrue(tts._is_speaking)
        self.assertFalse(tts._was_interrupted)
        self.assertFalse(tts._is_completed)
        self.assertEqual(tts._last_spoken_text, 'elephant')

        mock_tts.complete_speech()
        self.assertFalse(tts._is_speaking)
        self.assertTrue(tts._is_completed)
        self.assertFalse(tts._was_interrupted)

    def test_tts_service_sequential_halt(self):
        mock_tts = MockFlutterTts()
        tts = TtsServiceLogic(mock_tts)

        tts.speak('apple')
        stop_count_before = mock_tts.stop_calls
        tts.speak('banana')
        # Speaking new word must halt previous speech first
        self.assertGreater(mock_tts.stop_calls, stop_count_before)
        self.assertEqual(tts._last_spoken_text, 'banana')

    def test_tts_interruption_and_replay_guard(self):
        mock_tts = MockFlutterTts()
        tts = TtsServiceLogic(mock_tts)

        tts.speak('butterfly')
        # Simulate app backgrounding while speaking
        tts.stop(mark_as_interrupted=True)
        self.assertFalse(tts._is_speaking)
        self.assertTrue(tts._was_interrupted)

        # First replay succeeds
        replayed = tts.replay_if_interrupted()
        self.assertTrue(replayed)
        self.assertEqual(mock_tts.speak_calls[-1], 'butterfly')
        self.assertFalse(tts._was_interrupted)

        # Second replay immediately does NOT repeat (no infinite loop)
        replayed_again = tts.replay_if_interrupted()
        self.assertFalse(replayed_again)

    def test_tts_error_listener(self):
        mock_tts = MockFlutterTts()
        tts = TtsServiceLogic(mock_tts)
        errors = []
        tts.add_error_listener(lambda msg: errors.append(msg))

        tts.speak('test')
        mock_tts.fail_speech('TTS synthesis engine died')

        self.assertEqual(len(errors), 1)
        self.assertEqual(errors[0], 'Audio gagal, coba lagi')
        self.assertTrue(tts._was_interrupted)

    def test_lifecycle_integration_with_interrupted_audio(self):
        mock_tts = MockFlutterTts()
        tts = TtsServiceLogic(mock_tts)
        lifecycle = LifecycleServiceLogic(tts)

        # Game is waiting for answer
        lifecycle.is_waiting_for_answer = lambda: True

        tts.speak('galaxy')
        self.assertTrue(tts._is_speaking)

        # App paused (e.g. phone call or background)
        lifecycle.on_pause()
        self.assertEqual(lifecycle.game_pause_called, 1)
        self.assertFalse(tts._is_speaking)
        self.assertTrue(tts._was_interrupted)

        # App resumed
        lifecycle.on_resume()
        self.assertEqual(lifecycle.game_resume_called, 1)
        # Should have replayed 'galaxy' 1x
        self.assertEqual(mock_tts.speak_calls.count('galaxy'), 2)
        self.assertFalse(tts._was_interrupted)

    def test_lifecycle_integration_when_already_completed(self):
        mock_tts = MockFlutterTts()
        tts = TtsServiceLogic(mock_tts)
        lifecycle = LifecycleServiceLogic(tts)
        lifecycle.is_waiting_for_answer = lambda: True

        tts.speak('sun')
        mock_tts.complete_speech()  # Completed cleanly before pause
        self.assertTrue(tts._is_completed)

        lifecycle.on_pause()
        lifecycle.on_resume()

        # Should NOT replay if already completed cleanly
        self.assertEqual(mock_tts.speak_calls.count('sun'), 1)


if __name__ == '__main__':
    print("=" * 60)
    print("   EjaBee Hardware & TTS Service Layer Verification Suite   ")
    print("=" * 60)
    suite = unittest.TestLoader().loadTestsFromTestCase(TestServiceLayer)
    runner = unittest.TextTestRunner(verbosity=2)
    result = runner.run(suite)
    if result.wasSuccessful():
        print("\n🎉 ALL HARDWARE & TTS SERVICE LAYER TESTS PASSED WITH 100% SUCCESS!")
        sys.exit(0)
    else:
        print("\n❌ SOME TESTS FAILED!")
        sys.exit(1)

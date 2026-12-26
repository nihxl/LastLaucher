import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PomodoroPhase { lockIn, relax }

class PomodoroPreset {
  const PomodoroPreset(this.lockInMinutes, this.relaxMinutes);

  final int lockInMinutes;
  final int relaxMinutes;

  String get label => '$lockInMinutes / $relaxMinutes';
}

/// Persistent, shell-owned Pomodoro timer state.
///
/// Runs independently of [PomodoroScreen] so leaving the section does not
/// pause or reset the active countdown.
class PomodoroState extends ChangeNotifier {
  PomodoroState(this._prefs, this._appChannel) {
    _lockInMinutes = _prefs.getInt(_lockInKey) ?? 25;
    _relaxMinutes = _prefs.getInt(_relaxKey) ?? 5;
    _soundUri = _prefs.getString(_soundUriKey);
    _remainingSeconds = _lockInMinutes * 60;
  }

  static const _lockInKey = 'pomodoro_lock_in_minutes';
  static const _relaxKey = 'pomodoro_relax_minutes';
  static const _soundUriKey = 'pomodoro_sound_uri';

  static const List<PomodoroPreset> presets = [
    PomodoroPreset(25, 5),
    PomodoroPreset(50, 10),
    PomodoroPreset(15, 3),
  ];

  final SharedPreferences _prefs;
  final AppChannel _appChannel;

  int _lockInMinutes = 25;
  int _relaxMinutes = 5;
  String? _soundUri;
  PomodoroPhase _phase = PomodoroPhase.lockIn;
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  int _completedSessions = 0;

  Timer? _ticker;
  DateTime? _phaseEndsAt;

  int get lockInMinutes => _lockInMinutes;
  int get relaxMinutes => _relaxMinutes;
  String? get soundUri => _soundUri;
  PomodoroPhase get phase => _phase;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int get completedSessions => _completedSessions;

  bool get isAtPhaseStart =>
      !_isRunning && _remainingSeconds == _phaseDurationSeconds(_phase);

  int _phaseDurationSeconds(PomodoroPhase phase) {
    return (phase == PomodoroPhase.lockIn ? _lockInMinutes : _relaxMinutes) *
        60;
  }

  String get formattedRemaining {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void start() {
    if (_isRunning) return;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = _phaseDurationSeconds(_phase);
    }
    _isRunning = true;
    _phaseEndsAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    _playCycleAlert(isCompletion: false);
    _startTicker();
    notifyListeners();
  }

  void pause() {
    if (!_isRunning) return;
    _syncRemainingFromClock();
    _isRunning = false;
    _phaseEndsAt = null;
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    _isRunning = false;
    _phaseEndsAt = null;
    _remainingSeconds = _phaseDurationSeconds(_phase);
    notifyListeners();
  }

  void skipPhase() {
    final wasRunning = _isRunning;
    _ticker?.cancel();
    _ticker = null;
    _isRunning = false;
    _phaseEndsAt = null;
    _phase = _phase == PomodoroPhase.lockIn
        ? PomodoroPhase.relax
        : PomodoroPhase.lockIn;
    _remainingSeconds = _phaseDurationSeconds(_phase);
    if (wasRunning) {
      start();
    } else {
      notifyListeners();
    }
  }

  Future<void> setDurations({
    required int lockInMinutes,
    required int relaxMinutes,
  }) async {
    _lockInMinutes = lockInMinutes.clamp(1, 180);
    _relaxMinutes = relaxMinutes.clamp(1, 60);
    await _prefs.setInt(_lockInKey, _lockInMinutes);
    await _prefs.setInt(_relaxKey, _relaxMinutes);
    reset();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _syncRemainingFromClock();
      if (_remainingSeconds <= 0) {
        _onPhaseComplete();
      } else {
        notifyListeners();
      }
    });
  }

  void _syncRemainingFromClock() {
    final endsAt = _phaseEndsAt;
    if (endsAt == null) return;
    final diff = endsAt.difference(DateTime.now()).inSeconds;
    _remainingSeconds = diff > 0 ? diff : 0;
  }

  void _onPhaseComplete() {
    _playCycleAlert(isCompletion: true);
    if (_phase == PomodoroPhase.lockIn) {
      _completedSessions++;
      _phase = PomodoroPhase.relax;
    } else {
      _phase = PomodoroPhase.lockIn;
    }
    _remainingSeconds = _phaseDurationSeconds(_phase);
    _phaseEndsAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    notifyListeners();
  }

  Future<void> pickSound() async {
    final picked = await _appChannel.pickPomodoroSound(currentUri: _soundUri);
    if (picked == null) return;
    _soundUri = picked;
    await _prefs.setString(_soundUriKey, picked);
    notifyListeners();
  }

  void _playCycleAlert({required bool isCompletion}) {
    _appChannel.playPomodoroAlert(
      isCompletion: isCompletion,
      soundUri: _soundUri,
    );
    if (isCompletion) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

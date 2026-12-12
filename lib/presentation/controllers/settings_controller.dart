import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_storage_service.dart';

/// Immutable state for user studio preferences stored locally.
class SettingsState {
  const SettingsState({
    this.soundEffects = true,
    this.haptics = true,
    this.autoSaveDrafts = true,
  });

  final bool soundEffects;
  final bool haptics;
  final bool autoSaveDrafts;

  SettingsState copyWith({
    bool? soundEffects,
    bool? haptics,
    bool? autoSaveDrafts,
  }) {
    return SettingsState(
      soundEffects: soundEffects ?? this.soundEffects,
      haptics: haptics ?? this.haptics,
      autoSaveDrafts: autoSaveDrafts ?? this.autoSaveDrafts,
    );
  }
}

/// Riverpod [AsyncNotifier] managing persisted studio preferences via [appStorage].
class SettingsController extends AsyncNotifier<SettingsState> {
  static const String soundEffectsKey = 'settings_sound_effects';
  static const String hapticsKey = 'settings_haptics';
  static const String autoSaveDraftsKey = 'settings_auto_save_drafts';

  @override
  Future<SettingsState> build() async {
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      appStorage.get(soundEffectsKey, defaultValue: true),
      appStorage.get(hapticsKey, defaultValue: true),
      appStorage.get(autoSaveDraftsKey, defaultValue: true),
    ]);

    return SettingsState(
      soundEffects: results[0] as bool? ?? true,
      haptics: results[1] as bool? ?? true,
      autoSaveDrafts: results[2] as bool? ?? true,
    );
  }

  Future<void> _updateSetting({
    required String key,
    required bool value,
    required SettingsState Function(SettingsState current) updater,
  }) async {
    final current = state.value ?? const SettingsState();
    state = AsyncData<SettingsState>(updater(current));
    await appStorage.add(key, value);
  }

  /// Toggles sound effects and persists the preference to [appStorage].
  Future<void> setSoundEffects(bool value) {
    return _updateSetting(
      key: soundEffectsKey,
      value: value,
      updater: (SettingsState s) => s.copyWith(soundEffects: value),
    );
  }

  /// Toggles haptic feedback and persists the preference to [appStorage].
  Future<void> setHaptics(bool value) {
    return _updateSetting(
      key: hapticsKey,
      value: value,
      updater: (SettingsState s) => s.copyWith(haptics: value),
    );
  }

  /// Toggles auto-saving drafts and persists the preference to [appStorage].
  Future<void> setAutoSaveDrafts(bool value) {
    return _updateSetting(
      key: autoSaveDraftsKey,
      value: value,
      updater: (SettingsState s) => s.copyWith(autoSaveDrafts: value),
    );
  }
}

/// Riverpod provider exposing [SettingsController].
final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, SettingsState>(
  SettingsController.new,
);

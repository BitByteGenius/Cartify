import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// App-wide GetX Theme Engine controller supporting:
/// - System / Light / Dark mode + optional Dark-mode AMOLED pure black
/// - Curated WCAG >= 4.5:1 accent color presets
/// - User font comfort multiplier (`0.95 | 1.0 | 1.1`)
/// - Instant synchronous persistence via [GetStorage] before `runApp()`
class ThemeController extends GetxController {
  static const String storageKey = 'ojikart_theme_prefs';

  static ThemeController get instance => Get.find();

  static ThemeController get orRegister {
    if (Get.isRegistered<ThemeController>()) {
      return Get.find<ThemeController>();
    }
    return bootstrapSync();
  }

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxString selectedAccentKey = 'emerald'.obs;
  final RxDouble fontScalePreference = 1.0.obs;
  final RxBool useTrueBlackAmoled = false.obs;
  final RxList<ThemeAccentPreset> presets =
      <ThemeAccentPreset>[...ThemeAccentPreset.defaults].obs;

  /// Optional callback wired by AccountHubController when user is logged in.
  Future<void> Function(Map<String, dynamic> prefs)? onSyncRemote;

  /// Synchronously loads saved preferences and registers [ThemeController]
  /// before `runApp()` so startup never flashes the wrong theme.
  static ThemeController bootstrapSync() {
    if (Get.isRegistered<ThemeController>()) {
      return Get.find<ThemeController>();
    }
    final ctrl = ThemeController().._loadLocalSync();
    return Get.put<ThemeController>(ctrl, permanent: true);
  }

  ThemeAccentPreset get activePreset => ThemeAccentPreset.resolve(
        selectedAccentKey.value,
        catalog: presets,
      );

  ThemeData get lightTheme => AppTheme.buildLightTheme(preset: activePreset);

  ThemeData get darkTheme => AppTheme.buildDarkTheme(
        preset: activePreset,
        trueBlackAmoled: useTrueBlackAmoled.value,
      );

  String get modeLabel {
    switch (themeMode.value) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  String get activeSummaryLabel => '$modeLabel • ${activePreset.label}';

  void _loadLocalSync() {
    try {
      final raw = GetStorage().read(storageKey);
      if (raw is Map) {
        final map = Map<String, dynamic>.from(raw);
        themeMode.value = _parseMode(map['mode']);
        final accent = (map['accentKey'] ?? 'emerald').toString();
        selectedAccentKey.value =
            ThemeAccentPreset.resolve(accent, catalog: presets).key;
        final scale = double.tryParse('${map['fontScale'] ?? 1.0}') ?? 1.0;
        fontScalePreference.value = scale.clamp(0.95, 1.15);
        useTrueBlackAmoled.value = map['trueBlackAmoled'] == true;
      }
    } catch (_) {
      // Safe no-op in tests when GetStorage.init() has not run.
    }
  }

  Future<void> _saveLocalAndSync() async {
    final payload = toPreferencePayload();
    try {
      await GetStorage().write(storageKey, payload);
    } catch (_) {}
    final sync = onSyncRemote;
    if (sync != null) {
      try {
        await sync(payload);
      } catch (_) {}
    }
  }

  Map<String, dynamic> toPreferencePayload() => {
        'mode': themeMode.value.name,
        'accentKey': selectedAccentKey.value,
        'fontScale': fontScalePreference.value,
        'trueBlackAmoled': useTrueBlackAmoled.value,
      };

  void applyServerPresets(List<ThemeAccentPreset> serverPresets) {
    if (serverPresets.isNotEmpty) {
      presets.assignAll(serverPresets);
    }
  }

  void applyRemotePreference(Map<String, dynamic>? raw) {
    if (raw == null || raw.isEmpty) return;
    themeMode.value = _parseMode(raw['mode']);
    final accent = (raw['accentKey'] ?? selectedAccentKey.value).toString();
    selectedAccentKey.value =
        ThemeAccentPreset.resolve(accent, catalog: presets).key;
    final scale = double.tryParse('${raw['fontScale'] ?? 1.0}') ?? 1.0;
    fontScalePreference.value = scale.clamp(0.95, 1.15);
    useTrueBlackAmoled.value = raw['trueBlackAmoled'] == true;
    try {
      GetStorage().write(storageKey, toPreferencePayload());
    } catch (_) {}
    Get.changeThemeMode(themeMode.value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (themeMode.value == mode) return;
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    await _saveLocalAndSync();
  }

  Future<void> cycleThemeMode() async {
    final next = switch (themeMode.value) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await setThemeMode(next);
  }

  Future<void> setAccentKey(String key) async {
    final resolved = ThemeAccentPreset.resolve(key, catalog: presets).key;
    if (selectedAccentKey.value == resolved) return;
    selectedAccentKey.value = resolved;
    await _saveLocalAndSync();
  }

  Future<void> setFontScale(double scale) async {
    final clamped = scale.clamp(0.95, 1.15);
    if ((fontScalePreference.value - clamped).abs() < 0.001) return;
    fontScalePreference.value = clamped;
    await _saveLocalAndSync();
  }

  Future<void> setTrueBlackAmoled(bool value) async {
    if (useTrueBlackAmoled.value == value) return;
    useTrueBlackAmoled.value = value;
    await _saveLocalAndSync();
  }

  Future<void> resetToDefault() async {
    themeMode.value = ThemeMode.system;
    selectedAccentKey.value = ThemeAccentPreset.emerald.key;
    fontScalePreference.value = 1.0;
    useTrueBlackAmoled.value = false;
    Get.changeThemeMode(ThemeMode.system);
    await _saveLocalAndSync();
  }

  static ThemeMode _parseMode(dynamic raw) {
    switch ('${raw ?? ''}'.toLowerCase().trim()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

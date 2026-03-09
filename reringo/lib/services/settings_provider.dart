import 'package:flutter/material.dart';

import 'alarm_service.dart';

class SettingsProvider extends ChangeNotifier {
  int _defaultInterval = 5;
  int _defaultChainLength = 12;
  bool _use24HourFormat = false;

  int get defaultInterval => _defaultInterval;
  int get defaultChainLength => _defaultChainLength;
  bool get use24HourFormat => _use24HourFormat;

  Future<void> load() async {
    final settings = await AlarmService.loadSettings();
    _defaultInterval = settings['defaultInterval'] as int? ?? 5;
    _defaultChainLength = settings['defaultChainLength'] as int? ?? 12;
    _use24HourFormat = settings['use24HourFormat'] as bool? ?? false;
    notifyListeners();
  }

  Future<void> setDefaultInterval(int value) async {
    _defaultInterval = value.clamp(1, 60);
    await _persist();
  }

  Future<void> setDefaultChainLength(int value) async {
    _defaultChainLength = value.clamp(3, 20);
    await _persist();
  }

  Future<void> setUse24HourFormat(bool value) async {
    _use24HourFormat = value;
    await _persist();
  }

  Future<void> _persist() async {
    await AlarmService.saveSettings({
      'defaultInterval': _defaultInterval,
      'defaultChainLength': _defaultChainLength,
      'use24HourFormat': _use24HourFormat,
    });
    notifyListeners();
  }
}

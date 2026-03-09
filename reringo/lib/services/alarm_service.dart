import 'dart:convert';

import 'package:alarm/alarm.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/alarm_model.dart';

class AlarmService {
  static const _storageKey = 'rering_alarms';
  static const _settingsKey = 'rering_settings';
  static const _uuid = Uuid();

  // --- Persistence ---

  static Future<List<AlarmModel>> loadAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    return raw.map((s) => AlarmModel.fromJsonString(s)).toList();
  }

  static Future<void> saveAlarms(List<AlarmModel> alarms) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = alarms.map((a) => a.toJsonString()).toList();
    await prefs.setStringList(_storageKey, raw);
  }

  static Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) {
      return {
        'defaultInterval': 5,
        'defaultChainLength': 12,
        'use24HourFormat': false,
      };
    }
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  // --- ID generation ---

  static String generateId() => _uuid.v4();

  /// Generates a stable int ID from a UUID string and a chain index.
  /// Uses lower 30 bits of hashCode combined with index to stay within
  /// a safe positive int range.
  static int chainAlarmId(String baseId, int index) {
    final hash = baseId.hashCode.abs() % 0x3FFFFFFF; // 30-bit positive
    return hash + index;
  }

  // --- Scheduling ---

  static Future<AlarmModel> scheduleAlarmChain(AlarmModel alarm) async {
    await cancelAlarmChain(alarm);

    final baseTime = alarm.nextOccurrence();
    final ids = <int>[];

    for (var i = 0; i < alarm.chainLength; i++) {
      final triggerTime = baseTime.add(
        Duration(minutes: alarm.intervalMinutes * i),
      );

      // Skip past times
      if (triggerTime.isBefore(DateTime.now())) continue;

      final alarmId = chainAlarmId(alarm.id, i);
      ids.add(alarmId);

      final settings = AlarmSettings(
        id: alarmId,
        dateTime: triggerTime,
        assetAudioPath: null, // uses device default alarm sound
        loopAudio: true,
        vibrate: true,
        warningNotificationOnKill: true,
        androidFullScreenIntent: true,
        volumeSettings: VolumeSettings.fade(
          volume: 0.8,
          fadeDuration: const Duration(seconds: 3),
        ),
        notificationSettings: NotificationSettings(
          title: alarm.label.isEmpty ? 'ReRing Alarm' : alarm.label,
          body: i == 0
              ? 'Time to wake up!'
              : 'Re-ring $i of ${alarm.chainLength - 1}',
          stopButton: 'Dismiss',
        ),
      );

      await Alarm.set(alarmSettings: settings);
    }

    return alarm.copyWith(scheduledIds: ids);
  }

  static Future<void> cancelAlarmChain(AlarmModel alarm) async {
    for (final id in alarm.scheduledIds) {
      await Alarm.stop(id);
    }
  }

  /// Cancel remaining alarms in the chain that haven't fired yet.
  static Future<void> cancelRemainingChain(AlarmModel alarm, int firedId) async {
    for (final id in alarm.scheduledIds) {
      if (id != firedId) {
        await Alarm.stop(id);
      }
    }
  }

  /// Called on dismiss: cancel chain, and if repeating, reschedule for next day.
  static Future<AlarmModel> onDismiss(AlarmModel alarm) async {
    await cancelAlarmChain(alarm);

    if (alarm.repeatDays.isNotEmpty && alarm.isEnabled) {
      return await scheduleAlarmChain(alarm);
    }

    return alarm.copyWith(scheduledIds: [], isEnabled: false);
  }

  /// Re-schedule all enabled alarms (called on app boot / device reboot).
  static Future<List<AlarmModel>> rescheduleAll(List<AlarmModel> alarms) async {
    final updated = <AlarmModel>[];
    for (final alarm in alarms) {
      if (alarm.isEnabled) {
        updated.add(await scheduleAlarmChain(alarm));
      } else {
        updated.add(alarm);
      }
    }
    return updated;
  }
}

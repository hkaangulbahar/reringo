import 'package:flutter/material.dart';

import '../models/alarm_model.dart';
import 'alarm_service.dart';

class AlarmProvider extends ChangeNotifier {
  List<AlarmModel> _alarms = [];
  bool _isLoading = true;

  List<AlarmModel> get alarms => List.unmodifiable(_alarms);
  bool get isLoading => _isLoading;

  Future<void> loadAlarms() async {
    _isLoading = true;
    notifyListeners();

    _alarms = await AlarmService.loadAlarms();
    _alarms = await AlarmService.rescheduleAll(_alarms);
    await AlarmService.saveAlarms(_alarms);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    final scheduled = await AlarmService.scheduleAlarmChain(alarm);
    _alarms.add(scheduled);
    await AlarmService.saveAlarms(_alarms);
    notifyListeners();
  }

  Future<void> updateAlarm(AlarmModel alarm) async {
    final index = _alarms.indexWhere((a) => a.id == alarm.id);
    if (index == -1) return;

    await AlarmService.cancelAlarmChain(_alarms[index]);

    if (alarm.isEnabled) {
      final scheduled = await AlarmService.scheduleAlarmChain(alarm);
      _alarms[index] = scheduled;
    } else {
      _alarms[index] = alarm.copyWith(scheduledIds: []);
    }

    await AlarmService.saveAlarms(_alarms);
    notifyListeners();
  }

  Future<void> toggleAlarm(String id) async {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final alarm = _alarms[index];
    final toggled = alarm.copyWith(isEnabled: !alarm.isEnabled);

    if (toggled.isEnabled) {
      _alarms[index] = await AlarmService.scheduleAlarmChain(toggled);
    } else {
      await AlarmService.cancelAlarmChain(alarm);
      _alarms[index] = toggled.copyWith(scheduledIds: []);
    }

    await AlarmService.saveAlarms(_alarms);
    notifyListeners();
  }

  Future<void> deleteAlarm(String id) async {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index == -1) return;

    await AlarmService.cancelAlarmChain(_alarms[index]);
    _alarms.removeAt(index);
    await AlarmService.saveAlarms(_alarms);
    notifyListeners();
  }

  Future<void> dismissAlarm(String id) async {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index == -1) return;

    _alarms[index] = await AlarmService.onDismiss(_alarms[index]);
    await AlarmService.saveAlarms(_alarms);
    notifyListeners();
  }

  AlarmModel? findByScheduledId(int scheduledId) {
    for (final alarm in _alarms) {
      if (alarm.scheduledIds.contains(scheduledId)) {
        return alarm;
      }
    }
    return null;
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';

class AlarmModel {
  final String id;
  final TimeOfDay time;
  final int intervalMinutes;
  final int chainLength;
  final String label;
  final bool isEnabled;
  final List<int> repeatDays; // 0=Mon ... 6=Sun, empty = one-time
  final List<int> scheduledIds;

  const AlarmModel({
    required this.id,
    required this.time,
    this.intervalMinutes = 5,
    this.chainLength = 12,
    this.label = '',
    this.isEnabled = true,
    this.repeatDays = const [],
    this.scheduledIds = const [],
  });

  AlarmModel copyWith({
    String? id,
    TimeOfDay? time,
    int? intervalMinutes,
    int? chainLength,
    String? label,
    bool? isEnabled,
    List<int>? repeatDays,
    List<int>? scheduledIds,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      time: time ?? this.time,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      chainLength: chainLength ?? this.chainLength,
      label: label ?? this.label,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      scheduledIds: scheduledIds ?? this.scheduledIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hour': time.hour,
      'minute': time.minute,
      'intervalMinutes': intervalMinutes,
      'chainLength': chainLength,
      'label': label,
      'isEnabled': isEnabled,
      'repeatDays': repeatDays,
      'scheduledIds': scheduledIds,
    };
  }

  factory AlarmModel.fromJson(Map<String, dynamic> json) {
    return AlarmModel(
      id: json['id'] as String,
      time: TimeOfDay(
        hour: json['hour'] as int,
        minute: json['minute'] as int,
      ),
      intervalMinutes: json['intervalMinutes'] as int,
      chainLength: json['chainLength'] as int,
      label: json['label'] as String? ?? '',
      isEnabled: json['isEnabled'] as bool? ?? true,
      repeatDays: List<int>.from(json['repeatDays'] as List? ?? []),
      scheduledIds: List<int>.from(json['scheduledIds'] as List? ?? []),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory AlarmModel.fromJsonString(String source) =>
      AlarmModel.fromJson(jsonDecode(source) as Map<String, dynamic>);

  /// Next DateTime this alarm should fire, based on current time.
  DateTime nextOccurrence() {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, time.hour, time.minute);

    if (repeatDays.isEmpty) {
      if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
        next = next.add(const Duration(days: 1));
      }
      return next;
    }

    // Find the next matching day (repeatDays: 0=Mon .. 6=Sun)
    for (var i = 0; i < 7; i++) {
      final candidate = next.add(Duration(days: i));
      final weekdayIndex = candidate.weekday - 1; // DateTime: 1=Mon .. 7=Sun → 0=Mon .. 6=Sun
      if (repeatDays.contains(weekdayIndex)) {
        if (i == 0 && candidate.isBefore(now)) continue;
        return candidate;
      }
    }

    return next.add(const Duration(days: 1));
  }
}

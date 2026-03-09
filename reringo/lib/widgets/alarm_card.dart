import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/alarm_model.dart';
import '../services/alarm_provider.dart';
import '../services/settings_provider.dart';

class AlarmCard extends StatelessWidget {
  final AlarmModel alarm;
  final VoidCallback onTap;

  const AlarmCard({
    super.key,
    required this.alarm,
    required this.onTap,
  });

  String _formatTime(TimeOfDay time, bool use24h) {
    if (use24h) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $period';
  }

  String _formatDays(List<int> days) {
    if (days.isEmpty) return 'One-time';
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final sorted = List<int>.from(days)..sort();
    return sorted.map((d) => dayLabels[d]).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final use24h = context.watch<SettingsProvider>().use24HourFormat;
    final provider = context.read<AlarmProvider>();

    return Dismissible(
      key: Key(alarm.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade800,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => provider.deleteAlarm(alarm.id),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatTime(alarm.time, use24h),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: alarm.isEnabled
                              ? Colors.white
                              : Colors.white38,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Re-rings every ${alarm.intervalMinutes} min',
                        style: TextStyle(
                          fontSize: 14,
                          color: alarm.isEnabled
                              ? const Color(0xFFFFB300)
                              : Colors.white24,
                        ),
                      ),
                      if (alarm.label.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          alarm.label,
                          style: TextStyle(
                            fontSize: 13,
                            color: alarm.isEnabled
                                ? Colors.white70
                                : Colors.white24,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        _formatDays(alarm.repeatDays),
                        style: TextStyle(
                          fontSize: 12,
                          color: alarm.isEnabled
                              ? Colors.white54
                              : Colors.white24,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: alarm.isEnabled,
                  onChanged: (_) => provider.toggleAlarm(alarm.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

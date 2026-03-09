import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/alarm_model.dart';
import '../services/alarm_provider.dart';

class RingingScreen extends StatefulWidget {
  final AlarmModel alarm;
  final int firedAlarmId;

  const RingingScreen({
    super.key,
    required this.alarm,
    required this.firedAlarmId,
  });

  @override
  State<RingingScreen> createState() => _RingingScreenState();
}

class _RingingScreenState extends State<RingingScreen> {
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();
    // Auto-dismiss after 60 seconds of no interaction
    _autoDismissTimer = Timer(const Duration(seconds: 60), () {
      _snooze();
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  Future<void> _dismiss() async {
    _autoDismissTimer?.cancel();
    await Alarm.stop(widget.firedAlarmId);
    if (!mounted) return;
    await context.read<AlarmProvider>().dismissAlarm(widget.alarm.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _snooze() async {
    _autoDismissTimer?.cancel();
    // Stop the current ringing; the next alarm in the chain fires automatically
    await Alarm.stop(widget.firedAlarmId);
    if (mounted) Navigator.of(context).pop();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A1A),
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // Alarm icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300).withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.alarm,
                  size: 56,
                  color: Color(0xFFFFB300),
                ),
              ),

              const SizedBox(height: 32),

              // Time
              Text(
                _formatTime(widget.alarm.time),
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 12),

              // Label
              if (widget.alarm.label.isNotEmpty)
                Text(
                  widget.alarm.label,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white70,
                  ),
                ),

              const SizedBox(height: 8),

              Text(
                'Re-rings every ${widget.alarm.intervalMinutes} min',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFFFFB300),
                ),
              ),

              const Spacer(flex: 3),

              // Dismiss button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _dismiss,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFB300),
                      foregroundColor: const Color(0xFF121212),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: const Text('DISMISS'),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Snooze button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: OutlinedButton(
                    onPressed: _snooze,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      foregroundColor: Colors.white70,
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    child: const Text('SNOOZE'),
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

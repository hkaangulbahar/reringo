import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/alarm_provider.dart';
import '../services/settings_provider.dart';
import '../utils/notification_helper.dart';
import '../widgets/alarm_card.dart';
import 'ringing_screen.dart';
import 'set_alarm_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StreamSubscription? _ringSub;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final settingsProvider = context.read<SettingsProvider>();
    final alarmProvider = context.read<AlarmProvider>();

    await settingsProvider.load();
    await alarmProvider.loadAlarms();

    final granted = await NotificationHelper.requestPermission();
    if (!granted && mounted) {
      setState(() => _permissionDenied = true);
    }

    _ringSub = Alarm.ringing.listen((alarmSet) {
      if (!mounted) return;
      for (final ringing in alarmSet.alarms) {
        final alarm = alarmProvider.findByScheduledId(ringing.id);
        if (alarm != null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RingingScreen(
                alarm: alarm,
                firedAlarmId: ringing.id,
              ),
            ),
          );
          break;
        }
      }
    });
  }

  @override
  void dispose() {
    _ringSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlarmProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ReRing',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Color(0xFFFFB300),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_permissionDenied)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              decoration: BoxDecoration(
                color: Colors.red.shade900.withAlpha(180),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.white),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Notification permission denied. '
                      'ReRing needs notifications to work. '
                      'Please enable them in Settings.',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.alarms.isEmpty
                    ? _buildEmptyState()
                    : _buildAlarmList(provider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SetAlarmScreen()),
        ),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alarm_off, size: 72, color: Colors.white24),
          SizedBox(height: 16),
          Text(
            'No alarms yet',
            style: TextStyle(fontSize: 20, color: Colors.white38),
          ),
          SizedBox(height: 8),
          Text(
            'Tap + to create your first alarm',
            style: TextStyle(fontSize: 14, color: Colors.white24),
          ),
        ],
      ),
    );
  }

  Widget _buildAlarmList(AlarmProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: provider.alarms.length,
      itemBuilder: (context, index) {
        final alarm = provider.alarms[index];
        return AlarmCard(
          alarm: alarm,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SetAlarmScreen(existingAlarm: alarm),
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/alarm_model.dart';
import '../services/alarm_provider.dart';
import '../services/alarm_service.dart';
import '../services/settings_provider.dart';
import '../widgets/interval_slider.dart';

class SetAlarmScreen extends StatefulWidget {
  final AlarmModel? existingAlarm;

  const SetAlarmScreen({super.key, this.existingAlarm});

  @override
  State<SetAlarmScreen> createState() => _SetAlarmScreenState();
}

class _SetAlarmScreenState extends State<SetAlarmScreen> {
  late TimeOfDay _selectedTime;
  late int _interval;
  late int _chainLength;
  late TextEditingController _labelController;
  late List<int> _repeatDays;

  bool get isEditing => widget.existingAlarm != null;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();

    if (isEditing) {
      final alarm = widget.existingAlarm!;
      _selectedTime = alarm.time;
      _interval = alarm.intervalMinutes;
      _chainLength = alarm.chainLength;
      _labelController = TextEditingController(text: alarm.label);
      _repeatDays = List<int>.from(alarm.repeatDays);
    } else {
      _selectedTime = TimeOfDay.now();
      _interval = settings.defaultInterval;
      _chainLength = settings.defaultChainLength;
      _labelController = TextEditingController();
      _repeatDays = [];
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final use24h = context.read<SettingsProvider>().use24HourFormat;
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: use24h,
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              timePickerTheme: TimePickerThemeData(
                backgroundColor: const Color(0xFF1E1E1E),
                dialHandColor: const Color(0xFFFFB300),
                hourMinuteColor: const Color(0xFF2A2A2A),
                dayPeriodColor: const Color(0xFF2A2A2A),
              ),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _toggleDay(int day) {
    setState(() {
      if (_repeatDays.contains(day)) {
        _repeatDays.remove(day);
      } else {
        _repeatDays.add(day);
      }
    });
  }

  Future<void> _save() async {
    final provider = context.read<AlarmProvider>();

    final alarm = AlarmModel(
      id: isEditing ? widget.existingAlarm!.id : AlarmService.generateId(),
      time: _selectedTime,
      intervalMinutes: _interval,
      chainLength: _chainLength,
      label: _labelController.text.trim(),
      isEnabled: true,
      repeatDays: _repeatDays,
    );

    if (isEditing) {
      await provider.updateAlarm(alarm);
    } else {
      await provider.addAlarm(alarm);
    }

    if (mounted) Navigator.of(context).pop();
  }

  String _formatTime(TimeOfDay time, bool use24h) {
    if (use24h) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final use24h = context.watch<SettingsProvider>().use24HourFormat;
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Alarm' : 'New Alarm'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time picker
            Center(
              child: GestureDetector(
                onTap: _pickTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFFB300).withAlpha(60),
                    ),
                  ),
                  child: Text(
                    _formatTime(_selectedTime, use24h),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Tap to change time',
                style: TextStyle(fontSize: 12, color: Colors.white38),
              ),
            ),

            const SizedBox(height: 32),

            // Interval slider
            IntervalSlider(
              value: _interval,
              onChanged: (v) => setState(() => _interval = v),
            ),

            const SizedBox(height: 24),

            // Chain length
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Number of re-rings',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB300).withAlpha(40),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$_chainLength',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFB300),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: const Color(0xFFFFB300),
                inactiveTrackColor: Colors.white12,
                thumbColor: const Color(0xFFFFB300),
                overlayColor: const Color(0xFFFFB300).withAlpha(40),
              ),
              child: Slider(
                min: 3,
                max: 20,
                divisions: 17,
                value: _chainLength.toDouble(),
                onChanged: (v) => setState(() => _chainLength = v.round()),
              ),
            ),

            const SizedBox(height: 24),

            // Label
            TextField(
              controller: _labelController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Label (optional)',
                labelStyle: const TextStyle(color: Colors.white54),
                hintText: 'e.g. Morning, Gym',
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFFFB300)),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Repeat days
            const Text(
              'Repeat on days',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final selected = _repeatDays.contains(i);
                return GestureDetector(
                  onTap: () => _toggleDay(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFFFB300)
                          : const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFFFFB300)
                            : Colors.white24,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      dayLabels[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? const Color(0xFF121212)
                            : Colors.white54,
                      ),
                    ),
                  ),
                );
              }),
            ),
            if (_repeatDays.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'No days selected — alarm is one-time',
                  style: TextStyle(fontSize: 12, color: Colors.white38),
                ),
              ),

            const SizedBox(height: 40),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFB300),
                  foregroundColor: const Color(0xFF121212),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: Text(isEditing ? 'Update Alarm' : 'Save Alarm'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

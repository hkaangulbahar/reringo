import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Default interval
          _SectionHeader(title: 'Default Interval'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'New alarm interval',
                  style: TextStyle(fontSize: 15),
                ),
                Text(
                  '${settings.defaultInterval} min',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFB300),
                  ),
                ),
              ],
            ),
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: const Color(0xFFFFB300),
              inactiveTrackColor: Colors.white12,
              thumbColor: const Color(0xFFFFB300),
              overlayColor: const Color(0xFFFFB300).withAlpha(40),
            ),
            child: Slider(
              min: 1,
              max: 60,
              divisions: 59,
              value: settings.defaultInterval.toDouble(),
              onChanged: (v) => settings.setDefaultInterval(v.round()),
            ),
          ),

          const Divider(height: 32, indent: 20, endIndent: 20),

          // Default chain length
          _SectionHeader(title: 'Default Chain Length'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Number of re-rings',
                  style: TextStyle(fontSize: 15),
                ),
                Text(
                  '${settings.defaultChainLength}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFB300),
                  ),
                ),
              ],
            ),
          ),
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
              value: settings.defaultChainLength.toDouble(),
              onChanged: (v) => settings.setDefaultChainLength(v.round()),
            ),
          ),

          const Divider(height: 32, indent: 20, endIndent: 20),

          // 24-hour mode
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: const Text('24-hour format'),
            subtitle: const Text(
              'Display times in 24-hour format',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            value: settings.use24HourFormat,
            onChanged: (v) => settings.setUse24HourFormat(v),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white38,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

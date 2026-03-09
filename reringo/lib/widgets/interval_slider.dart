import 'package:flutter/material.dart';

class IntervalSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const IntervalSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Re-ring interval',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB300).withAlpha(40),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$value min',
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
            min: 1,
            max: 60,
            divisions: 59,
            value: value.toDouble(),
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1 min', style: TextStyle(fontSize: 11, color: Colors.white38)),
              Text('60 min', style: TextStyle(fontSize: 11, color: Colors.white38)),
            ],
          ),
        ),
      ],
    );
  }
}

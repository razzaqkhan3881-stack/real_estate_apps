import 'package:flutter/material.dart';

class BarChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const BarChartWidget({super.key, this.data = const []});

  @override
  Widget build(BuildContext context) {
    final List<int> values;
    final List<String> labels;

    if (data.isEmpty) {
      values = [80, 110, 60, 130, 95, 140, 160];
      labels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    } else {
      values = data.map((e) => (e['count'] ?? 0) as int).toList();
      labels = data.map((e) {
        final parts = e['month'].toString().split('-');
        if (parts.length == 2) {
          final month = int.tryParse(parts[1]) ?? 0;
          const monthNames = [
            '',
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec'
          ];
          return month >= 1 && month <= 12
              ? monthNames[month]
              : e['month'].toString();
        }
        return e['month'].toString();
      }).toList();
    }

    final maxValue =
        values.isEmpty ? 1 : values.reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 180,
      child: values.isEmpty
          ? const Center(
              child: Text('No view data yet',
                  style: TextStyle(color: Colors.grey)),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(values.length, (index) {
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${values[index]}',
                        style: const TextStyle(fontSize: 9, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor:
                                maxValue > 0 ? values[index] / maxValue : 0,
                            child: Container(
                              width: 20,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(labels[index], style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                );
              }),
            ),
    );
  }
}

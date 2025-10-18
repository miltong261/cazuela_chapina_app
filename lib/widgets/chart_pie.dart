import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ChartPie extends StatelessWidget {
  final String title;
  final Map<String, double> data;

  const ChartPie({super.key, required this.title, required this.data});

  @override
  Widget build(BuildContext context) {
    final colors = [Colors.red, Colors.yellow];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: PieChart(
                PieChartData(
                  sections: List.generate(data.length, (i) {
                    final key = data.keys.elementAt(i);
                    final value = data[key]!;
                    final total = data.values.reduce((a, b) => a + b);
                    final percent = (value / total * 100).toStringAsFixed(1);
                    return PieChartSectionData(
                      color: colors[i % colors.length],
                      value: value,
                      title: "$key\n$percent%",
                      radius: 60,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

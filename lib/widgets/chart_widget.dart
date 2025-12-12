import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ChartWidget extends StatelessWidget {
  final double income;
  final double expense;

  const ChartWidget({super.key, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    final total = income + expense;
    final incomePercent = total == 0 ? 0.0 : income / total;
    final expensePercent = total == 0 ? 0.0 : expense / total;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: PieChart(
          PieChartData(
            sections: [
              PieChartSectionData(
                value: incomePercent,
                title: 'Pemasukan',
                titleStyle: const TextStyle(fontSize: 12),
                radius: 60,
                showTitle: true,
                color: Colors.green,      // 💚 Warna Pemasukan
              ),
              PieChartSectionData(
                value: expensePercent,
                title: 'Pengeluaran',
                titleStyle: const TextStyle(fontSize: 12),
                radius: 60,
                showTitle: true,
                color: Colors.red,        // ❤️ Warna Pengeluaran
              ),
            ],
            sectionsSpace: 2,
            centerSpaceRadius: 30,
          ),
        ),
      ),
    );
  }
}

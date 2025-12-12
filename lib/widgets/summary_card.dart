import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final double income;
  final double expense;
  final bool showBalance;

  const SummaryCard({
    super.key,
    required this.income,
    required this.expense,
    this.showBalance = true, // default true biar tidak error
  });

  @override
  Widget build(BuildContext context) {
    final balance = income - expense;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saldo Bulan Ini', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 8),

                // tampilkan hanya kalau showBalance = true
                if (showBalance)
                  Text(
                    'Rp ${balance.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
              ],
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Pemasukan: Rp ${income.toStringAsFixed(0)}'),
                const SizedBox(height: 6),
                Text('Pengeluaran: Rp ${expense.toStringAsFixed(0)}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

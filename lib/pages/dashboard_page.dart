import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/transaction_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/chart_widget.dart';

import 'add_transaction_page.dart';
import 'categories_page.dart';
import 'report_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String rupiah(num n) {
    return NumberFormat.currency(
      locale: 'id',
      decimalDigits: 0,
      symbol: 'Rp ',
    ).format(n);
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TransactionProvider>(context);

    final selectedMonth = DateTime(
      DateTime.now().year,
      prov.selectedMonth,
    );

    final income = prov.totalIncome(month: prov.selectedMonth);
    final expense = prov.totalExpense(month: prov.selectedMonth);

    // hanya transaksi bulan ini
    final recent = prov.transactions
        .where((t) => prov.isSameMonth(t.date, selectedMonth))
        .toList()
        .take(6)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('berUang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoriesPage()),
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async =>
            prov.loadTransactions(month: prov.selectedMonth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SummaryCard(
                income: income,
                expense: expense,
                showBalance: true,
              ),

              const SizedBox(height: 20),
              SizedBox(
                height: 240,
                child: ChartWidget(
                  income: income,
                  expense: expense,
                ),
              ),

              const SizedBox(height: 20),
              const Text(
                "Transaksi Terbaru",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              if (recent.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text("Belum ada transaksi bulan ini"),
                  ),
                ),

              ...recent.map((t) {
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: t.isIncome ? Colors.green : Colors.red,
                      child: Text(
                        t.isIncome ? "+" : "-",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      "${t.categoryId} — ${rupiah(t.amount)}",
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      DateFormat("dd MMM yyyy").format(t.date),
                    ),
                    trailing: Text(
                      t.note.isEmpty ? "-" : t.note,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionPage()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

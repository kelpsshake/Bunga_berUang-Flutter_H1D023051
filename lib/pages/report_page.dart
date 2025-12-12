import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  DateTime selectedMonth = DateTime.now();
  String filterType = "all"; // all / income / expense

  String rupiah(num n) {
    return NumberFormat.currency(
      locale: 'id',
      decimalDigits: 0,
      symbol: 'Rp ',
    ).format(n);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false)
          .loadTransactions(month: selectedMonth.month);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TransactionProvider>(context);

    final income = prov.totalIncome(month: selectedMonth.month);
    final expense = prov.totalExpense(month: selectedMonth.month);

    final filtered = prov.transactions.where((t) {
      if (!prov.isSameMonth(t.date, selectedMonth)) return false;
      if (filterType == 'income') return t.isIncome == true;
      if (filterType == 'expense') return t.isIncome == false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Laporan Bulanan")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // =================== PICK BULAN ===================
            ListTile(
              title: const Text("Bulan"),
              subtitle: Text(DateFormat('MMMM yyyy').format(selectedMonth)),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_month),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedMonth,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => selectedMonth = picked);
                    prov.loadTransactions(month: picked.month);
                  }
                },
              ),
            ),

            const SizedBox(height: 10),

            // =================== DROPDOWN ===================
            DropdownButtonFormField(
              value: filterType,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Tampilkan",
              ),
              items: const [
                DropdownMenuItem(value: "all", child: Text("Semua")),
                DropdownMenuItem(value: "income", child: Text("Pemasukan")),
                DropdownMenuItem(value: "expense", child: Text("Pengeluaran")),
              ],
              onChanged: (v) => setState(() => filterType = v!),
            ),

            const SizedBox(height: 20),

            // =================== CARD SUMMARY ===================
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text("Pemasukan"),
                            Text(
                              rupiah(income),
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text("Pengeluaran"),
                            Text(
                              rupiah(expense),
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text("Saldo"),
                            Text(
                              rupiah(income - expense),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // =================== MINI CHART ===================
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              const Text("Pemasukan"),
                              const SizedBox(height: 5),
                              Container(
                                height: 15,
                                width: double.infinity,
                                color: Colors.green,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            children: [
                              const Text("Pengeluaran"),
                              const SizedBox(height: 5),
                              Container(
                                height: 15,
                                width: double.infinity,
                                color: Colors.red,
                              ),
                            ],
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),
            const Text(
              "Daftar Transaksi",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // =================== LIST ===================
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text("Belum ada transaksi"))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final t = filtered[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                t.isIncome ? Colors.green : Colors.red,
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
                            DateFormat('dd MMM yyyy').format(t.date),
                          ),
                          trailing: Text(t.note),
                        );
                      },
                    ),
            )
          ],
        ),
      ),
    );
  }
}

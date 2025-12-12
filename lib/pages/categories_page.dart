import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/category_model.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final _nameCtrl = TextEditingController();
  bool _isIncome = false;

  String? _selectedType; // Income / Expense

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TransactionProvider>(context);
    final income = prov.incomeCategories;
    final expense = prov.expenseCategories;

    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                /// NAMA KATEGORI
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama kategori'),
                  ),
                ),
                const SizedBox(width: 8),

                /// DROPDOWN JENIS TRANSAKSI
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jenis Transaksi',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),

                    DropdownButton<String>(
                      value: _selectedType,
                      hint: const Text("Pilih"),
                      items: const [
                        DropdownMenuItem(
                          value: "Income",
                          child: Text("Income"),
                        ),
                        DropdownMenuItem(
                          value: "Expense",
                          child: Text("Expense"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value;
                          _isIncome = value == "Income";
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(width: 8),

                /// ELEVATED BUTTON
                ElevatedButton(
                  onPressed: () async {
                    if (_nameCtrl.text.trim().isEmpty) return;
                    if (_selectedType == null) return;

                    final id = UniqueKey().toString();

                    await prov.addCategory(
                      CategoryModel(
                        id: id,
                        name: _nameCtrl.text.trim(),
                        isIncome: _isIncome,
                      ),
                    );

                    _nameCtrl.clear();
                    setState(() => _selectedType = null);
                  },
                  child: const Text('Tambah'),
                )
              ],
            ),

            const SizedBox(height: 16),

            /// INCOME LIST
            const Text('Income Categories', style: TextStyle(fontWeight: FontWeight.bold)),
            ...income.map((c) => ListTile(
                  title: Text(c.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => prov.removeCategory(c.id),
                  ),
                )),

            const SizedBox(height: 8),

            /// EXPENSE LIST
            const Text('Expense Categories', style: TextStyle(fontWeight: FontWeight.bold)),
            ...expense.map((c) => ListTile(
                  title: Text(c.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => prov.removeCategory(c.id),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

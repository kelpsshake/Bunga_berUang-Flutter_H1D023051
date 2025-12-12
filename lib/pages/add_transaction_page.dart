import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isIncome = false;
  String _amountText = '';
  String? _categoryId;
  DateTime _date = DateTime.now();
  String _note = '';

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TransactionProvider>(context);
    final categories = _isIncome ? prov.incomeCategories : prov.expenseCategories;

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SwitchListTile(
                title: Text(_isIncome ? 'Income' : 'Expense'),
                value: _isIncome,
                onChanged: (v) => setState(() {
                  _isIncome = v;
                  _categoryId = null;
                }),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'Masukkan nominal' : null,
                onSaved: (v) => _amountText = v ?? '',
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _categoryId,
                hint: const Text('Pilih Kategori'),
                items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Pilih kategori' : null,
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal'),
                subtitle: Text(DateFormat('yyyy-MM-dd').format(_date)),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                ),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
                onSaved: (v) => _note = v ?? '',
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    _formKey.currentState!.save();

                    final raw = _amountText.replaceAll(',', '').trim();
                    final amount = double.tryParse(raw) ?? 0.0;

                    final tx = TransactionModel(
                      amount: amount,
                      categoryId: _categoryId!,
                      date: _date,
                      note: _note,
                      isIncome: _isIncome,
                    );

                    await prov.addTransaction(tx);
                    if (mounted) Navigator.pop(context);
                  },
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

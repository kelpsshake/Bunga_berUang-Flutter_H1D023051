import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'pages/dashboard_page.dart';
import 'providers/transaction_provider.dart';
import 'services/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBService.instance.initDB();
  runApp(const BerUangApp());
}

class BerUangApp extends StatelessWidget {
  const BerUangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TransactionProvider()..loadTransactions(),
      child: MaterialApp(
        title: 'berUang',
        theme: AppTheme.lightTheme,
        home: const DashboardPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

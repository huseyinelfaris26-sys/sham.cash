import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'balance_api.dart';

void main() {
  runApp(const ShamCashApp());
}

class ShamCashApp extends StatelessWidget {
  const ShamCashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SHAM.CASH',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D47A1)),
        useMaterial3: true,
      ),
      home: const BalancePage(),
    );
  }
}

class BalancePage extends StatefulWidget {
  const BalancePage({
    super.key,
    this.loadBalance = fetchDemoBalance,
  });

  final Future<DemoBalance> Function() loadBalance;

  @override
  State<BalancePage> createState() => _BalancePageState();
}

class _BalancePageState extends State<BalancePage> {
  late Future<DemoBalance> _balance;

  @override
  void initState() {
    super.initState();
    _balance = widget.loadBalance();
  }

  void _retry() {
    setState(() {
      _balance = widget.loadBalance();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('SHAM.CASH')),
        body: Center(
          child: FutureBuilder<DemoBalance>(
            future: _balance,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }

              if (snapshot.hasError) {
                return _ErrorPanel(
                  message: 'تعذر تحميل بيانات الرصيد التجريبي',
                  onRetry: _retry,
                );
              }

              final balance = snapshot.data!;
              final amount = NumberFormat.currency(
                name: balance.currency,
                locale: 'en_US',
                symbol: '${balance.currency} ',
                decimalDigits: 2,
              ).format(balance.amountMinor / 100);

              return Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'رصيد تجريبي',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        amount,
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'هذه بيانات للعرض والاختبار فقط وليست أموالاً حقيقية.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh),
                        label: const Text('تحديث'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}

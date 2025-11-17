import 'package:flutter/material.dart';
import '../services/db_helper.dart';
import '../models/sale.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  List<Sale> sales = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await DBHelper.instance.getAllSales();
    setState(() => sales = list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales History'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: sales.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(child: Text('No sales yet.')),
                  )
                ],
              )
            : ListView.builder(
                itemCount: sales.length,
                itemBuilder: (context, i) {
                  final s = sales[i];
                  return ListTile(
                    title: Text('${s.productName} • ${s.quantitySold} pcs'),
                    subtitle: Text(s.date),
                    trailing: Text('GHS ${s.total.toStringAsFixed(2)}'),
                  );
                },
              ),
      ),
    );
  }
}

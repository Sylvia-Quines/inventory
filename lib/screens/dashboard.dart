import 'package:flutter/material.dart';
import '../services/db_helper.dart';
import 'product_list.dart';
import 'sales_history.dart';
import 'add_product.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int totalItemsInStock = 0;
  int totalItemsSold = 0;
  double totalRevenue = 0.0;
  final df = DateFormat('yyyy-MM-dd HH:mm');

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stock = await DBHelper.instance.getTotalItemsInStock();
    final sold = await DBHelper.instance.getTotalItemsSold();
    final revenue = await DBHelper.instance.getTotalRevenue();
    setState(() {
      totalItemsInStock = stock;
      totalItemsSold = sold;
      totalRevenue = revenue;
    });
  }

  void _navigateToProducts() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ProductListScreen()));
    _loadStats();
  }

  void _navigateToSales() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SalesHistoryScreen()));
    _loadStats();
  }

  void _navigateToAddProduct() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AddProductScreen()));
    _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Dashboard'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                title: const Text('Total Items In Stock'),
                trailing: Text('$totalItemsInStock'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Total Items Sold'),
                trailing: Text('$totalItemsSold'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Total Revenue'),
                trailing: Text('GHS ${totalRevenue.toStringAsFixed(2)}'),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _navigateToAddProduct,
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _navigateToProducts,
              icon: const Icon(Icons.inventory_2),
              label: const Text('View Products'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _navigateToSales,
              icon: const Icon(Icons.receipt_long),
              label: const Text('Sales History'),
            ),
            const SizedBox(height: 20),
            const Text('Last Updated:', style: TextStyle(fontSize: 12)),
            Text(df.format(DateTime.now()), style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

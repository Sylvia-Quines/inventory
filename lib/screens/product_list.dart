import 'package:flutter/material.dart';
import '../services/db_helper.dart';
import '../models/product.dart';
import 'add_product.dart';
import 'sell_product.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Product> products = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await DBHelper.instance.getAllProducts();
    setState(() => products = list);
  }

  void _goAddProduct() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AddProductScreen()));
    _load();
  }

  void _goSell(Product p) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => SellProductScreen(product: p)));
    _load();
  }

  Future<void> _delete(Product p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Delete "${p.name}" from inventory?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      await DBHelper.instance.deleteProduct(p.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(onPressed: _goAddProduct, icon: const Icon(Icons.add)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: products.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(child: Text('No products found. Tap + to add.')),
                )],
              )
            : ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, i) {
                  final p = products[i];
                  return ListTile(
                    title: Text(p.name),
                    subtitle: Text('Qty: ${p.quantity} • GHS ${p.price.toStringAsFixed(2)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.sell),
                          onPressed: p.quantity > 0 ? () => _goSell(p) : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _delete(p),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/db_helper.dart';
import '../models/sale.dart';
import 'package:intl/intl.dart';

class SellProductScreen extends StatefulWidget {
  final Product product;
  const SellProductScreen({super.key, required this.product});

  @override
  State<SellProductScreen> createState() => _SellProductScreenState();
}

class _SellProductScreenState extends State<SellProductScreen> {
  final _qtyCtrl = TextEditingController(text: '1');
  final df = DateFormat('yyyy-MM-dd HH:mm');

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  Future<void> _sell() async {
    final requested = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (requested <= 0) {
      _show('Enter a valid quantity');
      return;
    }
    final product = await DBHelper.instance.getProductById(widget.product.id!);
    if (product == null) {
      _show('Product not found');
      return;
    }
    if (requested > product.quantity) {
      _show('Not enough stock. Available: ${product.quantity}');
      return;
    }

    final total = requested * product.price;
    product.quantity = product.quantity - requested;
    await DBHelper.instance.updateProduct(product);

    final sale = Sale(
      productId: product.id!,
      productName: product.name,
      quantitySold: requested,
      total: total,
      date: df.format(DateTime.now()),
    );
    await DBHelper.instance.insertSale(sale);

    Navigator.of(context).pop();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text('Sell: ${p.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Available: ${p.quantity}'),
            const SizedBox(height: 8),
            Text('Price: GHS ${p.price.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity to sell'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _sell,
              child: const Text('Record Sale'),
            )
          ],
        ),
      ),
    );
  }
}

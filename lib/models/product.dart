class Product {
  int? id;
  String name;
  int quantity;
  double price;

  Product({
    this.id,
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory Product.fromMap(Map<String, dynamic> json) => Product(
        id: json['id'] as int?,
        name: json['name'] as String,
        quantity: json['quantity'] as int,
        price: (json['price'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'quantity': quantity,
      'price': price,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}

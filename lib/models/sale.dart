class Sale {
  int? id;
  int productId;
  String productName;
  int quantitySold;
  double total;
  String date;

  Sale({
    this.id,
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.total,
    required this.date,
  });

  factory Sale.fromMap(Map<String, dynamic> json) => Sale(
        id: json['id'] as int?,
        productId: json['productId'] as int,
        productName: json['productName'] as String,
        quantitySold: json['quantitySold'] as int,
        total: (json['total'] as num).toDouble(),
        date: json['date'] as String,
      );

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'productId': productId,
      'productName': productName,
      'quantitySold': quantitySold,
      'total': total,
      'date': date,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}

class ProductItemDb {
  int? id;
  String product;
  int count;
  String barcode;
  int scannedCount;

  ProductItemDb({
    this.id,
    required this.product,
    required this.count,
    required this.barcode,
    this.scannedCount = 0,
  });

  factory ProductItemDb.fromMap(Map<String, dynamic> json) {
    return ProductItemDb(
      id: json['id'],
      product: json['product'],
      count: json['count'],
      barcode: json['barcode'],
      scannedCount: json['scannedCount'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product': product,
      'count': count,
      'barcode': barcode,
      'scannedCount': scannedCount,
    };
  }
}

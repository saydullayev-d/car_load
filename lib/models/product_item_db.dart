class ProductItemDb {
  int? id;
  String product;
  int count;
  String barcode;
  int scannedCount;
  String invoiceNumber;

  ProductItemDb({
    this.id,
    required this.product,
    required this.count,
    required this.barcode,
    this.scannedCount = 0,
    this.invoiceNumber = ''
  });

  factory ProductItemDb.fromMap(Map<String, dynamic> json) {
    return ProductItemDb(
      id: json['id'],
      product: json['product'],
      count: json['count'],
      barcode: json['barcode'],
      scannedCount: json['scannedCount'],
      invoiceNumber: json['invoiceNumber'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product': product,
      'count': count,
      'barcode': barcode,
      'scannedCount': scannedCount,
      'invoiceNumber': invoiceNumber,
    };
  }
}

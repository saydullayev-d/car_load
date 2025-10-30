class ProductItem {
  final String product;
  final int count;
  final String barcode;

  ProductItem({
    required this.product,
    required this.count,
    required this.barcode,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      product: json['product'] ?? '',
      count: json['count'] ?? 0,
      barcode: json['barcode'] ?? '',
    );
  }


}

class ProductResponse {
  final String error;
  final List<ProductItem> data;

  ProductResponse({required this.error, required this.data});

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List? ?? [];
    return ProductResponse(
      error: json['Error'] ?? '',
      data: dataList.map((e) => ProductItem.fromJson(e)).toList(),
    );
  }
}

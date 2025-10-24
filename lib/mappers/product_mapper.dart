import '../models/product_item.dart';
import '../models/product_item_db.dart';

extension ProductItemMapper on ProductItem {
  ProductItemDb toDbModel() {
    return ProductItemDb(
      product: product,
      count: count,
      barcode: barcode,
      scannedCount: 0,
    );
  }
}

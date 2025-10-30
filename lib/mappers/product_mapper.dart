import '../models/product_item.dart';
import '../models/product_item_db.dart';

extension ProductItemMapper on ProductItem {
  ProductItemDb toDbModel(String invoiceNumber) {
    return ProductItemDb(
      product: product,
      count: count,
      barcode: barcode,
      scannedCount: 0,
      invoiceNumber: invoiceNumber,
    );
  }
}

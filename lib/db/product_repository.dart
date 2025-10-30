import 'dart:async';
import '../models/product_item_db.dart';
import '../models/product_item.dart';
import '../mappers/product_mapper.dart';
import 'db.dart';

class ProductRepository {
  final _controller = StreamController<List<ProductItemDb>>.broadcast();

  Stream<List<ProductItemDb>> watchProducts() => _controller.stream;

  Future<void> _notify() async {
    final db = await DB.instance();
    final data = await db.query('product_items');
    _controller.add(data.map((e) => ProductItemDb.fromMap(e)).toList());
  }

  Future<void> saveProducts(List<ProductItem> items, String invoiceNumber) async {
    final db = await DB.instance();

    for (var e in items) {
      if(!await exist(e.toDbModel(invoiceNumber))){
        await db.insert('product_items', e.toDbModel(invoiceNumber).toMap());
      }
    }
    await _notify();
  }

  static Future<bool> exist(ProductItemDb product) async {
    final db = await DB.instance();
    
    final result = await db.query(
        'product_items',
        where: 'product = ?',
        whereArgs: [product.product]
    );

    return result.isNotEmpty;
  }

  Future<List<ProductItemDb>> getProducts(String invoiceNumber) async {
    final db = await DB.instance();
    final data = await db.query('product_items', where: 'invoiceNumber = ?', whereArgs: [invoiceNumber]);
    return data.map((e) => ProductItemDb.fromMap(e)).toList();
  }

  Future<bool> incrementScanned(String barcode) async {
    final db = await DB.instance();
    final data = await db.query('product_items', where: 'barcode = ?', whereArgs: [barcode]);

    if (data.isNotEmpty) {
      final item = ProductItemDb.fromMap(data.first);
      item.scannedCount++;
      await db.update(
        'product_items',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
      await _notify();
      return true;
    }
    return false;
  }
}

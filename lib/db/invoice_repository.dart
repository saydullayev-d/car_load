import 'package:sqflite/sqflite.dart';
import 'db.dart';

class InvoiceRepository {
  Future<void> addInvoice(String invoiceNumber) async {
    final db = await DB.instance();
    await db.insert('invoices', {'invoiceNumber': invoiceNumber});
  }

  Future<List<Map<String, dynamic>>> getInvoices() async {
    final db = await DB.instance();
    return await db.query('invoices', orderBy: 'id DESC');
  }

  Future<void> deleteInvoice(int id) async {
    final db = await DB.instance();
    List<Map<String, Object?>> invoiceNumber = await db.query('invoices', where: 'id = ?', whereArgs: [id]);
    await db.delete('product_items', where: 'invoiceNumber = ?', whereArgs: [invoiceNumber[0]['invoiceNumber']]);
    await db.delete('invoices', where: 'id = ?', whereArgs: [id]);
  }
}

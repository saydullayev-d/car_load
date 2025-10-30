import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:car_load/models/product_item.dart';
import 'package:car_load/db/product_repository.dart';

Future<void> fetchAndSaveProducts(String nomenclNum) async {
  const username = 'KPK_Service';
  const password = '204639699';

  final credentials = base64Encode(utf8.encode('$username:$password'));
  final url = Uri.parse(
      'http://89.236.218.209:9595/Intellitrade_test/hs/API_KPK/get_moving_data/data');

  final body = jsonEncode([
    {"doc_shop": nomenclNum}
  ]);

  final response = await http.post(
    url,
    body: body,
    headers: {
      'Authorization': 'Basic $credentials',
      'Content-Type': 'text/plain; charset=UTF-8',
    },
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonData = jsonDecode(response.body);

    // Проверяем, что есть поле 'data' и это список
    if (jsonData.containsKey('data') && jsonData['data'] is List) {
      final List<dynamic> productsJson = jsonData['data'];

      // Преобразуем в ProductItem
      final items = productsJson
          .map((e) => ProductItem.fromJson(e as Map<String, dynamic>))
          .toList();

      // Сохраняем в SQLite
      await ProductRepository().saveProducts(items, nomenclNum);
    } else {
      throw Exception('Некорректный формат данных от API');
    }
  } else {
    throw Exception('Ошибка: ${response.statusCode}');
  }
}

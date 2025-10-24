import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:car_load/pages/settings_page.dart';
import 'package:car_load/services/checkbox_state.dart';
import 'package:car_load/models/product_item_db.dart';
import 'package:car_load/services/http_service.dart';
import 'package:car_load/db/product_repository.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Invoice App',
      theme: ThemeData(
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: Colors.grey[50],
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16, color: Colors.black87),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          bodySmall: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        cardTheme: CardTheme(
          elevation: 8,
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          elevation: 6,
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
        ),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.blue,
          accentColor: Colors.blueAccent,
          backgroundColor: Colors.grey[50],
        ).copyWith(secondary: Colors.green[700]),
        dataTableTheme: DataTableThemeData(
          columnSpacing: 8, // Reduced spacing for tighter layout
          headingRowColor: WidgetStateColor.resolveWith((_) => Colors.blueAccent.withOpacity(0.1)),
          dataRowColor: WidgetStateColor.resolveWith((_) => Colors.white),
          headingTextStyle: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
          dataTextStyle: const TextStyle(fontSize: 14, color: Colors.black87), // Smaller font for data
        ),
        useMaterial3: true,
      ),
      home: const InvoiceInputScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class InvoiceInputScreen extends StatefulWidget {
  const InvoiceInputScreen({super.key});

  @override
  State<InvoiceInputScreen> createState() => _InvoiceInputScreenState();
}

class _InvoiceInputScreenState extends State<InvoiceInputScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showInvoiceDialog();
    });
  }

  void _showInvoiceDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: child,
        );
      },
      pageBuilder: (context, _, __) {
        final TextEditingController controller = TextEditingController();
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
          title: const Text(
            'Введите номер накладной',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Номер накладной',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red),
              ),
            ),
            keyboardType: TextInputType.number,
            onSubmitted: (value) => _submitInvoice(context, controller),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[600],
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text('Отмена', style: TextStyle(fontSize: 16)),
            ),
            ElevatedButton(
              onPressed: () => _submitInvoice(context, controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                elevation: 2,
              ),
              child: const Text('Подтвердить', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  void _submitInvoice(BuildContext context, TextEditingController controller) {
    if (controller.text.isNotEmpty) {
      Navigator.of(context).pop();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => InvoiceDetailsScreen(invoiceNumber: controller.text),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Пожалуйста, введите номер накладной'),
          backgroundColor: Colors.red[600],
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
        ),
      ),
    );
  }
}

class InvoiceDetailsScreen extends StatefulWidget {
  final String invoiceNumber;

  const InvoiceDetailsScreen({super.key, required this.invoiceNumber});

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  late String currentInvoiceNumber;
  late Future<List<ProductItemDb>> futureProducts = Future.value([]);
  Map<String, int> unknownBarcodes = {};
  static const MethodChannel _channel = MethodChannel("com.example.car_load/bluetooth");

  @override
  void initState() {
    super.initState();
    currentInvoiceNumber = widget.invoiceNumber;
    _loadProducts();
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    if (call.method == "onDataReceived") {
      String scannedData = call.arguments;
      String cleanedData = removeUnreadableCharacters(scannedData);
      await _handleScannedData(cleanedData);
    }
  }

  Future<void> _handleScannedData(String scannedData) async {
    bool updated = await ProductRepository().incrementScanned(scannedData);
    setState(() {
      if (updated) {
        futureProducts = ProductRepository().getProducts();
      } else {
        unknownBarcodes.update(scannedData, (value) => value + 1, ifAbsent: () => 1);
      }
    });
  }

  String removeUnreadableCharacters(String input) {
    RegExp regExp = RegExp(r'[^\x20-\x7E]');
    return input.replaceAll(regExp, '');
  }

  void _loadProducts() async {
    await fetchAndSaveProducts(currentInvoiceNumber);
    setState(() {
      futureProducts = ProductRepository().getProducts();
    });
  }

  Future<void> _openSettings() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChangeNotifierProvider(
          create: (context) => CheckboxState(),
          child: SettingsScreen(),
        ),
      ),
    );
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Результат настроек: $result'),
          backgroundColor: Colors.blueGrey[700],
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _doneFunc() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Действие выполнено'),
        backgroundColor: Colors.green[700],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showEditInvoiceDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Закрыть",
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: child,
        );
      },
      pageBuilder: (context, _, __) {
        final TextEditingController controller = TextEditingController(text: currentInvoiceNumber);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
          title: const Text(
            'Изменить номер накладной',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Номер накладной',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red),
              ),
            ),
            keyboardType: TextInputType.number,
            onSubmitted: (value) => _submitEditInvoice(context, controller),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[600],
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text('Отмена', style: TextStyle(fontSize: 16)),
            ),
            ElevatedButton(
              onPressed: () => _submitEditInvoice(context, controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                elevation: 2,
              ),
              child: const Text('Подтвердить', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  void _submitEditInvoice(BuildContext context, TextEditingController controller) {
    if (controller.text.isNotEmpty) {
      setState(() {
        unknownBarcodes.clear();
        currentInvoiceNumber = controller.text;
        _loadProducts();
      });
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Пожалуйста, введите номер накладной'),
          backgroundColor: Colors.red[600],
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final screenWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = screenWidth < 360 ? 0.9 : 1.0; // Scale down text for small screens

    return Scaffold(
      appBar: AppBar(
        title: Text('Накладная №$currentInvoiceNumber'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, size: 24),
            tooltip: 'Изменить номер накладной',
            onPressed: _showEditInvoiceDialog,
          ),
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.lightBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.3),
        foregroundColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return FutureBuilder<List<ProductItemDb>>(
            future: futureProducts,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("Нет данных"));
              }
              final products = snapshot.data!;
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Товары',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: textScaleFactor),
                          child: Table(
                            columnWidths: {
                              0: FlexColumnWidth(1.1), // Product name gets more space
                              1: const FlexColumnWidth(1), // Quantity
                              2: const FlexColumnWidth(1), // Scanned count
                              //3: FlexColumnWidth(isLandscape ? 2 : 1.5), // Barcode
                            },
                            border: TableBorder(
                              horizontalInside: BorderSide(color: Colors.grey[300]!),
                              verticalInside: BorderSide(color: Colors.grey[300]!),
                            ),
                            children: [
                              // Header row
                              TableRow(
                                decoration: BoxDecoration(
                                  color: Colors.blueAccent.withOpacity(0.1),
                                ),
                                children: [
                                  TableCell(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        'Наименование',
                                        style: Theme.of(context).dataTableTheme.headingTextStyle,
                                        textAlign: TextAlign.left,
                                      ),
                                    ),
                                  ),
                                  TableCell(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        'Кол-во',
                                        style: Theme.of(context).dataTableTheme.headingTextStyle,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  TableCell(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        'Сканировано',
                                        style: Theme.of(context).dataTableTheme.headingTextStyle,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  //TableCell(
                                  //  child: Padding(
                                  //    padding: const EdgeInsets.all(8.0),
                                  //    child: Text(
                                  //      'Штрихкод',
                                  //      style: Theme.of(context).dataTableTheme.headingTextStyle,
                                  //      textAlign: TextAlign.left,
                                  //    ),
                                  //  ),
                                  //),
                                ],
                              ),
                              // Data rows
                              ...products.map((item) {
                                return TableRow(
                                  decoration: BoxDecoration(
                                    color: item.scannedCount == item.count
                                        ? Colors.green[100]
                                        : item.scannedCount > item.count || item.scannedCount > 0
                                        ? Colors.yellow[100]
                                        : Colors.red[100],
                                  ),
                                  children: [
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          "${item.product}\nШтрихкод: ${item.barcode}",
                                          style: const TextStyle(fontSize: 14),
                                          softWrap: true,
                                          maxLines: null,
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          item.count.toString(),
                                          style: const TextStyle(fontSize: 14),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          item.scannedCount.toString(),
                                          style: const TextStyle(fontSize: 14),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    //TableCell(
                                    //  child: Padding(
                                    //    padding: const EdgeInsets.all(8.0),
                                    //    child: Text(
                                    //      item.barcode,
                                    //      style: const TextStyle(fontFamily: 'Courier', fontSize: 14),
                                    //      softWrap: true,
                                    //      maxLines: null,
                                    //    ),
                                    //  ),
                                    //),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                      if (unknownBarcodes.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Неизвестные штрихкоды',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: MediaQuery(
                            data: MediaQuery.of(context).copyWith(textScaleFactor: textScaleFactor),
                            child: Table(
                              columnWidths: {
                                0: FlexColumnWidth(isLandscape ? 3 : 2), // Barcode gets more space
                                1: const FlexColumnWidth(1), // Scanned count
                              },
                              border: TableBorder(
                                horizontalInside: BorderSide(color: Colors.grey[300]!),
                                verticalInside: BorderSide(color: Colors.grey[300]!),
                              ),
                              children: [
                                // Header row
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent.withOpacity(0.1),
                                  ),
                                  children: [
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          'Штрихкод',
                                          style: Theme.of(context).dataTableTheme.headingTextStyle,
                                          textAlign: TextAlign.left,
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          'Сканировано',
                                          style: Theme.of(context).dataTableTheme.headingTextStyle,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                // Data rows
                                ...unknownBarcodes.entries.map((entry) {
                                  return TableRow(
                                    decoration: BoxDecoration(
                                      color: Colors.orange[100],
                                    ),
                                    children: [
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            entry.key,
                                            style: const TextStyle(fontFamily: 'Courier', fontSize: 14),
                                            softWrap: true,
                                            maxLines: null,
                                          ),
                                        ),
                                      ),
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            entry.value.toString(),
                                            style: const TextStyle(fontSize: 14),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FloatingActionButton(
                heroTag: "fab_settings",
                onPressed: _openSettings,
                tooltip: 'Настройки',
                child: const Icon(Icons.settings, size: 28),
              ),
//              FloatingActionButton(
//                heroTag: 'fab_done',
//                onPressed: _doneFunc,
//                tooltip: 'Добавить файл',
//                backgroundColor: Colors.green[700],
//                child: const Icon(Icons.check, size: 28),
//              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
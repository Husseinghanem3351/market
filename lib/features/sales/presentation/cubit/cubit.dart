import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/features/sales/presentation/cubit/states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/sales/presentation/screens/invoices.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';
import 'package:market/features/sales/presentation/widgets/select_customer_widget.dart';
import 'package:market/global/existing_amount.dart';
import 'package:market/global/flutter_secure_storage.dart';
import 'package:market/global/global.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/system_log.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../global/use_cases.dart';

class SalesCubit extends Cubit<SalesStates> {
  SalesCubit() : super(InitSalesState());

  static SalesCubit get(context) => BlocProvider.of(context);

  List<SaleModel> sales = [];
  List<ProductModel> products = [];
  List<double> quantities = [];
  List<ProductModel>? productsByName = [];
  List<InvoiceModel> invoices = [];
  List<InvoiceModel> todayInvoices = [];
  List<InvoiceModel> dayInvoices = [];
  List<InvoiceModel> returnInvoices = [];
  List<String> dates = [];
  bool showWayInvoices = false;
  double rewardToday = 0;
  bool showExistingAmount=false;

  void changeExistingAmountState()async{
    final val = await SecureStorage.readValue('existingAmount');
    existingAmount =double.tryParse(val??'')??0;
    showExistingAmount=!showExistingAmount;
    emit(ShowExistingAmountState());

  }

  double _calculateItemPrice(ProductModel product, double quantity, double basePiecePrice) {
    double minPrice = minimumPrice ?? 500;
    double p = basePiecePrice * quantity;
    print(basePiecePrice);
    p += (minPrice - (p % minPrice)) == minPrice ? 0 : minPrice - (p % minPrice);
    return p;
  }

  String? _lastScannedBarcode;
  DateTime? _lastScanTime;

  Future<void> searchProduct(
    String barcode,
    bool? isAdmin,
  ) async {
    String cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return;

    final now = DateTime.now();
    if (_lastScannedBarcode == cleanBarcode &&
        _lastScanTime != null &&
        now.difference(_lastScanTime!).inMilliseconds < 300) {
      return;
    }
    _lastScannedBarcode = cleanBarcode;
    _lastScanTime = now;

    try {
      ProductModel? product =
          await ProductsUseCases.searchProductUseCase(cleanBarcode);
      if (product != null) {
        double piecePrice = (isAdmin == true)
            ? product.buyingPrice + (product.sellingPrice - product.buyingPrice) / 2
            : product.sellingPrice;

        bool isThere = false;
        for (int i = 0; i < sales.length; i++) {
          if (sales[i].productId == product.id) {
            SalesScreen.price -= sales[i].price;
            sales[i].quantity++;
            sales[i].price = _calculateItemPrice(products[i], sales[i].quantity, piecePrice);
            sales[i].piecePrice = piecePrice;
            SalesScreen.price += sales[i].price;
            isThere = true;
            break;
          }
        }
        if (!isThere) {
          double itemPrice = _calculateItemPrice(product, 1, piecePrice);
          SaleModel saleModel = SaleModel(
            productId: product.id!,
            quantity: 1,
            price: itemPrice,
            buyingPrice: product.buyingPrice,
            productName: product.name,
            piecePrice: piecePrice,
            userName: currentUserName,
          );
          sales.insert(0, saleModel);
          products.insert(0, product);
          quantities.insert(0, product.quantity);
          SalesScreen.price += itemPrice;
          await insertSystemLog(
            'ADD_SALE_PRODUCT',
            'المنتج: ${product.name}، السعر: $itemPrice، الكمية: 1',
          );
        }
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    SalesScreen.searchController.clear();
    emit(AddProductToSalesState());
  }

  Future<void> searchProductId(
    int id,
    bool? isAdmin,
  ) async {
    try {
      ProductModel? product = await ProductsUseCases.searchProductIdUseCase(id);
      if (product != null) {
        double piecePrice = (isAdmin == true)
            ? product.buyingPrice + (product.sellingPrice - product.buyingPrice) / 2
            : product.sellingPrice;

        bool isThere = false;
        for (int i = 0; i < sales.length; i++) {
          if (sales[i].productId == product.id) {
            SalesScreen.price -= sales[i].price;
            sales[i].quantity++;
            double establishedPiecePrice = sales[i].piecePrice > 0 ? sales[i].piecePrice : piecePrice;
            sales[i].price = _calculateItemPrice(products[i], sales[i].quantity, establishedPiecePrice);
            sales[i].piecePrice = establishedPiecePrice;
            SalesScreen.price += sales[i].price;
            isThere = true;
            break;
          }
        }
        if (!isThere) {
          double itemPrice = _calculateItemPrice(product, 1, piecePrice);
          SaleModel saleModel = SaleModel(
            productId: product.id!,
            quantity: 1,
            price: itemPrice,
            buyingPrice: product.buyingPrice,
            productName: product.name,
            piecePrice: piecePrice,
            userName: currentUserName,
          );
          products.insert(0, product);
          sales.insert(0, saleModel);
          quantities.insert(0, product.quantity);
          SalesScreen.price += itemPrice;
          await insertSystemLog(
            'ADD_SALE_PRODUCT',
            'المنتج: ${product.name}، السعر: $itemPrice، الكمية: 1',
          );
        }
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    SalesScreen.searchController.clear();
    emit(AddProductToSalesState());
  }

  bool isSubmitting = false;

  Future<void> addInvoice(CustomerModel? customer, context) async {
    if (isSubmitting || sales.isEmpty) return;
    isSubmitting = true;
    try {
      double reward = 0;
      for (var element in sales) {
        reward += (element.price - ((element.buyingPrice ?? 0) * element.quantity));
      }
      final currentSales = List<SaleModel>.from(sales);
      final double invoicePrice = SalesScreen.price - SalesScreen.discount;
      final double invoiceDiscount = SalesScreen.discount;
      final double payDeptAmount = SalesScreen.payDept;

      sales.clear();
      quantities.clear();
      products.clear();
      SalesScreen.price = 0;
      SalesScreen.discount = 0;
      SalesScreen.payDept = 0;

      InvoiceModel invoice = InvoiceModel(
        reward: reward - invoiceDiscount,
        dateAndTime: DateTime.now().toString(),
        userName: currentUserName,
        price: invoicePrice,
        customerId: customer?.id,
        customerName: customer?.name,
        status: customer == null ? 'paid' : 'not paid',
        sales: currentSales,
        discount: invoiceDiscount,
      );
      await SalesUseCases.addInvoiceUseCase(invoice);
      if (customer != null) {
        if (payDeptAmount != 0) {
          await CustomerCubit.get(context).payDept(customer, payDeptAmount);
        }
        customer.deptAmount = (customer.deptAmount ?? 0) + invoice.price;
        await CustomersUseCases.updateCustomerUseCase(customer);
        if (context.mounted) {
          await CustomerCubit.get(context).getCustomers();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adding invoice: $e');
      }
    } finally {
      isSubmitting = false;
    }
    SelectCustomerWidget.selectCustomerController.clear();
    if (context.mounted) {
      CustomerCubit.get(context).selectCustomer(null, context);
    }
    emit(AddInvoiceSuccessState());
  }

  removeItem(int index, double price) {
    final item = sales[index];
    insertSystemLog(
      'REMOVE_SALE_PRODUCT',
      'المنتج: ${item.productName}، السعر: ${item.price}، الكمية: ${item.quantity}',
    );
    SalesScreen.price -= price;
    sales.removeAt(index);
    quantities.removeAt(index);
    products.removeAt(index);
    emit(RemoveItemState());
  }

  Future<void> changeQuantity(int index, String op) async {
    SalesScreen.price -= sales[index].price;
    if (op == '+') {
      sales[index].quantity++;
    } else {
      if (sales[index].quantity > 1) {
        sales[index].quantity--;
      }
    }
    sales[index].price =
        _calculateItemPrice(products[index], sales[index].quantity, sales[index].piecePrice);
    SalesScreen.price += sales[index].price;
    emit(ChangeQuantityState());
  }

  void updateItemQuantity(int index, double newQuantity) {
    if (index < 0 || index >= sales.length) return;
    SalesScreen.price -= sales[index].price;
    sales[index].quantity = newQuantity;
    double rawPrice = _calculateItemPrice(
      products[index],
      sales[index].quantity,
      sales[index].piecePrice,
    );
    sales[index].price = roundToUsablePrice(rawPrice);
    SalesScreen.price += sales[index].price;
    emit(ChangeQuantityState());
  }

  void applyTierPrice(int index, double qty, double tierPrice) {
    if (index < 0 || index >= sales.length) return;
    SalesScreen.price -= sales[index].price;
    sales[index].quantity = qty;
    sales[index].price = roundToUsablePrice(tierPrice);
    SalesScreen.price += sales[index].price;
    emit(ChangeQuantityState());
  }

  double _calculateQuantityFromPrice(int index, double roundedPrice) {
    if (index < 0 || index >= sales.length) return 0;
    ProductModel product = products[index];
    double unitPrice = sales[index].piecePrice > 0
        ? sales[index].piecePrice
        : (product.sellingPrice > 0 ? product.sellingPrice : 0);

    // 1. Check Tier Prices
    if (product.tierPrices != null && product.tierPrices!.isNotEmpty) {
      for (var tier in product.tierPrices!) {
        if (tier.price == roundedPrice) {
          return tier.quantity;
        }
      }
    }

    // 2. Check Package Price
    if (product.packagePrice != null &&
        product.packageQuantity != null &&
        product.packagePrice! > 0 &&
        product.packageQuantity! > 0) {
      if (roundedPrice % product.packagePrice! == 0) {
        double numPackages = roundedPrice / product.packagePrice!;
        return numPackages * product.packageQuantity!;
      }
    }

    // 3. Fallback to Piece Price
    if (unitPrice > 0) {
      return splitFun(roundedPrice / unitPrice);
    }

    return sales[index].quantity;
  }

  void updateItemPrice(int index, double rawPrice) {
    if (index < 0 || index >= sales.length) return;
    double roundedPrice = roundToUsablePrice(rawPrice);
    double calcQty = _calculateQuantityFromPrice(index, roundedPrice);

    SalesScreen.price -= sales[index].price;
    sales[index].price = roundedPrice;
    sales[index].quantity = calcQty;
    SalesScreen.price += sales[index].price;
    emit(ChangeQuantityState());
  }

  Future<void> getInvoices() async {
    Invoices.total = 0;
    Invoices.reward = 0;
    var data = await SalesUseCases.getInvoicesUseCase();
    invoices = data?.$1 ?? [];
    todayInvoices = data?.$2 ?? [];
    dates = data?.$3 ?? [];
    emit(GetInvoicesSuccessState());
  }

  Future<List<InvoiceModel>> getDayInvoices({required String date}) async {
    List<InvoiceModel> invoices =
        await SalesUseCases.getInvoicesDayUseCase(date);
    return invoices;
  }

  Future<void> showAllInvoices() async {
    showWayInvoices = !showWayInvoices;
    emit(ShowAllInvoicesState());
  }

  Future<void> makeDiscount() async {
    emit(MakeDiscountState());
  }

  Future<void> deleteInvoice(
      InvoiceModel invoice, context, double price) async {
    bool? insure =
        await insureDialog(context, 'هل انت متاكد انك تريد حذف هذه الفاتورة');
    if (insure == true) {
      await SalesUseCases.deleteInvoiceUseCase(invoice, price);
      await insertSystemLog(
        'DELETE_SALES_INVOICE',
        'رقم الفاتورة: ${invoice.id ?? ''}، الإجمالي: ${invoice.price}',
      );
      await getInvoices();
      // CustomerCubit.get(context).getCustomers();
      emit(DeleteInvoiceSuccessState());
    }
  }

  Timer? debounce;

  Future<void> searchByName(
    String name,
  ) async {
    if (debounce?.isActive ?? false) {
      debounce!.cancel();
    }
    debounce = Timer(
      const Duration(milliseconds: 500),
      () async {
        productsByName =
            await ProductsUseCases.searchProductByNameUseCase(name);
        emit(SearchByNameState());
      },
    );
  }

  Future<void> addReturnInvoice() async {
    if (isSubmitting || sales.isEmpty) return;
    isSubmitting = true;
    try {
      final currentSales = List<SaleModel>.from(sales);
      final double invoicePrice = SalesScreen.price - SalesScreen.discount;
      final double invoiceDiscount = SalesScreen.discount;

      sales.clear();
      quantities.clear();
      products.clear();
      SalesScreen.price = 0;
      SalesScreen.discount = 0;

      InvoiceModel invoice = InvoiceModel(
        reward: 0,
        dateAndTime: DateTime.now().toString(),
        userName: currentUserName,
        price: invoicePrice,
        customerId: 1,
        customerName: '',
        sales: currentSales,
        discount: invoiceDiscount,
      );
      await SalesUseCases.addReturnInvoiceUseCase(invoice);
    } catch (e) {
      if (kDebugMode) {
        print('Error adding return invoice: $e');
      }
    } finally {
      isSubmitting = false;
    }
    emit(AddInvoiceSuccessState());
  }

  Future<void> getReturnInvoices() async {
    returnInvoices = (await SalesUseCases.getReturnInvoicesUseCase()) ?? [];
    emit(GetInvoicesSuccessState());
  }

  Future<void> sellPackageItem(int index) async {
    ProductModel? productModel =
        await ProductsUseCases.searchProductIdUseCase(sales[index].productId);

    if (productModel!.packagePrice != null &&
        productModel.packageQuantity != null) {
      double quantity =
          (sales[index].quantity / (productModel.packageQuantity!))
              .floorToDouble();

      SalesScreen.price -= sales[index].price;
      sales[index].price =
          productModel.packagePrice! + quantity * productModel.packagePrice!;
      sales[index].quantity =
          quantity * productModel.packageQuantity!.toDouble() +
              productModel.packageQuantity!.toDouble();

      SalesScreen.price += sales[index].price;
    }
    emit(ChangePriceAndQuantityState());
  }

  Future<void> generateInvoice(double price, List<SaleModel> sales,
      double discount, double deptAmount) async {
    final fontData = await rootBundle.load(
      "assets/fonts/Noto_Naskh_Arabic/NotoNaskhArabic-VariableFont_wght.ttf",
    );
    final data = await rootBundle.load('assets/images/images.png');
    final image = pw.MemoryImage(data.buffer.asUint8List());
    final ttf = pw.Font.ttf(
      fontData,
    );
    final pdf = pw.Document();

    List<Printer> printers = await Printing.listPrinters();
    Printer? printer;
    final defaultPrinters = printers.where((element) => element.isDefault);
    if (defaultPrinters.isNotEmpty) {
      printer = defaultPrinters.first;
    } else if (printers.isNotEmpty) {
      printer = printers.first;
    }

    if (printer == null) {
      if (kDebugMode) {
        print("No printer found on system");
      }
      return;
    }

    await Printing.directPrintPdf(
        printer: printer,
        onLayout: (format) {
          pdf.addPage(
            pw.MultiPage(
              pageFormat: format.copyWith(
                marginLeft: 3 * PdfPageFormat.mm,
                marginRight: 3 * PdfPageFormat.mm,
              ),
              textDirection: pw.TextDirection.rtl,
              theme: pw.ThemeData.withFont(
                base: ttf,
              ),
              build: (pw.Context context) => [
                pw.Column(
                  children: [
                    pw.Text(
                      'فاتورة',
                      style: pw.TextStyle(
                        font: ttf,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      marketName ?? 'market',
                      style: pw.TextStyle(
                        font: ttf,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    if (marketNumber != null)
                      pw.Center(
                        child: pw.Row(
                            mainAxisSize: pw.MainAxisSize.min,
                            children: [
                              pw.Text(
                                'طلبات ',
                                style: pw.TextStyle(
                                  fontSize: 16,
                                  fontWeight: pw.FontWeight.bold,
                                  font: ttf,
                                ),
                              ),
                              pw.Image(image,
                                  width: 30, height: 30, fit: pw.BoxFit.fill),
                              pw.SizedBox(width: 30),
                              pw.Text(
                                '$marketNumber',
                                style: pw.TextStyle(
                                  fontSize: 12,
                                  font: ttf,
                                ),
                              ),
                            ]),
                      ),
                  ],
                ),
                ...sales.map((sale) {
                  return pw.Column(children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(sale.productName,
                              style: pw.TextStyle(font: ttf, fontSize: 8)),
                        ),
                        pw.Text(
                          sale.quantity.toString(),
                          style: pw.TextStyle(
                            font: ttf,
                            fontSize: 8,
                          ),
                        ),
                        pw.SizedBox(
                          width: 20,
                        ),
                        pw.Text(sale.price.toString(),
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
                      ],
                    ),
                    pw.Divider(height: 3, color: PdfColor.fromHex('#CCCCCC')),
                  ]);
                }),
                pw.SizedBox(height: 10),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'المجموع: ',
                          style: pw.TextStyle(font: ttf, fontSize: 10),
                        ),
                        pw.Text(price.toString(),
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
                      ]),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('الحسم: ',
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
                        pw.Text(discount.toString(),
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
                      ]),
                ),
                if (deptAmount != 0)
                  pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('السابق: ',
                              style: pw.TextStyle(font: ttf, fontSize: 10)),
                          pw.Text((deptAmount).toString(),
                              style: pw.TextStyle(font: ttf, fontSize: 10)),
                        ]),
                  ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('الاجمالي: ',
                            style: pw.TextStyle(font: ttf, fontSize: 15)),
                        pw.Text((deptAmount + price - discount).toString(),
                            style: pw.TextStyle(font: ttf, fontSize: 15)),
                      ]),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('التاريخ: ',
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
                        pw.Text(DateTime.now().toString().substring(0, 16),
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
                      ]),
                ),
                pw.Align(
                  alignment: pw.AlignmentDirectional.bottomStart,
                  child: pw.Text(
                    'Published by Eng. Hussein \n +963931890899',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      font: ttf,
                      fontSize: 7,
                    ),
                  ),
                )
              ],
            ),
          );
          return pdf.save();
        });
  }

  bool printing = false;

  void printInvoice(
      double price,
      context,
      List<SaleModel> sales,
      CustomerModel? customer,
      double discount,
      bool justPrint,
      double deptAmount) async {
    if (!printing && double.parse(price.toString()) != 0) {
      printing = true;
      await generateInvoice(
        price,
        sales,
        discount,
        deptAmount,
      );
      if (!justPrint) {
        SalesCubit.get(context).addInvoice(customer, context);
      }
      SalesScreen.discountController.clear();
      SalesScreen.focusNode.requestFocus();
    }
    printing = false;
  }

  Future<void> editSale(int index, ProductModel product, bool? isAdmin) async {
    double sellingPrice;
    double piecePrice;
    if (isAdmin == true) {
      sellingPrice =
          product.buyingPrice + (product.sellingPrice - product.buyingPrice) / 2;
      piecePrice =
          product.buyingPrice + (product.sellingPrice - product.buyingPrice) / 2;

    } else {
      sellingPrice = product.sellingPrice;
      piecePrice = product.sellingPrice;
    }
    double minPrice = minimumPrice ?? 500;
    sellingPrice += (minPrice - (sellingPrice % minPrice)) == minPrice
        ? 0
        : minPrice - (sellingPrice % minPrice);
    SalesScreen.price -= sales[index].price;
    sales[index].piecePrice = piecePrice;
    sales[index].price = _calculateItemPrice(product, sales[index].quantity, piecePrice);
    sales[index].productName = product.name;
    SalesScreen.price += sales[index].price;
    SalesScreen.focusNode.requestFocus();
    emit(AddProductToSalesState());
  }

  void updateState() {
    emit(UpdateCustomerState());
  }

  void addProductToCache(int productId) {
    storeCacheProduct(productId);
  }

  void removeProductOfCache(int productId) {
    removeCacheProducts(productId);
  }
}

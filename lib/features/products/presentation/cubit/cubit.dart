import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/data_sources/products_local_data_source.dart';
import 'package:market/features/products/data/models/product_operation_model.dart';
import 'package:market/features/products/domain/entities/category.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/screens/category_operation.dart';
import 'package:market/features/purchase/data/data_sources/purchase_local_data_sources.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/sales/data/data_sources/invoices_local_data_source.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/features/setting/presentation/screens/edit_currency.dart';
import 'package:market/features/setting/presentation/screens/edit_price_with_percentage.dart';
import 'package:market/global/global.dart';
import 'package:market/global/system_log.dart';
import 'package:market/global/widgets/show_toast.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../../../global/global_methods.dart';
import '../../../../global/use_cases.dart';
import '../../../purchase/presentation/cubit/cubit.dart';
import '../../../purchase/presentation/screens/add_purchases_screen.dart';
import '../../../purchase/presentation/widgets/purchase_process_info_widget.dart';
import '../../../setting/presentation/screens/barren.dart';
import '../../../setting/presentation/screens/edit_dollar_price.dart';
import '../../data/models/product_model.dart';
import '../screens/cat_products.dart';
import '../screens/categories.dart';
import '../screens/choose_category_products.dart';
import '../screens/product_operations.dart';
import 'package:market/features/products/data/models/tier_price_model.dart';
import 'package:pdf/widgets.dart' as pw;

class ProductsCubit extends Cubit<ProductsStates> {
  ProductsCubit() : super(InitSalesState());

  static ProductsCubit get(context) => BlocProvider.of(context);

  List<ProductModel>? products = [];
  List<CategoryEntity>? categories = [];
  List<ProductOperationModel> productOperations = [];
  List<ProductOperationModel> productOperationsMonth = [];
  List<ProductOperationModel> categoryOperations = [];
  List<ProductOperationModel> categoryOperationsMonth = [];
  List<ProductModel>? wrongQuantityProducts = [];
  List<ProductModel>? requiredQuantityProducts = [];
  List<ProductModel>? categoryProducts = [];
  bool thisMonthOperations = true;
  List<String> months = [];
  late List<String> barcodes = [];
  List<TierPriceModel> currentTierPrices = [];

  void initTierPrices(List<TierPriceModel>? tierPrices) {
    currentTierPrices = List<TierPriceModel>.from(tierPrices ?? []);
    emit(ChangeProductStateBarren());
  }

  void addTierPrice(double qty, double price) {
    currentTierPrices.removeWhere((t) => t.quantity == qty);
    currentTierPrices.add(TierPriceModel(quantity: qty, price: price));
    currentTierPrices.sort((a, b) => a.quantity.compareTo(b.quantity));
    emit(ChangeProductStateBarren());
  }

  void removeTierPrice(int index) {
    if (index >= 0 && index < currentTierPrices.length) {
      currentTierPrices.removeAt(index);
      emit(ChangeProductStateBarren());
    }
  }

  Future<void> getProducts() async {
    products = await ProductsUseCases.getProductsUseCase();
    emit(GetProductsSuccessState());
  }

  Future<List<BarrenModel>> getBarrenProducts() async {
    List<ProductModel> prods = await ProductsUseCases.getProductsUseCase();
    return prods
        .map(
          (e) => BarrenModel(
              productModel: e,
              isEqual: false,
              isUnAvailable: false,
              isEdited: false),
        )
        .toList();
  }

  Future<bool> addBarcode(String barcode, BuildContext context) async {
    // this will add to products then purchases
    bool check = await PurchasesUseCases.checkBarcodeUseCase(barcode, context);
    if (check) {
      barcodes.add(barcode);
    }
    emit(ChangeBarcodeState());
    return check;
  }

  void deleteBarcode(int index) {
    barcodes.removeAt(index);
    emit(ChangeBarcodeState());
  }

  Future<List<ProductOperationModel>> getProductOperations(
      int productId) async {
    List<ProductOperationModel> operations = [];
    List<ProductOperationModel>? purchases = [];
    List<ProductOperationModel>? sales = [];
    purchases =
        await PurchasesUseCases.getPurchasesOperationsUseCase(productId);
    sales = await SalesUseCases.getSalesOperationsUseCase(productId);
    if (sales != null) {
      operations = operations + sales;
    }
    if (purchases != null) {
      operations = operations + purchases;
    }
    operations.sort(
      (a, b) => DateTime.parse(b.date!).compareTo(DateTime.parse(a.date!)),
    );
    return operations;
  }

  Future<void> addProduct(ProductModel product) async {
    await ProductsUseCases.addProductUseCase(product);
    emit(AddProductState());
  }

  Future<void> navigateToProductOperation(int productId, context,
      {String? date}) async {
    sales = 0;
    purchases = 0;
    months.clear();
    productOperations.clear();
    productOperations = await getProductOperations(productId);
    productOperationsMonth = productOperations.where(
      (element) {
        if (months.isEmpty || months.last != element.date!.substring(0, 7)) {
          months.add(element.date!.substring(0, 7));
        }
        if ((date == null &&
                element.date!.substring(0, 7) ==
                    DateTime.now().toString().substring(0, 7)) ||
            element.date!.substring(0, 7) == date?.substring(0, 7)) {
          // print(date);
          if (element.operationType == 'sell') {
            sales += element.price * element.quantity;
          } else {
            purchases += element.price * element.quantity;
          }
          return true;
        }
        return false;
      },
    ).toList();
    // print(date);
    if (date != null) {
      changeShowOperations();
    } else {
      navigateTo(
        context,
        ProductOperations(
          productId: productId,
        ),
      );
      emit(GetProductOperationsState());
    }
  }

  Future<void> getRequiredAndWrongQuantityProducts() async {
    ProductsLocalDataSource productsLocalDataSource=ProductsLocalDataSourceImplementation();
    requiredQuantityProducts=await productsLocalDataSource.getWrongQuantityProducts();
    wrongQuantityProducts?.clear();
    for (int i = 0; i < requiredQuantityProducts!.length; i++) {
        if (requiredQuantityProducts![i].quantity < 0) {
          wrongQuantityProducts?.add(requiredQuantityProducts![i]);
        }
    }
    emit(GetProductsSuccessState());
  }

  Future<void> editProduct(
    ProductModel product,
    BuildContext context,
  ) async {
    ProductsUseCases.editProductsUseCase(
      product,
    );
    int? index = products?.indexWhere(
      (element) {
        return element.id == product.id;
      },
    );
    products![index!] = product;
    emit(EditProductSuccessState());
  }

  Future<void> searchProduct(String id, context) async {
    ProductModel? productModel =
        await ProductsUseCases.searchProductUseCase(id);
    if (productModel != null) {
      PurchaseProcessInfoWidget.productNameController.text = productModel.name;
      PurchaseProcessInfoWidget.dollarPriceController.text =
          productModel.dollarPrice?.toString() ?? '';
      PurchaseProcessInfoWidget.buyingPriceDollarController.text =
          productModel.buyingDollarPrice?.toString() ?? '';
      PurchaseProcessInfoWidget.packageController.text =
          productModel.packageQuantity?.toString() ?? '';
      PurchasesCubit.get(context).barcodes = productModel.barcodes ?? [];
      getCategories();
      navigateTo(
        context,
        AddPurchasesScreen(
          productModel: productModel,
        ),
      );
    } else {
      products = [];
    }
    emit(SearchProductSuccessState());
  }

  Future<void> deleteProduct(int id, context) async {
    bool? insure =
        await insureDialog(context, 'هل انت متاكد انك تريد حذف هذا المنتج');

    if (insure == true) {
      final product = products?.where((item) => item.id == id).firstOrNull;
      await ProductsUseCases.deleteProductUseCase(id);
      await insertSystemLog(
        'DELETE_PRODUCT',
        'المنتج: ${product?.name ?? id}',
      );
      if (!context.mounted) return;
      Navigator.of(context).pop();
      getProducts();
      emit(DeleteProductSuccessState());
    }
  }

  Future<void> searchProductByName(String name) async {
    products = await ProductsUseCases.searchProductByNameUseCase(name);
    emit(SearchProductSuccessState());
  }

  Future<void> searchProductByNameInCat(String name, int catId) async {
    products =
        await ProductsUseCases.searchProductByNameInCatUseCase(name, catId) ??
            [];
    emit(SearchProductSuccessState());
  }

  Future<void> navigateToCategoryProducts(
      int id, context, String catName) async {
    categoryProducts = await ProductsUseCases.getCatProducts(id) ?? [];
    navigateTo(
        context,
        CatProducts(
          products: categoryProducts!,
          catId: id,
          catName: catName,
        ));
  }

  Future<void> navigateToCategories(context) async {
    categories = await ProductsUseCases.getCategoriesUseCase();
    navigateTo(
      context,
      Categories(
        categories: ProductsCubit.get(context).categories ?? [],
      ),
    );
    emit(GetCategoriesSuccessState());
  }

  Future<void> getCategories() async {
    categories = await ProductsUseCases.getCategoriesUseCase();
    emit(GetCategoriesSuccessState());
  }

  Future<void> addCategory(CategoryEntity category, context) async {
    int id = await ProductsUseCases.addCategoryUseCase(category);
    categories = await ProductsUseCases.getCategoriesUseCase();
    ProductsCubit.get(context).categoryProducts = [];
    navigateTo(
      context,
      ChooseCategoryProducts(
        catId: id,
      ),
    );
    emit(AddCategorySuccessState());
  }

  Future<void> addOrRemoveProduct(bool value, int index) async {
    if (value) {
      categoryProducts?.add(products![index]);
      products?.removeAt(index);
    } else {
      products?.add(categoryProducts![index]);
      categoryProducts!.removeAt(index);
    }
    emit(AddOrRemoveProductCatState());
  }

  Future<void> addProductsToCat(int categoryId) async {
    List<int> categoryProductsIds = categoryProducts!
        .map(
          (e) => e.id!,
        )
        .toList();
    await ProductsUseCases.addProductsToCategoriesUseCase(
        categoryProductsIds, categoryId);
    emit(AddProductsToCategoriesSuccessState());
  }

  Future<void> navigateToChooseProducts(context, int catId) async {
    products =
        await ProductsUseCases.searchProductByNameInCatUseCase('', catId) ?? [];
    navigateTo(
      context,
      ChooseCategoryProducts(
        catId: catId,
      ),
    );
  }

  Future<void> changeDollarPrice() async {
    EditDollarPrice.isChange = true;
    EditPriceWithPercentage.isChange = true;
    EditCurrency.isChange = true;
    emit(ChangeDollarPriceSuccess());
  }

  Future<void> editProductsDollarPrice(context,
      {required List<ProductModel> products}) async {
    EditDollarPrice.isChange = false;
    EditPriceWithPercentage.isChange = false;
    bool? insure = await insureDialog(context, 'هل انت متاكد من التعديلات');
    if (insure == true) {
      for (var e in products) {
        editProduct(e, context);
      }
      EditDollarPrice.editingProducts.clear();
      EditPriceWithPercentage.editingProducts.clear();
      Navigator.of(context).pop();
    }
  }

  Future<void> editCategory(CategoryEntity cat, context) async {
    await ProductsLocalDataSourceImplementation().editCategory(cat);
    Navigator.of(context).pop(true);
    navigateToCategories(context);
  }

  Future<void> deleteCategory(int catId, context) async {
    await ProductsLocalDataSourceImplementation().deleteCategory(catId);
    Navigator.of(context).pop(true);
    navigateToCategories(context);
  }

  Future<void> getCatOperations() async {
    categoryOperations = [];
    List<ProductModel>? products = categoryProducts ?? [];
    for (var element in products) {
      List<ProductOperationModel> operations =
          await getProductOperations(element.id!);
      categoryOperations += operations;
    }
    categoryOperations.sort(
        (a, b) => DateTime.parse(b.date!).compareTo(DateTime.parse(a.date!)));
    emit(GetCatOperationsState());
  }

  Future<void> navigateToCatOperations(context, {String? date}) async {
    sales = 0;
    purchases = 0;
    months.clear();
    // thisMonthOperations=true;
    categoryOperations.clear();
    await getCatOperations();
    categoryOperationsMonth = categoryOperations.where(
      (element) {
        if (months.isEmpty || !months.contains(element.date!.substring(0, 7))) {
          months.add(element.date!.substring(0, 7));
        }
        if ((date == null &&
                element.date!.substring(0, 7) ==
                    DateTime.now().toString().substring(0, 7)) ||
            element.date!.substring(0, 7) == date?.substring(0, 7)) {
          // print(date);
          if (element.operationType == 'sell') {
            sales += element.price * element.quantity;
          } else {
            purchases += element.price * element.quantity;
          }
          return true;
        }
        return false;
      },
    ).toList();
    // print(date);
    if (date != null) {
      changeShowOperations();
    } else {
      navigateTo(
        context,
        CategoryOperation(
          operations: categoryOperationsMonth,
        ),
      );
    }
  }

  Future<void> changeShowOperations() async {
    thisMonthOperations = !thisMonthOperations;
    emit(ShowMonthOperations());
  }

  Future<void> removeBarcode(int index) async {
    // this will add tp products then purchases
    barcodes.removeAt(index);
    emit(ChangeBarcodeState());
  }

  Future<void> updateProducts({
    required String name,
    required double? dollarPrice,
    required double? buyingDollarPrice,
    required double buyingPrice,
    required double sellingPrice,
    required int? packageQuantity,
    required double? packagePrice,
    required BuildContext context,
  }) async {
    ProductsLocalDataSource productsLocalDataSource =
        ProductsLocalDataSourceImplementation();

    bool validateNameProduct = await checkName(name, context);
    if (!validateNameProduct) {
      if (context.mounted) {
        showToast(context: context, msg: 'هذا الاسم موجود');
      }
    } else {
      await productsLocalDataSource.updateNewProducts(
        categoryProducts!,
        name,
        dollarPrice,
        buyingDollarPrice,
        buyingPrice,
        sellingPrice,
        packageQuantity,
        packagePrice,
      );
    }
    categoryProducts = [];
    Navigator.pop(context);
  }

  Future<bool> checkName(String name, BuildContext context) async {
    bool validateName = await PurchasesUseCases.checkNameUseCase(name, context);
    emit(CheckValidateState());
    return validateName;
  }

  void makeProductEqualInBarren() {
    emit(ChangeProductStateBarren());
  }

  Future<bool?> makeProductRemovedInBarren(
      ProductModel productModel, context) async {
    bool? insure =
        await insureDialog(context, 'هل انت متاكد انك تريد حذف هذا المنتج');

    if (insure == true) {
      ProductsUseCases.deleteProductUseCase(productModel.id!);
    }
    emit(ChangeProductStateBarren());
    return insure;
  }

  void makeProductEditedInBarren(
      ProductModel productModel, double newQuantity) {
    PurchaseLocalDataSources purchaseLocalDataSources =
        PurchaseLocalDataSourceImplementation();
    InvoicesLocalDataSource invoicesLocalDataSource =
        InvoiceLocalDataSourceImplementation();

    if (productModel.quantity < newQuantity) {
      double changeQuantity = newQuantity - productModel.quantity;
      purchaseLocalDataSources.addPurchase(
        PurchaseModel(
          barcodes: [],
          productId: productModel.id,
          quantity: changeQuantity,
          buyingPrice: productModel.buyingPrice,
          sellingPrice: productModel.sellingPrice,
          productName: productModel.name,
          userName: currentUserName,
          dateAndTime: DateTime.now().toString(),
        ),
      );
    } else if (productModel.quantity > newQuantity) {
      double changeQuantity = productModel.quantity - newQuantity;
      invoicesLocalDataSource.addInvoice(
        InvoiceModel(
            sales: [
              SaleModel(
                productId: productModel.id!,
                quantity: changeQuantity,
                price: (productModel.buyingPrice * changeQuantity),
                productName: productModel.name,
                piecePrice: productModel.buyingPrice,
                userName: currentUserName,
              )
            ],
            discount: 0,
            dateAndTime: DateTime.now().toString(),
            userName: currentUserName,
            price: (productModel.sellingPrice * changeQuantity),
            reward: (productModel.sellingPrice - productModel.sellingPrice) *
                changeQuantity),
      );
    }
    emit(ChangeProductStateBarren());
  }

  Future<void> printBarcode(String barcode, String productName) async {
    final fontData = await rootBundle.load(
      "assets/fonts/Noto_Naskh_Arabic/NotoNaskhArabic-VariableFont_wght.ttf",
    );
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
      return;
    }

    await Printing.directPrintPdf(
        printer: printer,
        onLayout: (format) {
          pdf.addPage(pw.Page(
            pageFormat: format.copyWith(
              height: 50 * PdfPageFormat.mm,
              marginLeft: 3 * PdfPageFormat.mm,
              marginRight: 3 * PdfPageFormat.mm,
            ),
            textDirection: pw.TextDirection.rtl,
            theme: pw.ThemeData.withFont(
              base: ttf,
            ),
            build: (pw.Context context) => pw.Center(
              child: pw.Column(
                children: [
                  pw.Container(
                    height: 40,
                    child: pw.BarcodeWidget(
                      barcode: pw.Barcode.code128(),
                      data: barcode,
                      width: 100,
                      height: 40,
                      drawText: true,
                    ),
                  ),
                  pw.Text(productName),
                ],
              ),
            ),
          ));
          return pdf.save();
        });
  }
}

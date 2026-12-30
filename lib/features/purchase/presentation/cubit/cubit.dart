import 'package:flutter/cupertino.dart';
import 'package:market/features/purchase/data/data_sources/purchase_local_data_sources.dart';
import 'package:market/features/purchase/data/models/company_model.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/purchase/presentation/screens/add_existing_products.dart';
import 'package:market/features/purchase/presentation/screens/company_account.dart';
import 'package:market/global/widgets/show_toast.dart';
import '../../../../global/global.dart';
import '../../../../global/global_methods.dart';
import '../../../../global/system_log.dart';
import '../../../../global/use_cases.dart';
import '../screens/purchases_screen.dart';
import '../widgets/purchase_process_info_widget.dart';
import '../widgets/select_purchases_company.dart';

class PurchasesCubit extends Cubit<PurchaseStates> {
  PurchasesCubit() : super(InitPurchaseState());

  static PurchasesCubit get(context) => BlocProvider.of(context);

  List<PurchaseModel> purchases = [];
  List<PurchaseModel> purchasesInvoice = [];
  bool invoiceState = false;
  List<String> dates = [];
  List<String> barcodes = [];
  bool showBarcodesVisible = false;
  List<CompanyModel> companies = [];
  CompanyModel? currentCompany;
  double? invoiceAmount;

  Future<void> changeToPurchasesInvoiceState() async {
    invoiceState = !invoiceState;
    invoiceAmount = 0;
    emit(ChangeInvoiceState());
  }

  Future<void> selectCompany(
      CompanyModel? company, BuildContext context) async {
    if (company != null) {
      currentCompany = company;
    } else {
      currentCompany = null;
      SelectPurchasesCompany.selectCustomerController.text = '';
    }
    emit((SelectCompanyState()));
  }

  Future<void> getCompanies() async {
    PurchaseLocalDataSources purchaseLocalDataSource =
        PurchaseLocalDataSourceImplementation();
    companies = await purchaseLocalDataSource.getCompanies();
    emit(GetCompaniesState());
  }

  void showBarcodeList() {
    showBarcodesVisible = !showBarcodesVisible;
    emit(ShowBarcodeVisibleState());
  }

  Future<void> addPurchasesInvoice(
    context, {
    required String note,
    required double price,
    required int? companyId,
    required double? payingAmount,
  }) async {
    if (companyId == null) {
      showToast(context: context, msg: 'يجب اختيار شركة');
    } else {
      await PurchasesUseCases.addPurchasesInvoiceUseCase(
        note: note,
        price: price,
        companyId: companyId,
        payingAmount: payingAmount,
        purchases: purchasesInvoice,
      );
      currentCompany = null;
      purchasesInvoice.clear();
      AddExistingProduct.payingController.clear();
      SelectPurchasesCompany.selectCustomerController.clear();
      changeToPurchasesInvoiceState();
      getCompanies();
    }
    emit(AddPurchaseSuccessState());
  }

  Future<void> navigateToCompanyAccount(CompanyModel company, context) async {
    currentCompany = company;
    PurchaseLocalDataSources purchaseLocalDataSources =
        PurchaseLocalDataSourceImplementation();
    List<PurchasesInvoice> companyInvoices =
        await purchaseLocalDataSources.getCompanyInvoices(company.id!);
    navigateTo(context, CompanyAccount(companyInvoices: companyInvoices));
  }

  Future<void> addAmountToCompany(
    CompanyModel company,
    double amount,
  ) async {
    PurchaseLocalDataSources purchaseLocalDataSources =
        PurchaseLocalDataSourceImplementation();
    purchaseLocalDataSources.addAmountToCompany(
      company,
      amount,
    );
    getCompanies();
    currentCompany!.deptAmount += amount;
    emit(AddAmountState());
  }

  Future<void> deleteCompany(CompanyModel company, context) async {
    if (company.deptAmount != 0) {
      showToast(
          context: context, msg: 'لا يمكنك حذف الشركة اذا لم يتم تصفير حسابها');
    } else {
      PurchaseLocalDataSources purchaseLocalDataSources =
          PurchaseLocalDataSourceImplementation();
      purchaseLocalDataSources.deleteCompany(company.id!);
    }
    emit(DeleteCompanySuccessState());
  }

  Future<void> deleteCompanyInvoices(context, int companyId) async {
    bool? insure =
        await insureDialog(context, 'سيتم حذف جميع الفواتير دون تغيير الرصيد!');
    PurchaseLocalDataSources purchaseLocalDataSources =
        PurchaseLocalDataSourceImplementation();
    if (insure == true) {
      purchaseLocalDataSources.deleteCompanyInvoices(companyId);
      getCompanies();
      emit(DeletePurchaseSuccessState());
    }
  }

  Future<void> addPurchase(
    int? productId,
    BuildContext context,
    int? catId,
  ) async {
    double buyingPrice =
        parseDouble(PurchaseProcessInfoWidget.buyingPriceController.text);
    double sellingPrice =
        parseDouble(PurchaseProcessInfoWidget.sellingPriceController.text);
    double buyingDollar =
        parseDouble(PurchaseProcessInfoWidget.buyingPriceDollarController.text);
    double sellingDollar =
        parseDouble(PurchaseProcessInfoWidget.dollarPriceController.text);
    double quantity =
        parseDouble(PurchaseProcessInfoWidget.quantityController.text);

    if (sellingDollar < buyingDollar ||
        (sellingDollar * buyingDollar == 0 &&
            sellingDollar + buyingDollar != 0)) {
      alertDialog(context, 'هناك خلل في الأسعار');
    } else if (sellingPrice < buyingPrice || sellingPrice > 7 * buyingPrice) {
      alertDialog(context, 'هناك خلل في الأسعار');
    } else {
      PurchaseModel purchaseModel = PurchaseModel(
        productId: productId,
        buyingDollarPrice: buyingDollar,
        quantity: quantity,
        buyingPrice: buyingPrice,
        sellingPrice: sellingPrice,
        productName: PurchaseProcessInfoWidget.productNameController.text,
        userName: currentUserName,
        dateAndTime: DateTime.now().toString(),
        dollarPrice: sellingDollar,
        package: int.tryParse(PurchaseProcessInfoWidget.packageController.text),
        barcodes: PurchasesCubit.get(context).barcodes,
        packagePrice: PurchaseProcessInfoWidget.packagePriceController.text.isNotEmpty
            ? parseDouble(PurchaseProcessInfoWidget.packagePriceController.text)
            : null,
      );
      try {
        if (invoiceState) {
          purchasesInvoice.add(purchaseModel);
          invoiceAmount = (invoiceAmount ?? 0) +
              (purchaseModel.buyingPrice * purchaseModel.quantity);
          // to add purchase to the purchases list
        } else {
          await PurchasesUseCases.addPurchaseUseCase(
            purchaseModel,
          ); // this will add tp products then purchases
        }
        if (productId != null) {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
        PurchaseProcessInfoWidget.quantityController.clear();
        PurchaseProcessInfoWidget.sellingPriceController.clear();
        PurchaseProcessInfoWidget.buyingPriceController.clear();
        PurchaseProcessInfoWidget.barcodeController.clear();
        PurchaseProcessInfoWidget.productNameController.clear();
        PurchaseProcessInfoWidget.packageController.clear();
        PurchaseProcessInfoWidget.dollarPriceController.clear();
        PurchaseProcessInfoWidget.buyingPriceDollarController.clear();
        barcodes = [];
        PurchaseProcessInfoWidget.packagePriceController.clear();
        PurchaseProcessInfoWidget.categoryId = null;
        PurchaseProcessInfoWidget.categoryNameController.clear();
      } catch (e) {
        if (context.mounted) {
          showToast(context: context, msg: 'may this product name is exists');
        }
      }
    }
    emit(AddPurchaseSuccessState());
  }

  Future<void> getPurchases() async {
    dates.clear();
    // this will add tp products then purchases
    purchases = (await PurchasesUseCases.getPurchasesUseCase()) ?? [];
    for (var element in purchases) {
      if (dates.isEmpty || dates.last != element.dateAndTime.substring(0, 10)) {
        dates.add(element.dateAndTime.substring(0, 10));
      }
    }
    emit(GetPurchasesSuccessState());
  }

  Future<void> getDayPurchases(String? date, BuildContext context) async {
    // this will add tp products then purchases
    purchases = await PurchasesUseCases.getDayPurchasesUseCase(
          date ?? DateTime.now().toString().substring(0, 10),
        ) ??
        [];
    emit(GetPurchasesSuccessState());
  }

  Future<void> navigateToPurchases(BuildContext context) async {
    await getDayPurchases(null, context);
    if (context.mounted) {
      navigateTo(
        context,
        PurchasesScreen(
          date: DateTime.now().toString().substring(0, 10),
          isOld: false,
        ),
      );
    }
  }

  Future<void> deletePurchase(
    PurchaseModel purchaseModel,
    BuildContext context,
  ) async {
    bool? insure =
        await insureDialog(context, 'هل انت متأكد انك تريد حذف هذه الفاتورة؟');
    if (insure == true) {
      await PurchasesUseCases.deletePurchaseUseCase(purchaseModel);
      await insertSystemLog(
        'DELETE_PURCHASE',
        'المنتج: ${purchaseModel.productName}، رقم الحركة: ${purchaseModel.id ?? ''}',
      );
    }
    emit(DeletePurchaseSuccessState());
  }

  Future<void> popPurchase(context) async {
    if (context.mounted) {
      Navigator.pop(context);
    }
    await getDayPurchases(null, context);
    PurchasesScreen.purchases = purchases;
  }

  Future<void> navigateToOldPurchases(
      {required BuildContext context, required String date}) async {
    await getDayPurchases(date.substring(0, 10), context);
    if (context.mounted) {
      navigateTo(context, PurchasesScreen(date: date, isOld: true));
    }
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

  Future<bool> checkName(String name, BuildContext context) async {
    bool validateName = await PurchasesUseCases.checkNameUseCase(name, context);
    emit(CheckValidateState());
    return validateName;
  }

  Future<void> removeBarcode(int index) async {
    // this will add tp products then purchases
    barcodes.removeAt(index);
    emit(ChangeBarcodeState());
  }
}

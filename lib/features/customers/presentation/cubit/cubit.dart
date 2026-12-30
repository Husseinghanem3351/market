import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/core/di/injection_container.dart';
import 'package:market/features/customers/data/data_sources/customers_local_data_source.dart';
import 'package:market/features/customers/data/models/payments_customer_model.dart';
import 'package:market/features/customers/presentation/cubit/states.dart';
import 'package:market/features/customers/presentation/screens/account_statement.dart';
import 'package:market/features/customers/presentation/screens/archived_account_statement.dart';
import 'package:market/features/sales/presentation/widgets/select_customer_widget.dart';
import 'package:market/features/sales/data/data_sources/invoices_local_data_source.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/use_cases.dart';
import 'package:market/global/widgets/show_toast.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../global/global.dart';
import '../../data/models/customer_model.dart';

class CustomerCubit extends Cubit<CustomerStates> {
  CustomerCubit() : super(CustomerInitState());

  static CustomerCubit get(context) => BlocProvider.of(context);
  List<CustomerModel> customers = [];
  CustomerModel? currentCustomer;
  List<PaymentsCustomerModel>? payments = [];
  List<InvoiceModel>? invoices = [];

  Future<void> addCustomer(CustomerModel customer, BuildContext context) async {
    int? id = await CustomersUseCases.addCustomersUseCase(customer);
    SelectCustomerWidget.selectCustomerController.text = customer.name;
    customer.id = id;
    if (context.mounted) {
      selectCustomer(customer, context);
    }
    emit(AddCustomerSuccessState());
    if (context.mounted) {
      SalesCubit.get(context).updateState();
    }
  }

  Future<void> selectCustomer(
      CustomerModel? customer, BuildContext context) async {
    if (customer != null) {
      CustomerModel? customerModel =
          await CustomersUseCases.getCustomerUseCase(customer.id!);
      currentCustomer = customerModel;
      getCustomerAccount(customer);
    } else {
      currentCustomer = null;
      SelectCustomerWidget.selectCustomerController.text = '';
    }
    emit(SelectCustomerSuccessState());
    if (context.mounted) {
      SalesCubit.get(context).updateState();
    }
  }

  Future<void> getCustomers() async {
    customers = await CustomersUseCases.getCustomersUseCase();
    emit(GetCustomerSuccessState());
  }

  Future<void> toggleCustomerAdmin(
      CustomerModel customer, BuildContext context) async {
    bool? insure;
    if (customer.isAdmin == false) {
      insure =
          await insureDialog(context, 'سيصبح المبيع لهذا الزبون بسعر التكلفة!');
    }
    if (insure == true || customer.isAdmin == true) {
      customer.isAdmin = !customer.isAdmin;
      await CustomersUseCases.updateCustomerUseCase(CustomerModel(
        name: customer.name,
        isAdmin: customer.isAdmin,
        id: customer.id,
        deptAmount: customer.deptAmount,
      ));
      await getCustomerAccount(customer);
      emit(EditCustomerSuccessState());
    }
  }

  Future<void> resetAccount(
      CustomerModel customer, BuildContext context, double price) async {
    bool? insuring = await insureDialog(context,
        'في حال الموافقة سوف يتم تسديد كامل حساب الزبون و حذف جميع الفواتير والدفعات');

    bool? insuringPrint = await insureDialog(context,
        'هل تريد طباعة كشف حساب للزبون؟ (علما انه لن تتمكن من الوصول الى الفواتير والمدفوعات بعد تصفية الحساب)');

    if (insuring == true) {
      if (context.mounted) {
        if (insuringPrint == true) {
          printInvoice(price, context);
        }
        await payDept(customer, customer.deptAmount!);
        await CustomersUseCases.resetAccountUseCase(customer);
        await getCustomerAccount(customer);
      }
    }
    emit(EditCustomerSuccessState());
  }

  Future<void> deleteCustomer(
      CustomerModel customer, BuildContext context) async {
    bool? insuring =
        await insureDialog(context, "هل انت متأكد أنك تريد حذف هذا الزبون؟");
    if (insuring == true) {
      if (customer.deptAmount == 0) {
        await CustomersUseCases.deleteCustomerUseCase(customer.id!);
        getCustomers();
      } else {
        if (context.mounted) {
          showToast(
              context: context,
              msg: ' لا يمكن حذف الزبون قبل ان يدفع كامل الحساب !!');
        }
      }
    }
    emit(DeleteCustomerSuccessState());
  }

  Future<void> payDept(CustomerModel customer, double deptAmount) async {
    customer.deptAmount = (customer.deptAmount ?? 0) - deptAmount;
    await sl<CustomersLocalDataSource>().payDept(deptAmount, customer);
    await CustomersUseCases.updateCustomerUseCase(customer);
    await getCustomerAccount(customer);
  }

  Future<void> deletePayCustomer(
      CustomerModel customer, PaymentsCustomerModel payment) async {

    customer.deptAmount = (customer.deptAmount ?? 0) + payment.payAmount;
    await sl<CustomersLocalDataSource>().deletePayCustomer(payment, customer);
    await CustomersUseCases.updateCustomerUseCase(customer);
    await getCustomerAccount(customer);
  }

  Future<void> deleteInvoice(InvoiceModel invoice, context, double price,
      CustomerModel customer) async {
    bool? insure =
        await insureDialog(context, 'هل انت متاكد انك تريد حذف هذه الفاتورة');
    if (insure == true) {
      await SalesUseCases.deleteInvoiceUseCase(invoice, price);
      customer.deptAmount = (customer.deptAmount ?? 0) - price;
      await CustomersUseCases.updateCustomerUseCase(customer);
      // invoices.remove(invoices.where((element) => element.id==id,).toList()[0]);
      await getCustomerInvoices(
        customer.id!,
      );
      emit(DeleteInvoiceSuccessState());
    }
  }

  Future<void> generateInvoice(
    double price,
    List<InvoiceModel> invoices,
      List<PaymentsCustomerModel>? payments,
  ) async {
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

    final data = await rootBundle.load('assets/images/images.png');
    final image = pw.MemoryImage(data.buffer.asUint8List());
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
                pw.Center(
                  child: pw.Column(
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
                ),
                ...invoices.map(
                  (invoice) {
                      return pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          invoice.dateAndTime.substring(0, 16),
                          style: pw.TextStyle(
                            font: ttf,
                            fontSize: 7,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        ...invoice.sales!.map(
                          (sale) {
                            return pw.Column(
                              children: [
                                pw.Row(
                                  mainAxisAlignment:
                                      pw.MainAxisAlignment.spaceBetween,
                                  children: [
                                    pw.Expanded(
                                      child: pw.Text(
                                        sale.productName,
                                        style: pw.TextStyle(
                                          font: ttf,
                                          fontSize: 8,
                                        ),
                                      ),
                                    ),
                                    pw.Text(
                                      sale.quantity.toString(),
                                      style: pw.TextStyle(
                                        font: ttf,
                                        fontSize: 8,
                                      ),
                                    ),
                                    pw.SizedBox(width: 20),
                                    pw.Text(
                                      sale.price.toString(),
                                      style: pw.TextStyle(
                                        font: ttf,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                                pw.Divider(
                                    height: 3,
                                    color: PdfColor.fromHex('#CCCCCC')),
                              ],
                            );
                          },
                        ),
                      ],
                    );

                  },
                ),
                pw.Text(
                  'الدفعات',
                  style: pw.TextStyle(
                    font: ttf,
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                ...?payments?.map(
                  (payment) {
                    return pw.Row(children: [
                      pw.Expanded(
                        child: pw.Text(
                          payment.payAmount.toString(),
                          style: pw.TextStyle(
                            font: ttf,
                            fontSize: 8,
                          ),
                        ),
                      ),
                      pw.Text(
                        payment.date,
                        style: pw.TextStyle(
                          font: ttf,
                          fontSize: 8,
                        ),
                      ),
                    ]);
                  },
                ),
                pw.SizedBox(height: 30),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('الاجمالي: ',
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
                        pw.Text((price).toString(),
                            style: pw.TextStyle(font: ttf, fontSize: 10)),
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
                      font: ttf,
                      fontSize: 7,
                    ),
                  ),
                ),
              ],
            ),
          );
          return pdf.save();
        });
  }

  void printInvoice(
    double price,
    context,
  ) async {
    if (double.parse(price.toString()) != 0) {
      await generateInvoice(price, invoices!,payments);
    }
  }

  void printDateInvoices(double price,context,DateTime date) async {
    List<InvoiceModel> dateInvoices=invoices!.where((element) => DateTime.parse(element.dateAndTime).isAfter(date),).toList();
    List<PaymentsCustomerModel> datePayments=payments!.where((element) => DateTime.parse(element.date).isAfter(date),).toList();
    if(double.parse(price.toString())!=0){
      await generateInvoice(price, dateInvoices, datePayments);
    }
  }

  Future<void> getCustomerAccount(CustomerModel customer) async {
    currentCustomer = await CustomersUseCases.getCustomerUseCase(customer.id!);
    payments = await sl<CustomersLocalDataSource>().getPayingCustomer(customer.id!);
    await getCustomerInvoices(customer.id!);
  }

  Future<void> navigateToAccountStatement(
    CustomerModel customer,
    BuildContext context,
  ) async {
    await getCustomerAccount(customer);
    if (context.mounted) {
      navigateTo(context, const AccountStatement());
    }

    emit(GetCustomerSuccessState());
  }
  Future<void> navigateToArchivedAccountStatement(
    CustomerModel customer,
    BuildContext context,
  ) async {
    currentCustomer = await CustomersUseCases.getCustomerUseCase(customer.id!);
    payments = await sl<CustomersLocalDataSource>()
        .getArchivedPayingCustomer(customer.id!);
    invoices = await sl<CustomersLocalDataSource>()
        .getArchivedCustomerInvoices(customer.id!);
    if (context.mounted) {
      navigateTo(
        context,
        ArchivedAccountStatement(customerModel: customer),
      );
    }

    emit(GetCustomerSuccessState());
  }

  Future<void> getCustomerInvoices(int id) async {
    invoices = await sl<InvoicesLocalDataSource>().getCustomerInvoice(id);
    emit(GetCustomerInvoicesSuccessState());
  }

  Future<void> updateCustomerInvoices(CustomerModel customer) async {
    await sl<InvoicesLocalDataSource>().updateCustomerPrices(customer.id!);
    getCustomerAccount(customer);
  }
}

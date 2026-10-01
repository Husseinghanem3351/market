import 'dart:convert';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/core/widgets/barcode_scanner_listener.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/customers/presentation/widgets/add_customer_dialog.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/screens/required_quantity_products.dart';
import 'package:market/features/purchase/presentation/screens/add_existing_products.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/widgets/sale_invoice_widget.dart';
import 'package:market/features/sales/presentation/widgets/search_by_name_widget.dart';
import 'package:market/features/sales/presentation/widgets/search_widget.dart';
import 'package:market/features/sales/presentation/widgets/select_customer_widget.dart';
import 'package:market/global/global.dart';
import 'package:market/global/global_methods.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key, this.customerId});

  final int? customerId;
  static TextEditingController searchController = TextEditingController();
  static TextEditingController searchCustomerController =
      TextEditingController();
  static TextEditingController searchByNAmeController = TextEditingController();
  static TextEditingController discountController =
      TextEditingController(text: discount.toString());
  static TextEditingController payDeptController =
      TextEditingController(text: payDept.toString());
  static FocusNode focusNode = FocusNode();
  static double price = 0;
  static double discount = 0;
  static double payDept = 0;
  static Size size = const Size(0, 0);

  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return BlocConsumer<SalesCubit, SalesStates>(
      listener: (context, state) {},
      builder: (context, state) => KeyboardListener(
        focusNode: FocusNode(),
        onKeyEvent: (value) {
          if (value is KeyDownEvent) {
            if (value.logicalKey.keyId == 4294969349) {
              SalesCubit.get(context).addInvoice(
                  CustomerCubit.get(context).currentCustomer, context);
              SalesScreen.payDeptController.clear();
              SalesScreen.discountController.clear();
              SalesScreen.focusNode.requestFocus();
            }
            if (value.logicalKey.keyId == 4294969347) {
              SalesCubit.get(context).printInvoice(
                price,
                context,
                SalesCubit.get(context).sales,
                CustomerCubit.get(context).currentCustomer,
                discount,
                false,
                CustomerCubit.get(context).currentCustomer?.deptAmount ?? 0,
              );
              SalesScreen.payDeptController.clear();
              SalesScreen.discountController.clear();
              SalesScreen.focusNode.requestFocus();
            }
          }
        },
        child: BarcodeScannerListener(
          onBarcodeScanned: (barcode) {
            SalesCubit.get(context).searchProduct(
              barcode,
              CustomerCubit.get(context).currentCustomer?.isAdmin ?? false,
            );
          },
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              appBar: AppBar(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0F172A),
                elevation: 1,
                surfaceTintColor: Colors.white,
                shadowColor: Colors.black12,
                leading: IconButton(
                  onPressed: () {
                    if (SalesCubit.get(context).sales.isNotEmpty) {
                      alertDialog(
                          context, 'قم بحفظ الفاتورة اولا او افتح نافذة جديدة');
                    } else {
                      Navigator.pop(context);
                    }
                    CustomerCubit.get(context).selectCustomer(null, context);
                  },
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
                ),
                title: Text(
                  marketName ?? 'نقطة البيع الكاشير',
                  style: const TextStyle(
                    color: Color(0xFF0D9488),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                actions: [
                  SearchWidget(
                    isAdminCustomer:
                        CustomerCubit.get(context).currentCustomer?.isAdmin ?? false,
                  ),
                  const SearchByNameWidget(),
                  const SelectCustomerWidget(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D9488),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        addCustomerDialog(context);
                      },
                      icon: const Icon(Icons.person_add, size: 18),
                      label: const Text('إضافة زبون'),
                    ),
                  ),
                  if (isUserAdmin) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD97706),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () async {
                          await ProductsCubit.get(context)
                              .getRequiredAndWrongQuantityProducts();
                          if (context.mounted) {
                            navigateTo(
                                context,
                                RequiredQuantityProducts(
                                  products: ProductsCubit.get(context)
                                          .requiredQuantityProducts ??
                                      [],
                                ));
                          }
                        },
                        icon: const Icon(Icons.warning_amber, size: 18),
                        label: const Text('الكميات الناقصة'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          navigateTo(
                            context,
                            const AddExistingProduct(),
                          );
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('إضافة منتج'),
                      ),
                    ),
                  ],
                  IconButton(
                    tooltip: 'فتح نافذة كاشير جديدة',
                    onPressed: () async {
                      final window = await WindowController.create(
                        WindowConfiguration(
                          hiddenAtLaunch: true,
                          arguments: jsonEncode({
                            'type': 'user',
                            'user': currentUserName,
                            'customerId':
                                customerId != null ? customerId! + 1 : 1
                          }),
                        ),
                      );
                      await window.show();
                    },
                    icon: const Icon(Icons.open_in_new, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              body: SaleInvoiceWidget(
                isAdminCustomer:
                    CustomerCubit.get(context).currentCustomer?.isAdmin ?? false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

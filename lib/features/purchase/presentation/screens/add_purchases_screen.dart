import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import 'package:market/global/widgets/default_button.dart';
import '../widgets/purchase_process_info_widget.dart';

class AddPurchasesScreen extends StatelessWidget {
  const AddPurchasesScreen({super.key, this.productModel});

  final ProductModel? productModel;

  static var formKey = GlobalKey<FormState>();
  static FocusNode focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PurchasesCubit, PurchaseStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  PurchaseProcessInfoWidget.sellingPriceController.clear();
                  PurchaseProcessInfoWidget.buyingPriceController.clear();
                  PurchaseProcessInfoWidget.buyingPriceDollarController.clear();
                  PurchaseProcessInfoWidget.quantityController.clear();
                  PurchaseProcessInfoWidget.productNameController.clear();
                  PurchaseProcessInfoWidget.dollarPriceController.clear();
                  PurchaseProcessInfoWidget.packageController.clear();
                  PurchaseProcessInfoWidget.packagePriceController.clear();
                  PurchaseProcessInfoWidget.barcodeController.clear();
                  PurchasesCubit.get(context).barcodes = [];
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back,
                ),
              ),
              actions: [
                if (productModel != null)
                  DefaultButton(
                    color: Colors.redAccent.withValues(alpha: 0.8),
                    onPressed: () {
                      PurchaseProcessInfoWidget.sellingPriceController.text =
                          productModel!.sellingPrice.toString();
                      PurchaseProcessInfoWidget.buyingPriceController.text =
                          productModel!.buyingPrice.toString();
                      PurchaseProcessInfoWidget
                              .buyingPriceDollarController.text =
                          productModel!.buyingDollarPrice?.toString() ?? '';
                      PurchaseProcessInfoWidget.dollarPriceController.text =
                          productModel!.dollarPrice?.toString() ?? '';
                      PurchaseProcessInfoWidget.packageController.text =
                          productModel!.packageQuantity?.toString() ?? '';
                      PurchaseProcessInfoWidget.packagePriceController.text =
                          productModel!.packagePrice?.toString() ?? '';
                      PurchaseProcessInfoWidget.quantityController.text =
                          productModel!.packageQuantity?.toString() ?? '';
                    },
                    textBtn: 'نفس عملية الشراء السابقة',
                  ),
              ],
            ),
            body: Form(
              key: formKey,
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: PurchaseProcessInfoWidget(
                      productModel: productModel,
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        const Text('إظهار الباركودات'),
                        IconButton(
                            onPressed: () {
                              PurchasesCubit.get(context).showBarcodeList();
                            },
                            icon: Icon(
                                !PurchasesCubit.get(context).showBarcodesVisible
                                    ? Icons.arrow_drop_down
                                    : Icons.arrow_drop_up)),
                        if (PurchasesCubit.get(context).showBarcodesVisible)
                          Expanded(
                            child: ListView.builder(
                              itemCount:
                                  PurchasesCubit.get(context).barcodes.length,
                              itemBuilder: (context, index) => Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Colors.grey.withOpacity(.2),
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Row(
                                    children: [
                                      IconButton(
                                          onPressed: () {
                                            PurchasesCubit.get(context)
                                                .removeBarcode(index);
                                          },
                                          icon: const Icon(Icons.delete)),
                                      Text(
                                        PurchasesCubit.get(context)
                                            .barcodes[index],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

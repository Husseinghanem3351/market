import 'package:flutter/material.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/screens/edit_product.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';

class ProductWidget extends StatelessWidget {
  const ProductWidget({super.key, required this.productModel, this.isCat});

  final ProductModel productModel;
  final bool? isCat;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;
    return InkWell(
      onDoubleTap: () {
        ProductsCubit.get(context)
            .navigateToProductOperation(productModel.id!, context);
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.blueGrey.withOpacity(.2),
          ),
          child: Row(
            mainAxisAlignment: isCat == true
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.start,
            children: [
              SizedBox(
                width: isCat != true ? (width - 16) / 9 : null,
                child: Text(productModel.name),
              ),
              SizedBox(
                width: isCat != true ? (width - 16) / 9 : null,
                child: Text(
                  '${productModel.sellingPrice}',
                ),
              ),
              SizedBox(
                width: isCat != true ? (width - 16) / 9 : null,
                child: Text(
                  '${productModel.buyingPrice}',
                ),
              ),
              SizedBox(
                width: isCat != true ? (width - 16) / 9 : null,
                child: Text(
                  '${productModel.dollarPrice ?? ''}',
                ),
              ),
              if (isCat != true) ...[
                SizedBox(
                  width: (width - 16) / 9,
                  child: Text(
                    '${productModel.buyingDollarPrice ?? ''}',
                  ),
                ),
                SizedBox(
                  width: (width - 16) / 9,
                  child: Text(
                    '${productModel.packageQuantity ?? ''}',
                  ),
                ),
                SizedBox(
                  width: (width - 16) / 9,
                  child: Text(
                    '${productModel.packagePrice ?? ''}',
                  ),
                ),
                Text('${productModel.quantity}'),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    ProductsCubit.get(context).barcodes =
                        productModel.barcodes ?? [];
                    navigateTo(
                      context,
                      EditProduct(
                        productModel: productModel,
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit),
                ),
                if(productModel.barcodes!=null&&productModel.barcodes!.isNotEmpty)
                DefaultButton(onPressed: () {
                  ProductsCubit.get(context).printBarcode(productModel.barcodes![0], productModel.name);
                },
                  textBtn: 'طباعة الباركود',
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}

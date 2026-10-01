import 'package:flutter/material.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import '../../../../global/global_methods.dart';

class RequiredProductWidget extends StatelessWidget {
  const RequiredProductWidget({super.key, required this.productModel,});

  final ProductModel productModel;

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
               mainAxisAlignment:  MainAxisAlignment.start,
            children: [
              SizedBox(
                width: (width - 16) / 8 ,
                child: Text(productModel.name),
              ),
              SizedBox(
                width: (width - 16) / 9 ,
                child: Text(
                  '${productModel.sellingPrice}',
                ),
              ),
              SizedBox(
                width: (width - 16) / 9 ,
                child: Text(
                  '${productModel.buyingPrice}',
                ),
              ),
              SizedBox(
                width: (width - 16) / 9 ,
                child: Text(
                  '${productModel.dollarPrice ?? ''}',
                ),
              ),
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
                    editProductDialog(context, productModel);
                  },
                  icon: const Icon(Icons.edit),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


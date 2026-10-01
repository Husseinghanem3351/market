import 'package:flutter/material.dart';
import 'package:market/features/products/data/models/product_operation_model.dart';

class ProductOperationWidget extends StatelessWidget {
  const ProductOperationWidget({super.key,required this.productOperationModel});
  final ProductOperationModel productOperationModel;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      color: productOperationModel.operationType == 'sell'
          ? Colors.blueGrey.withOpacity(.3)
          : Colors.white,
      child: Column(
        children: [
          Text(productOperationModel.operationType != 'sell'
              ? 'شراء'
              : 'بيع'),
          if (productOperationModel.date != null)
            Row(
              children: [
                const Text('التاريخ'),
                const SizedBox(
                  width: 50,
                ),
                Text(productOperationModel.date!),
              ],
            ),
          Row(
            children: [
              const Text('الكمية'),
              const SizedBox(
                width: 50,
              ),
              Text('${productOperationModel.quantity}'),
            ],
          ),
          Row(
            children: [
              const Text('السعر'),
              const SizedBox(
                width: 50,
              ),
              Text('${productOperationModel.price}'),
            ],
          ),
          Row(
            children: [
              const Text('الاسم'),
              const SizedBox(
                width: 50,
              ),
              Text(productOperationModel.name),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/sales/data/models/sale_model.dart';

class InvoiceCustomer extends StatelessWidget {
  const InvoiceCustomer({
    super.key,
    required this.invoiceModel,
    required this.customerModel,
    this.readOnly = false,
  });

  final InvoiceModel invoiceModel;
  final CustomerModel customerModel;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.blueGrey.withOpacity(.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text(invoiceModel.dateAndTime.substring(0, 16)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الاسم'),
                const Text('الكمية'),
                const Text('السعر'),
                if (!readOnly)
                  IconButton(
                    onPressed: () {
                      CustomerCubit.get(context).deleteInvoice(invoiceModel,
                          context, invoiceModel.price, customerModel);
                    },
                    icon: const Icon(
                      Icons.delete,
                    ),
                  ),
              ],
            ),
            Column(
              children: List<Widget>.generate(
                invoiceModel.sales?.length ?? 0,
                (index) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(invoiceModel.sales![index].productName),
                      Text('${invoiceModel.sales![index].quantity}'),
                      Text('${invoiceModel.sales![index].price}'),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الاجمالي'),
                Text(
                  '${invoiceModel.price}',
                  style: const TextStyle(
                    fontSize: 17,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الحسم'),
                Text(
                  '${invoiceModel.discount}',
                  style: const TextStyle(
                    fontSize: 17,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
            if (invoiceModel.status == 'paid') const Icon(Icons.check),
          ],
        ),
      ),
    );
  }
}

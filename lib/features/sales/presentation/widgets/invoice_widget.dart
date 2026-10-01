import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/cubit/states.dart';
import 'package:market/global/widgets/default_button.dart';

class InvoiceWidget extends StatelessWidget {
  const InvoiceWidget({
    super.key,
    required this.invoiceModel,
    required this.returnInvoices,
    required this.isToday,
  });

  final InvoiceModel invoiceModel;

  final bool returnInvoices;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;
    return BlocConsumer<SalesCubit, SalesStates>(
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.blueGrey.withValues(alpha: .4),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      invoiceModel.dateAndTime.substring(0, 16),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (invoiceModel.customerName != null)
                      Text(
                        invoiceModel.customerName!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: width / 6, child: const Text('الاسم')),
                  SizedBox(width: width / 6, child: const Text('الكمية')),
                  SizedBox(width: width / 6, child: const Text('السعر')),
                  const Spacer(),
                  if (!returnInvoices )
                    IconButton(
                      onPressed: () {
                        SalesCubit.get(context).deleteInvoice(
                          invoiceModel,
                          context,
                          invoiceModel.price,
                        );
                      },
                      icon: const Icon(
                        Icons.delete,
                      ),
                    ),
                  DefaultButton(
                    onPressed: () {
                      SalesCubit.get(context).printInvoice(
                        invoiceModel.price + invoiceModel.discount,
                        context,
                        invoiceModel.sales!,
                        null,
                        invoiceModel.discount,
                        true,
                        0,
                      );
                    },
                    textBtn: 'طباعة الفاتورة',
                  )
                ],
              ),
              Column(
                children: List<Widget>.generate(
                  invoiceModel.sales?.length ?? 0,
                  (index) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                            width: width / 6,
                            child:
                                Text(invoiceModel.sales![index].productName)),
                        SizedBox(
                            width: width / 6,
                            child:
                                Text('${invoiceModel.sales![index].quantity}')),
                        SizedBox(
                            width: width / 6,
                            child: Text('${invoiceModel.sales![index].price}')),
                        const Spacer(),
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
            ],
          ),
        ),
      ),
      listener: (context, state) {},
    );
  }
}

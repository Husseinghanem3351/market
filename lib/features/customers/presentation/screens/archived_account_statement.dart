import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/customers/presentation/cubit/states.dart';
import 'package:market/features/customers/presentation/widgets/invoice_customer.dart';
import 'package:market/global/widgets/separator.dart';

class ArchivedAccountStatement extends StatelessWidget {
  final CustomerModel customerModel;
  const ArchivedAccountStatement({super.key, required this.customerModel});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<CustomerCubit, CustomerStates>(
        listener: (context, state) {},
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(
                Icons.arrow_back,
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(CustomerCubit.get(context).currentCustomer!.name),
                const Text('(الأرشيف)'),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ListView(
              children: [
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'الفواتير المؤرشفة',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (CustomerCubit.get(context).invoices!.isEmpty)
                  const Center(child: Text('لا توجد فواتير مؤرشفة'))
                else
                  ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder: (context, index) => InvoiceCustomer(
                      customerModel: customerModel,
                      readOnly: true,
                      invoiceModel: CustomerCubit.get(context).invoices![index],
                    ),
                    separatorBuilder: (context, index) => const SizedBox(
                      height: 10,
                    ),
                    itemCount: CustomerCubit.get(context).invoices!.length,
                  ),
                const SizedBox(
                  height: 40,
                ),
                const Center(
                  child: Text(
                    'المدفوعات المؤرشفة',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                if (CustomerCubit.get(context).payments!.isEmpty)
                  const Center(child: Text('لا توجد مدفوعات مؤرشفة'))
                else
                  ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder: (context, index) => Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              CustomerCubit.get(context).payments![index].date),
                          Text(
                              '${CustomerCubit.get(context).payments![index].payAmount}'),
                        ],
                      ),
                    ),
                    separatorBuilder: (context, index) => const Separator(),
                    itemCount: CustomerCubit.get(context).payments!.length,
                  ),
                const SizedBox(
                  height: 100,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

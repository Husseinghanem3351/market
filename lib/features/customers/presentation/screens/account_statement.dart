import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/customers/presentation/cubit/states.dart';
import 'package:market/features/customers/presentation/widgets/invoice_customer.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/separator.dart';

class AccountStatement extends StatelessWidget {
  const AccountStatement({
    super.key,
  });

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
                CustomerCubit.get(context).currentCustomer = null;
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
                Text(
                    '${CustomerCubit.get(context).currentCustomer!.deptAmount}'),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15)),
                  child: Row(
                    children: [
                      const Text('البيع بسعر التكلفة'),
                      Switch(
                        value:
                            CustomerCubit.get(context).currentCustomer!.isAdmin,
                        onChanged: (value) {
                          CustomerCubit.get(context).toggleCustomerAdmin(
                              CustomerCubit.get(context).currentCustomer!,
                              context);
                        },
                        activeThumbColor: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
              if (!CustomerCubit.get(context).currentCustomer!.isAdmin)
                DefaultButton(
                  onPressed: () {
                    CustomerCubit.get(context).updateCustomerInvoices(
                        CustomerCubit.get(context).currentCustomer!);
                  },
                  textBtn: 'تحديث أسعار الزبون',
                ),
              DefaultButton(
                onPressed: () {
                  CustomerCubit.get(context).resetAccount(
                      CustomerCubit.get(context).currentCustomer!,
                      context,
                      CustomerCubit.get(context).currentCustomer!.deptAmount ??
                          0);
                },
                textBtn: 'تصفية الحساب',
              ),
              DefaultButton(
                onPressed: () {
                  CustomerCubit.get(context).printInvoice(
                    CustomerCubit.get(context).currentCustomer!.deptAmount!,
                    context,
                  );
                },
                textBtn: 'طباعة',
              ),
              DefaultButton(
                onPressed: () {
                  payDeptDialog(
                      context, CustomerCubit.get(context).currentCustomer!);
                },
                textBtn: 'تسديد دفعة',
              ),
            ],
          ),
          body: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'الدفعات',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ListView.separated(
                          itemBuilder: (context, index) => Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(CustomerCubit.get(context)
                                    .payments![index]
                                    .date),
                                Text(
                                    '${CustomerCubit.get(context).payments![index].payAmount}'),
                                IconButton(
                                  onPressed: () {
                                    CustomerCubit.get(context)
                                        .deletePayCustomer(
                                            CustomerCubit.get(context)
                                                .currentCustomer!,
                                            CustomerCubit.get(context)
                                                .payments![index]);
                                  },
                                  icon: const Icon(Icons.delete),
                                )
                              ],
                            ),
                          ),
                          separatorBuilder: (context, index) =>
                              const Separator(),
                          itemCount:
                              CustomerCubit.get(context).payments?.length ?? 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'الفواتير',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ListView.separated(
                          itemBuilder: (context, index) => InvoiceCustomer(
                            invoiceModel:
                                CustomerCubit.get(context).invoices![index],
                            customerModel:
                                CustomerCubit.get(context).currentCustomer!,
                          ),
                          separatorBuilder: (context, index) =>
                              const Separator(),
                          itemCount:
                              CustomerCubit.get(context).invoices?.length ?? 0,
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
  }
}

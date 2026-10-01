import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';

import '../../../customers/presentation/cubit/cubit.dart';
import '../../../customers/presentation/cubit/states.dart';

class SelectCustomerWidget extends StatelessWidget {
  const SelectCustomerWidget({super.key});
  static TextEditingController selectCustomerController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerCubit, CustomerStates>(
      builder: (context, state) => DropdownMenu(
        menuHeight: SalesScreen.size.height / 4,
        controller: selectCustomerController,
        width: SalesScreen.size.width / 5,
        hintText: 'ادخل اسم الزبون',
        initialSelection: CustomerCubit.get(context).currentCustomer,
        dropdownMenuEntries: [
          const DropdownMenuEntry(label: '', value: null),
          ...List.generate(
            CustomerCubit.get(context).customers.length,
            (index) => DropdownMenuEntry(
              value: CustomerCubit.get(context).customers[index],
              label: CustomerCubit.get(context).customers[index].name,
            ),
          ),
        ],
        onSelected: (value) {
          CustomerCubit.get(context).selectCustomer(value, context);
          SalesScreen.focusNode.requestFocus();
        },
      ),
      listener: (context, state) {},
    );
  }
}

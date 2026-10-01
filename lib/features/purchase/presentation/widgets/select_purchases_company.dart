import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';

class SelectPurchasesCompany extends StatelessWidget {
  const SelectPurchasesCompany({super.key});
  static TextEditingController selectCustomerController=TextEditingController();
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PurchasesCubit,PurchaseStates>(
      builder:(context, state) =>  DropdownMenu(
        menuHeight: 300,
        controller: selectCustomerController ,
        width: 250,
        hintText: 'ادخل اسم الشركة',
        initialSelection: PurchasesCubit.get(context).currentCompany,
        dropdownMenuEntries:[
          ...List.generate(
            PurchasesCubit.get(context).companies.length,
                (index) => DropdownMenuEntry(
              value:
              PurchasesCubit.get(context).companies[index],
              label:
              PurchasesCubit.get(context).companies[index].name,
            ),
          ),],
        onSelected: (value) {
          PurchasesCubit.get(context).selectCompany(value,context);
          SalesScreen.focusNode.requestFocus();
        },
      ) ,
      listener: (context, state) {
      },
    );
  }
}

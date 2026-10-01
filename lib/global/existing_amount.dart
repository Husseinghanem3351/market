import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/cubit/states.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

import 'flutter_secure_storage.dart';

double? existingAmount;

Future<void> addPreviousAmountDialog(context)async{
    return showDialog(
        context: context,
        builder: (context) {
          TextEditingController amountController =
          TextEditingController();
          var textKey = GlobalKey<FormState>();
          return BlocConsumer<SalesCubit, SalesStates>(
            builder: (context, state) => Form(
              key: textKey,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: SimpleDialog(
                  title: const Text('اضافة مبلغ سابق'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: DefaultFormField(
                        validator: (p0) {
                          if (p0!.isEmpty) {
                            return 'this field should not empty';
                          }
                          return null;
                        },
                        controller: amountController,
                        labelText: 'المبلغ',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DefaultButton(
                            onPressed: () async {
                              String? amountVal= await SecureStorage.readValue('existingAmount');
                              double? amount=double.tryParse(amountVal??'')??0;
                              amount=amount + (double.tryParse(amountController.text)??0);
                              if (textKey.currentState!.validate()) {
                                await SecureStorage.writeValue(
                                  key: 'existingAmount',
                                  value: amount.toString(),
                                );
                                existingAmount=amount;
                                if (context.mounted) {
                                  Navigator.of(context).pop(false);
                                }
                              }
                            },

                            textBtn: 'حفظ',
                          ),
                          DefaultButton(
                            onPressed: () {
                              amountController.clear();
                              Navigator.of(context).pop(false);
                            },
                            textBtn: 'الغاء',
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            listener: (context, state) {},
          );
        });
}

Future<void> addExistingAmount (double amount)async{
  String? previousValue=await  SecureStorage.readValue('existingAmount');
  double previousAmount= double.tryParse(previousValue??'')??0;
  await SecureStorage.writeValue(key: 'existingAmount', value: (previousAmount+amount).toString());
}

Future<void> minExistingAmount (double amount)async{
  String? previousValue=await  SecureStorage.readValue('existingAmount');
  double previousAmount= double.tryParse(previousValue??'')??0;
  await SecureStorage.writeValue(key: 'existingAmount', value: (previousAmount-amount).toString());
}

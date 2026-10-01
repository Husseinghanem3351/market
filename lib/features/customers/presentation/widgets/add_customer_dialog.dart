import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/customers/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';

import '../../../../global/widgets/default_button.dart';
import '../../../../global/widgets/default_text_form_field.dart';

Future<void> addCustomerDialog(context) async {
  return showDialog(
    context: context,
    builder: (context) {
      TextEditingController nameController = TextEditingController();
      var textKey = GlobalKey<FormState>();
      return BlocConsumer<CustomerCubit, CustomerStates>(
        builder: (context, state) => Form(
          key: textKey,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SimpleDialog(
              title: const Text('ادخل اسم الزبون'),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: DefaultFormField(
                    onFieldSubmitted: (p0) async {
                      if (textKey.currentState!.validate()) {
                        CustomerCubit.get(context).addCustomer(
                          CustomerModel(
                            name: nameController.text,
                            isAdmin: false,
                          ),
                          context,
                        );
                        nameController.clear();
                        if (context.mounted) {
                          Navigator.of(context).pop(false);
                        }

                        SalesScreen.focusNode.requestFocus();
                      }
                    },
                    validator: (p0) {
                      if (p0!.isEmpty) {
                        return 'this field should not empty';
                      }
                      return null;
                    },
                    controller: nameController,
                    labelText: 'الاسم',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DefaultButton(
                        onPressed: () async {
                          if (textKey.currentState!.validate()) {
                            CustomerCubit.get(context).addCustomer(
                              CustomerModel(
                                name: nameController.text,
                                isAdmin: false,
                              ),
                              context
                            );
                            nameController.clear();
                            if (context.mounted) {
                              Navigator.of(context).pop(false);
                            }
                            SalesScreen.focusNode.requestFocus();
                          }
                        },
                        textBtn: 'حفظ',
                      ),
                      DefaultButton(
                        onPressed: () {
                          nameController.clear();
                          Navigator.of(context).pop(false);
                          SalesScreen.focusNode.requestFocus();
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
    },
  );
}

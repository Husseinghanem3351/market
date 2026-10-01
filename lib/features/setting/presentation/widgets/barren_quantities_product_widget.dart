import 'package:flutter/material.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/setting/presentation/screens/barren.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

class BarrenQuantitiesProductWidget extends StatelessWidget {
  const BarrenQuantitiesProductWidget({
    super.key,
    required this.barrenModel,
    required this.nextFocus,
    required this.focusNode,
  });

  final BarrenModel barrenModel;
  final void Function() nextFocus;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    var formKey = GlobalKey<FormState>();
    TextEditingController newQuantityController = TextEditingController(
        text: barrenModel.productModel.quantity.toString());
    return Form(
      key: formKey,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
              color: Colors.red.withOpacity(.4),
              borderRadius: BorderRadius.circular(10)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(barrenModel.productModel.name),
              Text(
                '${barrenModel.productModel.quantity}',
              ),
              SizedBox(
                width: 200,
                child: DefaultFormField(
                  focusNode: focusNode,
                  controller: newQuantityController,
                  validator: (p0) {
                    if (p0!.isEmpty) {
                      return 'this field should not be empty';
                    }
                    return null;
                  },
                  onFieldSubmitted: (t) {
                    if (formKey.currentState!.validate()) {
                      barrenModel.isEqual = false;
                      barrenModel.isUnAvailable = false;
                      barrenModel.isEdited = true;
                      ProductsCubit.get(context).makeProductEditedInBarren(
                        barrenModel.productModel,
                        double.parse(newQuantityController.text),
                      );
                      barrenModel.productModel.quantity=double.parse(newQuantityController.text);
                      nextFocus();
                    }
                  },
                ),
              ),
              DefaultButton(
                onPressed: () async {
                  bool? insuring = await ProductsCubit.get(context)
                      .makeProductRemovedInBarren(
                          barrenModel.productModel, context);
                  if (insuring == true) {
                    barrenModel.isEqual = false;
                    barrenModel.isEdited = false;
                    barrenModel.isUnAvailable = true;
                    if (context.mounted) {
                      ProductsCubit.get(context).makeProductEqualInBarren();
                    }
                  }
                },
                textBtn: 'غير متوفر',
              ),
              if (barrenModel.isEqual)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                ),
              if (barrenModel.isUnAvailable)
                const Icon(
                  Icons.highlight_remove_outlined,
                  color: Colors.red,
                ),
              if (barrenModel.isEdited)
                const Text(
                  'تم التعديل',
                  style: TextStyle(color: Colors.green),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

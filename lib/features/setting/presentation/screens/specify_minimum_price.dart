import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../global/flutter_secure_storage.dart';
import '../../../../global/global.dart';
import '../../../../global/widgets/default_button.dart';
import '../../../../global/widgets/default_text_form_field.dart';
import '../../../products/presentation/cubit/cubit.dart';
import '../../../products/presentation/cubit/states.dart';

Future<void> storeMinimumPrice(context, bool change) async {
  if (change == false) {
    String? minimumPriceValue = await SecureStorage.readValue(
      'minimumPrice',
    );
    if (minimumPriceValue != null) {
      minimumPrice = double.tryParse(minimumPriceValue);
    }
  }
  if (minimumPrice == null || change) {
    return showDialog(
        context: context,
        builder: (context) {
          TextEditingController minimumPriceController =
              TextEditingController(text: minimumPrice?.toString() ?? '500');
          var textKey = GlobalKey<FormState>();
          return BlocConsumer<ProductsCubit, ProductsStates>(
            builder: (context, state) => Form(
              key: textKey,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Dialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: SizedBox(
                      width: 400,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor:
                                const Color(0xFF059669).withValues(alpha: 0.1),
                            child: const Icon(Icons.monetization_on,
                                color: Color(0xFF059669), size: 30),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'تحديد أصغر فئة نقدية متداولة',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'سيقوم النظام بتقريب أسعار الفواتير لأقرب مضاعف لهذه الفئة (مثال: 500 ل.س)',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          DefaultFormField(
                            validator: (p0) {
                              if (p0 == null || p0.trim().isEmpty) {
                                return 'يرجى إدخال أصل أصغر فئة نقدية';
                              }
                              return null;
                            },
                            controller: minimumPriceController,
                            labelText: 'أصغر فئة نقدية (ل.س)',
                            hintText: 'أدخل الفئة النقدية...',
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: DefaultButton(
                                  color: const Color(0xFF059669),
                                  onPressed: () async {
                                    if (textKey.currentState!.validate()) {
                                      await SecureStorage.writeValue(
                                        key: 'minimumPrice',
                                        value: minimumPriceController.text,
                                      );
                                      minimumPrice = double.tryParse(
                                          minimumPriceController.text);
                                      minimumPriceController.clear();
                                      if (context.mounted) {
                                        Navigator.of(context).pop(false);
                                      }
                                    }
                                  },
                                  textBtn: 'حفظ التغييرات',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DefaultButton(
                                  color: Colors.grey.shade600,
                                  onPressed: () {
                                    minimumPriceController.clear();
                                    Navigator.of(context).pop(false);
                                  },
                                  textBtn: 'إلغاء',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            listener: (context, state) {},
          );
        });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/customers/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';
import '../../../../global/widgets/default_text_form_field.dart';
import '../../../customers/presentation/cubit/cubit.dart';
import '../cubit/cubit.dart';

class SaveInvoiceButton extends StatelessWidget {
  const SaveInvoiceButton({super.key, required this.isReturn});

  final bool isReturn;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerCubit, CustomerStates>(
      listener: (context, state) {},
      builder: (context, state) => Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Row(
          children: [
            if (CustomerCubit.get(context).currentCustomer != null &&
                !isReturn) ...[
              SizedBox(
                width: SalesScreen.size.width / 7,
                child: DefaultFormField(
                  onChanged: (p0) {
                    SalesScreen.payDept = p0.isEmpty ? 0 : double.parse(p0);
                  },
                  textInputType: TextInputType.number,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onFieldSubmitted: (p0) {
                    SalesScreen.focusNode.requestFocus();
                  },
                  controller: SalesScreen.payDeptController,
                  hintText: 'أدخل الدفعة المستلمة...',
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0D9488),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  side: const BorderSide(color: Color(0xFF0D9488)),
                ),
                onPressed: () {
                  CustomerCubit.get(context).printInvoice(
                      CustomerCubit.get(context).currentCustomer?.deptAmount ??
                          0,
                      context);
                  SalesScreen.discountController.clear();
                  SalesScreen.focusNode.requestFocus();
                },
                icon: const Icon(Icons.receipt_long, size: 18),
                label: const Text('طباعة الحساب'),
              ),
              const SizedBox(width: 12),
            ],

            const Spacer(),

            // Save Invoice Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                elevation: 1,
              ),
              onPressed: () {
                if (isReturn) {
                  SalesCubit.get(context).addReturnInvoice();
                } else {
                  SalesCubit.get(context).addInvoice(
                      CustomerCubit.get(context).currentCustomer, context);
                }
                SalesScreen.payDeptController.clear();
                SalesScreen.discountController.clear();
                SalesScreen.focusNode.requestFocus();
              },
              icon: const Icon(Icons.save_alt, size: 20),
              label: Text(
                isReturn ? 'تأكيد المرتجع' : 'حفظ الفاتورة (F5)',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),

            if (!isReturn) ...[
              const SizedBox(width: 12),

              // Print Invoice Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  elevation: 1,
                ),
                onPressed: () {
                  SalesCubit.get(context).printInvoice(
                      SalesScreen.price,
                      context,
                      SalesCubit.get(context).sales,
                      CustomerCubit.get(context).currentCustomer,
                      SalesScreen.discount,
                      false,
                      CustomerCubit.get(context).currentCustomer?.deptAmount ??
                          0);
                },
                icon: const Icon(Icons.print, size: 20),
                label: const Text(
                  'طباعة الفاتورة (F3)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

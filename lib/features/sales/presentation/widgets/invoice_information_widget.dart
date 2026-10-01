import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/customers/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';
import 'package:market/global/existing_amount.dart';
import '../../../../global/widgets/default_text_form_field.dart';
import '../cubit/cubit.dart';
import '../cubit/states.dart';

class InvoiceInformationWidget extends StatelessWidget {
  const InvoiceInformationWidget({super.key});
  static double? previousAmount;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SalesCubit, SalesStates>(
      listener: (context, state) {},
      builder: (context, state) => Expanded(
        flex: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              )
            ],
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
          ),
          padding: const EdgeInsets.all(12.0),
          child: BlocConsumer<CustomerCubit, CustomerStates>(
            builder: (context, state) {
              final int itemsCount = SalesCubit.get(context).sales.length;
              final double subtotal = SalesScreen.price - SalesScreen.discount;
              final double grandTotal = subtotal + (previousAmount ?? 0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Cart Count Badge Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCCFBF1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF99F6E4)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.shopping_cart_checkout,
                                color: Color(0xFF0F766E), size: 20),
                            SizedBox(width: 8),
                            Text('عدد المواد بالسلّة',
                                style: TextStyle(
                                    color: Color(0xFF0F766E),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D9488),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$itemsCount',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Customer Debt Info Card
                  if (CustomerCubit.get(context).currentCustomer != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.account_balance_wallet,
                                  color: Color(0xFFD97706), size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'الزبون: ${CustomerCubit.get(context).currentCustomer?.name}',
                                style: const TextStyle(
                                    color: Color(0xFF92400E),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'الدين السابق: ${previousAmount ?? 0} ل.س',
                            style: const TextStyle(
                                color: Color(0xFFB45309),
                                fontSize: 13,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Deep Emerald Financial Totals Summary Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF047857), Color(0xFF065F46)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF047857).withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('المجموع الفرعي:',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                            Text('$subtotal ل.س',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Divider(color: Colors.white24, height: 16),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text('الإجمالي المستحق كلياً:',
                              style: TextStyle(
                                  color: Color(0xFFA7F3D0),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          child: Text(
                            '${grandTotal.roundToDouble()} ل.س',
                            style: const TextStyle(
                              color: Color(0xFF34D399),
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Compact & Crisp Discount Input Field
                  Row(
                    children: [
                      const Icon(Icons.sell, color: Color(0xFFD97706), size: 18),
                      const SizedBox(width: 6),
                      const Text('الحسم:',
                          style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DefaultFormField(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          hintStyle: const TextStyle(
                            color: Colors.black38,
                            fontSize: 13,
                          ),
                          onChanged: (p0) {
                            SalesScreen.discount =
                                p0.isEmpty ? 0 : double.parse(p0);
                            SalesCubit.get(context).makeDiscount();
                          },
                          textInputType: TextInputType.number,
                          formatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onFieldSubmitted: (p0) {
                            SalesScreen.focusNode.requestFocus();
                          },
                          controller: SalesScreen.discountController,
                          hintText: 'أدخل الخصم...',
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Cash Drawer Balance Box
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                SalesCubit.get(context)
                                    .changeExistingAmountState();
                              },
                              icon: const Icon(Icons.point_of_sale,
                                  color: Color(0xFF1D4ED8), size: 18),
                              label: const Text('سيولة الصندوق',
                                  style: TextStyle(
                                      color: Color(0xFF1D4ED8),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                            IconButton(
                              tooltip: 'إضافة مبلغ للصندوق',
                              onPressed: () {
                                addPreviousAmountDialog(context);
                              },
                              icon: const Icon(Icons.add_card,
                                  color: Color(0xFF059669), size: 20),
                            ),
                          ],
                        ),
                        if (SalesCubit.get(context).showExistingAmount) ...[
                          const SizedBox(height: 4),
                          Text(
                            'المبلغ الحالي: ${existingAmount ?? 0} ل.س',
                            style: const TextStyle(
                              color: Color(0xFF059669),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
            listener: (context, state) {
              previousAmount =
                  CustomerCubit.get(context).currentCustomer?.deptAmount ?? 0;
            },
          ),
        ),
      ),
    );
  }
}

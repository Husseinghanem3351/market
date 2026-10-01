import 'package:flutter/material.dart';
import 'package:market/features/sales/presentation/widgets/row_describe_invoice_widget.dart';
import 'package:market/features/sales/presentation/widgets/sales_items_widget.dart';
import 'package:market/features/sales/presentation/widgets/save_invoice_button.dart';
import 'package:market/features/sales/presentation/widgets/search_products_widget.dart';
import 'invoice_information_widget.dart';

class SaleInvoiceWidget extends StatelessWidget {
  const SaleInvoiceWidget({super.key, required this.isAdminCustomer});

  final bool? isAdminCustomer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ],
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    const RowDescribeInvoiceWidget(),
                    ...const [SalesItemsWidget()],
                    SearchProductsWidget(
                      isAdminCustomer: isAdminCustomer,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.0),
                      child: SaveInvoiceButton(
                        isReturn: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const InvoiceInformationWidget(),
        ],
      ),
    );
  }
}

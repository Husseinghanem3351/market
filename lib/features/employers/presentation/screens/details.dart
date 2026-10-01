

import 'package:flutter/material.dart';
import 'package:market/features/employers/presentation/cubit/cubit.dart';
import 'package:market/features/employers/presentation/screens/invoices.dart';

import '../../../../global/global_methods.dart';
import '../../../../global/widgets/default_button.dart';

class Details extends StatelessWidget {
  const Details({super.key, required this.user});

  final String user;
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(),
        body: Align(
          alignment: Alignment.topRight,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            // mainAxisAlignment: MainAxisAlignment.spaceAround,
            textDirection: TextDirection.rtl,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DefaultButton(
                  color: Colors.green,
                  onPressed: () {
                    EmployersCubit.get(context).getInvoices(user);
                    // EmployersCubit.get(context).getReturnInvoices();
                    navigateTo(context, const Invoices());
                  },
                  textBtn: 'الفواتير',
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DefaultButton(
                  color: Colors.green,
                  onPressed: () {
                    EmployersCubit.get(context).navigateToPurchases(context,user);
                  },
                  textBtn: 'المشتريات',
                ),
              ),
              // Padding(
              //   padding: const EdgeInsets.all(8.0),
              //   child: DefaultButton(
              //     color: Colors.green,
              //     onPressed: () {
              //       RewardCubit.get(context).getRewards();
              //       navigateTo(context,const ChooseDate());
              //     },
              //     textBtn: 'الارياح',
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}

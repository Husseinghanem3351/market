import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';

import '../../../../global/widgets/default_text_form_field.dart';
import '../cubit/cubit.dart';
import '../cubit/states.dart';

class SearchWidget extends StatelessWidget {
  const SearchWidget({
    super.key,
    required this.isAdminCustomer,
  });

  final bool? isAdminCustomer;


  @override
  Widget build(BuildContext context) {
    Timer? debounceTimer;
    return BlocConsumer<SalesCubit, SalesStates>(
      listener: (context, state) {},
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: SizedBox(
          width: SalesScreen.size.width / 7,
          child: DefaultFormField(
            autoFocus: true,
            focusNode: SalesScreen.focusNode,
            controller: SalesScreen.searchController,
            hintText: 'باركود',
            onChanged: (text) async {
              if(debounceTimer?.isActive??false){
                debounceTimer!.cancel();
              }
              if(text.isEmpty) return;
              debounceTimer=Timer(const Duration(seconds: 2), (){
                if(SalesScreen.focusNode.hasFocus){
                  SalesScreen.searchController.clear();
                }
              });
            },
            onFieldSubmitted: (p0) {
              debounceTimer?.cancel();
              SalesCubit.get(context).searchProduct(p0, isAdminCustomer);
              SalesScreen.focusNode.requestFocus();
            },
          ),
        ),
      ),
    );
  }
}

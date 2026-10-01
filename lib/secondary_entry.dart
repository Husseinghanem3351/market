import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:market/global/global.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/global/home_screen.dart';

void secondaryEntryPoint(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  final windowController = await WindowController.fromCurrentEngine();

  final arguments = jsonDecode(windowController.arguments);
  currentUserName = arguments['user'];
  isUserAdmin = arguments['type'] == 'admin';

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SalesCubit()..getInvoices()),
        BlocProvider(create: (_) => ProductsCubit()..getProducts()),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    ),
  );
}

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:market/features/employers/presentation/cubit/cubit.dart';
// import 'package:market/features/employers/presentation/cubit/states.dart';
// import 'package:market/global/global_methods.dart';
// import 'package:market/main.dart';
//
// class LoadingScreen extends StatelessWidget {
//   const LoadingScreen({super.key, required this.isSecondScreen});
//
//   final bool isSecondScreen;
//   @override
//   Widget build(BuildContext context) {
//     return BlocConsumer<EmployersCubit, EmployersStates>(
//         builder: (context, state) {
//           return const Scaffold(
//             body: Center(
//               child: CircularProgressIndicator(),
//             ),
//           );
//         },
//         listener: (context, state) async {
//           if(state is SignInState) {
//             if(context.mounted) {
//               navigateAndFinish(context, await getFirstWidget(isSecondScreen));
//             }
//           }
//         });
//   }
// }

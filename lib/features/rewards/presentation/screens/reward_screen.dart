import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/rewards/presentation/cubit/cubit.dart';
import 'package:market/features/rewards/presentation/cubit/states.dart';
import '../widgets/rewardDetails.dart';

class RewardScreen extends StatelessWidget {
  const RewardScreen({super.key});

  static String? date;
  static double? sales;
  static double? purchases;
  static double? firstBalance;
  static double? rewards;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RewardCubit, RewardStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Directionality(
           textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(),
            body: RewardDetails(
              date: date!,
              sales: sales!,
              purchases: purchases!,
              firstBalance: firstBalance!,
              rewards: rewards!,
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/rewards/presentation/cubit/states.dart';
import 'package:market/features/rewards/presentation/screens/reward_screen.dart';
import 'package:market/global/use_cases.dart';

import '../../../../global/global_methods.dart';
import '../../data/models/rewards_model.dart';

class RewardCubit extends Cubit<RewardStates> {
  RewardCubit() : super(InitRewardState());

  static RewardCubit get(context) => BlocProvider.of(context);
  List<String> months = [];
  List<String> days = [];
  List<String> years = [];
  List<String> labels = [];
  List<RewardsModel>? rewards = [];
  String type = 'monthly';

  Future<void> getRewards() async {
    rewards = await RewardsUseCase.getRewardsUseCase();
    days.clear();
    years.clear();
    months.clear();
    rewards?.forEach((element) {
        days.insert(0,element.dateAndTime);
      if (months.isEmpty ||
          months.first != element.dateAndTime.substring(0, 7)) {
        months.insert(0,element.dateAndTime.substring(0, 7));
      }
      if (years.isEmpty || years.last != element.dateAndTime.substring(0, 4)) {
        years.insert(0,element.dateAndTime.substring(0, 4));
      }
    });
    emit(GetRewardsSuccessState());
  }

  Future<void> changeType(String type) async {
    this.type = type;
    if (type == 'daily') {
      labels = days;
    } else if (type == 'monthly') {
      labels = months;
    } else {
      labels = years;
    }
    emit(ChangeTypeSuccessState());
  }


  Future<void> calculateMonthsReward(BuildContext context,String month) async {
    RewardScreen.date=month;
    double purchases = 0;
    double sales = 0;
    double firstDayBalance = 0;
    double monthReward=0;
    List<RewardsModel> monthsRewards =
        await RewardsUseCase.getSpecificRewardsUseCase(month);
    DateTime firstDay = DateTime.parse(monthsRewards.first.dateAndTime);
    firstDayBalance = monthsRewards.first.balance;
    for (var e in monthsRewards) {
      purchases += e.purchase;
      sales += e.sales;
      monthReward  += e.reward;
      if (DateTime.parse(e.dateAndTime).isBefore(firstDay)) {
        firstDay = DateTime.parse(e.dateAndTime);
        firstDayBalance = e.balance;
      }
    }
    RewardScreen.rewards=monthReward;
    RewardScreen.firstBalance=firstDayBalance;
    RewardScreen.purchases=purchases;
    RewardScreen.sales=sales;

    if(context.mounted) {
      navigateTo(context, const RewardScreen());
    }
    emit(CalculateRewardSuccessState());
  }
  Future<void> calculateYearsReward(BuildContext context,String year) async {
    RewardScreen.date=year;
    double purchases = 0;
    double sales = 0;
    double yearReward =0;
    double firstDayBalance = 0;
    List<RewardsModel> yearsReward =
      await  RewardsUseCase.getSpecificRewardsUseCase(year);
    DateTime firstDay = DateTime.parse(yearsReward.first.dateAndTime);
    firstDayBalance = yearsReward.first.balance;
    for (var e in yearsReward) {
      purchases += e.purchase;
      sales += e.sales;
      yearReward+=e.reward;
      if (DateTime.parse(e.dateAndTime).isBefore(firstDay)) {
        firstDay = DateTime.parse(e.dateAndTime);
        firstDayBalance = e.balance;
      }
    }
    RewardScreen.rewards=yearReward;
    RewardScreen.sales=sales;
    RewardScreen.firstBalance=firstDayBalance;
    RewardScreen.purchases=purchases;
    if(context.mounted) {
      navigateTo(context, const RewardScreen());
    }
    emit(CalculateRewardSuccessState());
  }

  Future<void> calculateDaysReward(BuildContext context,String day) async {
    RewardScreen.date=day;
    List<RewardsModel> specificRewards =
    await RewardsUseCase.getSpecificRewardsUseCase(day);

    if (specificRewards.isNotEmpty) {
      RewardScreen.rewards=specificRewards[0].reward;
      RewardScreen.firstBalance=specificRewards[0].balance;
      RewardScreen.purchases= specificRewards[0].purchase;
      RewardScreen.sales=specificRewards[0].sales;
    } else {
      RewardScreen.rewards = 0;
      RewardScreen.firstBalance = 0;
      RewardScreen.purchases = 0;
      RewardScreen.sales = 0;
    }
    if(context.mounted) {
      navigateTo(context, const RewardScreen());
    }
    emit(CalculateRewardSuccessState());
  }
}

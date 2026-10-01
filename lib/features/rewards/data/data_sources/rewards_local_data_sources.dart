import 'package:flutter/foundation.dart';
import 'package:market/features/rewards/data/models/rewards_model.dart';
import 'package:market/global/database.dart';
import 'package:market/global/existing_amount.dart';
import 'package:market/global/flutter_secure_storage.dart';

// each sale has one product invoice number
// each invoice has just id and dateTime
// so we get invoices, and then for each invoice we will get products

abstract class RewardsLocalDataSources {
  Future<void> addReward(RewardsModel rewardModel);

  Future<List<RewardsModel>?> getRewards();

  Future<List<RewardsModel>?> getSpecificRewards(String date);

  Future<void> deleteReward(int id);

  Future<void> updateReward(double percentage);
}

class RewardsLocalDataSourcesImplementation implements RewardsLocalDataSources {
  @override
  Future<void> addReward(RewardsModel rewardModel) async {
    try {
      database.transaction(
        (txn) => txn.insert(
          'reward',
          rewardModel.toJson(),
        ),
      );
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<void> deleteReward(int id) async {
    try {
      database.rawDelete(
        'delete from rewards where id =$id',
      );
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<List<RewardsModel>?> getRewards() async {
    try {
      final value = await database.rawQuery('select * from reward');
      return value.map<RewardsModel>((e) {
        return RewardsModel.fromJson(e);
      }).toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<void> updateReward(double percentage) async {
    try {
      // 1. Rewards
      await database.rawUpdate('update reward set '
          'purchases= $percentage * purchases,'
          'sales= $percentage * sales,'
          'reward= $percentage * reward,'
          'balance= $percentage * balance');

      // 2. Customers & Customer Payments
      await database.rawUpdate('update customers set '
          'deptAmount= $percentage * deptAmount');
      await database.rawUpdate('update customerPaying set '
          'amount= $percentage * amount');

      // 3. Companies (Suppliers) & Purchase Invoices
      await database.rawUpdate('update companies set '
          'amount= $percentage * amount');
      await database.rawUpdate('update purchaseInvoices set '
          'price= $percentage * price,'
          'payingAmount= $percentage * payingAmount');

      // 4. Sales Invoices
      await database.rawUpdate('update salesInvoicesNew set '
          'price= $percentage * price,'
          'reward= $percentage * reward,'
          'discount= $percentage * discount');

      // 5. Payments (Expenses)
      await database.rawUpdate('update payments set '
          'amount= $percentage * amount');

      // 6. Existing Cash Drawer Amount
      String? val = await SecureStorage.readValue('existingAmount');
      double cur = double.tryParse(val ?? '') ?? 0;
      if (cur != 0) {
        double newAmt = cur * percentage;
        await SecureStorage.writeValue(key: 'existingAmount', value: newAmt.toString());
        existingAmount = newAmt;
      }
    } catch (error) {
      if (kDebugMode) {
        print("Error scaling currency: $error");
      }
    }
  }

  @override
  Future<List<RewardsModel>?> getSpecificRewards(String date) async {
    try {
      final value = await database
          .rawQuery('select * from reward where dateAndTime like \'%$date%\'');
      return value.map<RewardsModel>((e) => RewardsModel.fromJson(e)).toList();
    } catch (error) {
      print(error);
    }
    return null;
  }
}

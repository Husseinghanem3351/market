import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/core/di/injection_container.dart';
import 'package:market/features/payment/data/data_sources/payments_local_data_source.dart';
import 'package:market/features/payment/data/models/payment_model.dart';
import 'package:market/features/payment/presentation/cubit/states.dart';
import 'package:market/features/payment/presentation/screens/payment_screen.dart';
import 'package:market/global/global_methods.dart';

class PaymentCubit extends Cubit<PaymentStates> {
  PaymentCubit() : super(InitPaymentStates());

  static PaymentCubit get(context) => BlocProvider.of(context);
  List<PaymentModel>? payments = [];
  PaymentsLocalDataSource get paymentsLocalDataSource => sl<PaymentsLocalDataSource>();

  Future<void> getPayments() async {
    payments = await paymentsLocalDataSource.getPayments();
    PaymentScreen.payments=payments??[];
    emit(GetPaymentSuccessState());
  }

  Future<void> deletePayment(int id,double amount) async {
    paymentsLocalDataSource.deletePayment(id,amount);
    getPayments();
    emit(DeletePaymentSuccessState());
  }

  Future<void> addPayment(PaymentModel payment) async {
    paymentsLocalDataSource.addPayment(payment);
    getPayments();
    emit(AddPaymentSuccessState());
  }

  Future<void> navigateToPayments(context) async {
    getPayments();
    navigateTo(context,const PaymentScreen());
  }
}

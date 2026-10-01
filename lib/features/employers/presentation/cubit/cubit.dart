
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/employers/data/models/employer_model.dart';
import 'package:market/features/employers/presentation/cubit/states.dart';
import 'package:market/features/employers/presentation/screens/invoices.dart';
import 'package:market/features/employers/presentation/screens/purchases_screen.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/setting/presentation/screens/specify_minimum_price.dart';
import 'package:market/global/global.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/home_screen.dart';
import 'package:market/global/use_cases.dart';
import '../../../../global/widgets/show_toast.dart';
import '../../../sales/data/models/sale_model.dart';

class EmployersCubit extends Cubit<EmployersStates> {
  EmployersCubit() : super(InitEmployersState());

  static EmployersCubit get(context) => BlocProvider.of(context);
  List<EmployerModel> employers = [];
  List<String> dates = [];
  List<PurchaseModel> purchases = [];
  List<InvoiceModel> invoices = [];
  List<InvoiceModel> todayInvoices = [];

  Future<void> getUsers() async {
    employers = await EmployersUseCases.getEmployersUseCase();

    emit(GetEmployersSuccessState());
  }

  Future<void> addEmployer(EmployerModel employer) async {
    EmployersUseCases.addEmployerUseCase(employer);
    getUsers();
    emit(AddEmployerSuccessState());
  }

  Future<void> editEmployer(EmployerModel employer) async {
    EmployersUseCases.updateEmployerUseCase(employer);
    getUsers();
    emit(AddEmployerSuccessState());
  }

  Future<void> deleteEmployer(int id, context) async {
    bool? insuring =
        await insureDialog(context, 'هل انت متاكد تريد حذف هذا المستخدم؟');
    if (insuring == true) {
      EmployersUseCases.deleteEmployerUseCase(id);
    }
    getUsers();
  }

  Future<void> getPurchases(String user) async {
    dates.clear();
    // this will add tp products then purchases
    purchases =
        (await EmployersUseCases.getPurchasesUseCaseEmployer(user)) ?? [];
    for (var element in purchases) {
      if (dates.isEmpty || dates.last != element.dateAndTime.substring(0, 10)) {
        dates.add(element.dateAndTime.substring(0, 10));
      }
    }
    emit(GetPurchasesSuccessState());
  }

  Future<void> getDayPurchases(
      String? date, String user, BuildContext context) async {
    // this will add tp products then purchases
    purchases = await EmployersUseCases.getDayPurchasesUseCaseEmployer(
          user,
          date ?? DateTime.now().toString().substring(0, 10),
        ) ??
        [];
    emit(GetPurchasesSuccessState());
  }

  Future<void> logIn(String userName, String pass, context) async {
    final matches = employers.where((e) => e.username == userName);
    if (matches.isEmpty) {
      showToast(
        context: context,
        msg: 'اسم المستخدم غير موجود',
      );
      return;
    }
    EmployerModel employerModel = matches.first;
    if (employerModel.password == pass) {
      isUserAdmin = employerModel.position == 'admin';
      currentUserName = userName;
      navigateAndFinish(context, const HomeScreen());
      storeMarketName(context, false);
      storeMarketNumber(context, false);
      storeMinimumPrice(context, false);
      storeMinimumQuantity(context, false);
      startDateTime = DateTime.now();
    } else {
      showToast(
        context: context,
        msg: 'كلمة المرور غير صحيحة',
      );
    }
  }

  Future<void> navigateToPurchases(BuildContext context, String user) async {
    await getDayPurchases(null, user, context);
    if (context.mounted) {
      navigateTo(
        context,
        PurchasesScreen(
          date: DateTime.now().toString().substring(0, 10),
          isOld: false,
        ),
      );
    }
  }

  Future<void> getInvoices(String user) async {
    Invoices.total = 0;
    Invoices.reward = 0;
    invoices.clear();
    todayInvoices.clear();
    dates.clear();
    var data = await EmployersUseCases.getInvoicesUseCaseEmployer(user);
    invoices = data?.$1 ?? [];
    todayInvoices = data?.$2 ?? [];
    dates = data?.$3 ?? [];
    emit(GetInvoicesSuccessState());
  }

  Future<List<InvoiceModel>> getDayInvoices(
      {required String date, required String user}) async {
    List<InvoiceModel> invoices =
        await EmployersUseCases.getInvoicesDayUseCaseEmployer(date, user);
    return invoices;
  }

  // Future<void> signInFirstTime(
  //     String email, String pass, BuildContext context) async {
  //   final SupabaseClient client = Supabase.instance.client;
  //   client.auth.signInWithPassword(email: email,password: pass).then((value) async {
  //     if (value.user!=null) {
  //       var deviceInfo = DeviceInfoPlugin();
  //      WindowsDeviceInfo windowsDeviceInfo=await deviceInfo.windowsInfo;
  //      String id=windowsDeviceInfo.deviceId;
  //       client.from('macAddress').select('macAddress').eq('email', email).then((value) async {
  //         if(value.isEmpty||value[0]['macAddress'].toString()==id){
  //           await SecureStorage.writeValue(key: 'email', value: email);
  //           await SecureStorage.writeValue(key: 'password', value: pass);
  //           if(context.mounted) {
  //             navigateAndFinish(context, const LogIn());
  //           }
  //           if(value.isEmpty) {
  //             await client.from('macAddress').insert({'macAddress': id, 'email': email});
  //           }
  //         }
  //         else{
  //           showToast(context: context, msg: 'هذا الحساب مستخدم من قبل جهاز اخر');
  //         }
  //      },
  //      onError: (e){
  //        showToast(context: context, msg: 'ربما لا تملك حساب');
  //      });
  //     }
  //     else{
  //       if(context.mounted){
  //         showToast(context: context, msg: 'ربما لا تملك حساب');
  //       }
  //     }
  //     emit(SignInState());
  //   }, onError: (error) {
  //     if(context.mounted) {
  //       showToast(context: context, msg: error.toString());
  //     }
  //   });
  // }
  // Future<void> signInRemote() async {
  //   final SupabaseClient client = Supabase.instance.client;
  //   String? email = await SecureStorage.readValue('email');
  //   String? password = await SecureStorage.readValue('password');
  //   if (email != null && password != null) {
  //     client.auth.signInWithPassword(password: password, email: email).then(
  //             (value) async {
  //               isValidate= value.user?.id != null;
  //               await SecureStorage.writeValue(key: 'ban', value: 'notBan');
  //               emit(SignInState());
  //         }, onError: (e) async {
  //       if(e.code=='user_banned') {
  //         await SecureStorage.writeValue(key: 'ban', value: 'ban');
  //       }
  //     String? banned  = await SecureStorage.readValue('ban');
  //     if(banned=='ban'){
  //       isValidate=false;
  //     }
  //     else{
  //       isValidate=true;
  //     }
  //       emit(SignInState());
  //     });
  //   }
  //   else{
  //     isValidate=false;
  //     emit(SignInState());
  //   }
  // }
}

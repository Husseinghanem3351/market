import 'dart:async';
import 'dart:convert';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/bloc_observer.dart';
import 'package:market/features/employers/presentation/cubit/cubit.dart';
import 'package:market/features/employers/presentation/screens/log_in.dart';
import 'package:market/features/payment/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/rewards/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/setting/cubit/cubit.dart';
import 'package:market/global/database.dart';
import 'package:market/global/flutter_secure_storage.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/home_screen.dart';
import 'package:market/global/pass_key.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:window_manager/window_manager.dart';
import 'package:market/core/di/injection_container.dart';
import 'features/customers/presentation/cubit/cubit.dart';
import 'global/global.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = MyBlocObserver();
  databaseFactory = databaseFactoryFfi;

  final windowController = await WindowController.fromCurrentEngine();
  if (windowController.arguments.isEmpty) {
    await windowManager.ensureInitialized();
    await windowManager.setPreventClose(true);
  }
  await createDatabase();
  await initDI();
  try {
    await Supabase.initialize(
      url: url,
      anonKey: apiKey,
    ).timeout(const Duration(seconds: 3));
  } catch (e) {
    print('Supabase initialization deferred/offline: $e');
  }
  isValidate = (await SecureStorage.readValue('checkPassVal') == 'true');
  messageKey = await getMessage();
  // ---------------- Child window ----------------
  if (windowController.arguments.isNotEmpty) {
    final arguments = jsonDecode(windowController.arguments);
    currentUserName = arguments['user'];
    isUserAdmin = arguments['type'] == 'admin';
    marketName = await SecureStorage.readValue('name') ?? 'تاجر POS';
    minimumQuantity = double.tryParse(
        await SecureStorage.readValue('minimumQuantity') ?? '0');
    minimumPrice =
        double.tryParse(await SecureStorage.readValue('minimumPrice') ?? '0');

    runApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SalesCubit()..getInvoices()),
          BlocProvider(create: (_) => ProductsCubit()..getProducts()),
          BlocProvider(create: (_) => CustomerCubit()..getCustomers()),
        ],
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: HomeScreen(), // child window shows your HomeScreen
        ),
      ),
    );
    return;
  }

  // ---------------- Main window ----------------

  // await Supabase.initialize(
  //   url: url,
  //   anonKey: apiKey,
  //   storageOptions: const StorageClientOptions(),
  // );

  runApp(
    const MyApp(
      isSecondScreen: false,
      admin: null,
    ),
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.isSecondScreen, required this.admin});

  final bool isSecondScreen;
  final bool? admin;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WindowListener {
  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowClose() async {
    final context = navigatorKey.currentContext;
    if (context == null) {
      await windowManager.destroy();
      return;
    }

    // 1. Show uploading progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري رفع النسخة الاحتياطية للسحابة...'),
            ],
          ),
        ),
      ),
    );

    // 2. Upload to Supabase
    bool isUploaded = await SettingCubit.get(context).uploadDatabaseToSupabase();
    // Close progress dialog
    if (context.mounted && Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }

    // 3. Handle upload failure -> Show error dialog and DO NOT CLOSE APP!
    if (!isUploaded) {
      if (context.mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.cloud_off, color: Colors.red),
                  SizedBox(width: 8),
                  Text('فشل رفع النسخة الاحتياطية'),
                ],
              ),
              content: const Text(
                'تعذر رفع قاعدة البيانات إلى السحابة. يرجى التأكد من الاتصال بالإنترنت والمحاولة لاحقاً.\n\nلن يتم إغلاق التطبيق لحماية بياناتك.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('حسناً'),
                ),
              ],
            ),
          ),
        );
      }
      return; // ABORT CLOSE ACTION!
    }

    // 4. Handle upload success -> Ask for local backup
    if (context.mounted) {
      bool? wantsLocalBackup = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.cloud_done, color: Colors.green),
                SizedBox(width: 8),
                Text('تم رفع النسخة الاحتياطية بنجاح'),
              ],
            ),
            content: const Text('هل تريد حفظ نسخة احتياطية محلية على جهازك أيضاً؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('لا، إغلاق التطبيق'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('نعم، حفظ نسخة محلية'),
              ),
            ],
          ),
        ),
      );

      if (wantsLocalBackup == true && context.mounted) {
        await SettingCubit.get(context).saveLocalBackup(context);
      }
    }

    // 5. Clean destroy
    await windowManager.destroy();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      storeAndGetReward();
    });
    isUserAdmin = widget.admin ?? isUserAdmin;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SalesCubit()..getInvoices(),
        ),
        BlocProvider(
          create: (_) => RewardCubit(),
        ),
        BlocProvider(
          create: (_) => EmployersCubit()..getUsers(),
        ),
        BlocProvider(
          create: (_) => PaymentCubit()..getPayments(),
        ),
        BlocProvider(
          create: (_) => PurchasesCubit()..getPurchases()..getCompanies(),
        ),
        BlocProvider(
          create: (_) => ProductsCubit()..getProducts(),
        ),
        BlocProvider(create: (_) => CustomerCubit()..getCustomers()),
        BlocProvider(create: (_) => SettingCubit()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Tajer POS',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: getFirstWidget(widget.isSecondScreen),
        // home: widget.isSecondScreen
        //     ? getFirstWidget(widget.isSecondScreen)
        //     : LoadingScreen(
        //   isSecondScreen: widget.isSecondScreen,
        // ),
      ),
    );
  }
}

Widget getFirstWidget(bool isSecondScreen) {
  if (isSecondScreen) return const HomeScreen();
  return !isValidate ? PassKey(messageKey: messageKey) : const LogIn();
}

import 'package:get_it/get_it.dart';
import 'package:market/features/customers/data/data_sources/customers_local_data_source.dart';
import 'package:market/features/customers/data/repositories/customers_repositories_implementation.dart';
import 'package:market/features/customers/domain/repositories/customers_repositories.dart';
import 'package:market/features/employers/data/data_sources/employers_local_data_source.dart';
import 'package:market/features/employers/data/repositories/employers_repositories_implementation.dart';
import 'package:market/features/employers/domain/repositories/employers_repositories.dart';
import 'package:market/features/payment/data/data_sources/payments_local_data_source.dart';
import 'package:market/features/payment/data/repositories/payment_repositories_implementation.dart';
import 'package:market/features/payment/domain/repositories/payments_repositories.dart';
import 'package:market/features/products/data/data_sources/products_local_data_source.dart';
import 'package:market/features/products/data/repositories/products_repositories_implementation.dart';
import 'package:market/features/products/domain/repositories/products_repositories.dart';
import 'package:market/features/purchase/data/data_sources/purchase_local_data_sources.dart';
import 'package:market/features/purchase/data/repositories/purchases_repositories_implementation.dart';
import 'package:market/features/purchase/domain/repositories/purchases_repositories.dart';
import 'package:market/features/rewards/data/data_sources/rewards_local_data_sources.dart';
import 'package:market/features/rewards/data/repositories/rewards_repositories_implementation.dart';
import 'package:market/features/rewards/domain/repositories/rewards_repositories.dart';
import 'package:market/features/sales/data/data_sources/invoices_local_data_source.dart';
import 'package:market/features/sales/data/data_sources/sales_local_data_sources.dart';
import 'package:market/features/sales/data/repositories/invoice_repositories_implementation.dart';
import 'package:market/features/sales/data/repositories/sales_repositories_implementation.dart';
import 'package:market/features/sales/domain/repositories/invoice_repositories.dart';
import 'package:market/features/sales/domain/repositories/sales_repositories.dart';
import 'package:market/features/sessions/data/data_sources/sessions_local_data_sources.dart';
import 'package:market/features/setting/data/data_sources/system_logs_local_data_source.dart';
import 'package:market/features/setting/data/repositories/system_logs_repository_implementation.dart';
import 'package:market/features/setting/domain/repositories/system_logs_repository.dart';

final GetIt sl = GetIt.instance;

Future<void> initDI() async {
  // Data Sources
  sl.registerLazySingleton<InvoicesLocalDataSource>(
    () => InvoiceLocalDataSourceImplementation(),
  );
  sl.registerLazySingleton<SalesLocalDataSources>(
    () => SalesLocalDataSourceImplementation(),
  );
  sl.registerLazySingleton<CustomersLocalDataSource>(
    () => CustomersLocalDataSourceImplementation(),
  );
  sl.registerLazySingleton<ProductsLocalDataSource>(
    () => ProductsLocalDataSourceImplementation(),
  );
  sl.registerLazySingleton<PurchaseLocalDataSources>(
    () => PurchaseLocalDataSourceImplementation(),
  );
  sl.registerLazySingleton<EmployersLocalDataSource>(
    () => EmployersLocalDataSourceImplementation(),
  );
  sl.registerLazySingleton<PaymentsLocalDataSource>(
    () => PaymentsLocalDataSourceImplementation(),
  );
  sl.registerLazySingleton<RewardsLocalDataSources>(
    () => RewardsLocalDataSourcesImplementation(),
  );
  sl.registerLazySingleton<SessionsLocalDataSources>(
    () => SessionsLocalDataSourcesImplementation(),
  );
  sl.registerLazySingleton<SystemLogsLocalDataSource>(
    () => SystemLogsLocalDataSourceImplementation(),
  );

  // Repositories
  sl.registerLazySingleton<SalesRepositories>(
    () => SalesRepositoriesImplementation(),
  );
  sl.registerLazySingleton<InvoiceRepositories>(
    () => InvoiceRepositoriesImplementation(),
  );
  sl.registerLazySingleton<CustomersRepositories>(
    () => CustomersRepositoriesImplementation(),
  );
  sl.registerLazySingleton<ProductsRepositories>(
    () => ProductsRepositoriesImplementation(),
  );
  sl.registerLazySingleton<PurchasesRepositories>(
    () => PurchasesRepositoriesImplementation(),
  );
  sl.registerLazySingleton<EmployersRepositories>(
    () => EmployersRepositoriesImplementation(),
  );
  sl.registerLazySingleton<PaymentRepositories>(
    () => PaymentRepositoriesImplementation(),
  );
  sl.registerLazySingleton<RewardsRepositories>(
    () => RewardsRepositoriesImplementation(),
  );
  sl.registerLazySingleton<SystemLogsRepository>(
    () => SystemLogsRepositoryImplementation(sl<SystemLogsLocalDataSource>()),
  );
}

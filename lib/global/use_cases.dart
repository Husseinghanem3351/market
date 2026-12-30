// define the use cases here call it in cubit
import 'package:flutter/cupertino.dart';
import 'package:market/core/di/injection_container.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/data/repositories/customers_repositories_implementation.dart';
import 'package:market/features/customers/domain/repositories/customers_repositories.dart';
import 'package:market/features/customers/domain/use_cases/add_customer_use_case.dart';
import 'package:market/features/customers/domain/use_cases/delete_customer_use_case.dart';
import 'package:market/features/customers/domain/use_cases/get_customers_use_case.dart';
import 'package:market/features/customers/domain/use_cases/reset_account_use_case.dart';
import 'package:market/features/customers/domain/use_cases/update_customer_use_case.dart';
import 'package:market/features/employers/data/models/employer_model.dart';
import 'package:market/features/employers/data/repositories/employers_repositories_implementation.dart';
import 'package:market/features/employers/domain/repositories/employers_repositories.dart';
import 'package:market/features/employers/domain/use_cases/add_employer_use_case.dart';
import 'package:market/features/employers/domain/use_cases/get_day_invoices_employer_use_case.dart';
import 'package:market/features/employers/domain/use_cases/get_day_purchases_employer_use_case.dart';
import 'package:market/features/employers/domain/use_cases/get_employers_use_case.dart';
import 'package:market/features/employers/domain/use_cases/get_invoices_employer_use_case.dart';
import 'package:market/features/employers/domain/use_cases/get_purchases_employer_use_case.dart';
import 'package:market/features/employers/domain/use_cases/update_employer_use_case.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/repositories/products_repositories_implementation.dart';
import 'package:market/features/products/domain/repositories/products_repositories.dart';
import 'package:market/features/products/domain/use_cases/search_productId_use_case.dart';
import 'package:market/features/products/domain/use_cases/search_product_by_name_in_cat_use_case.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/purchase/data/repositories/purchases_repositories_implementation.dart';
import 'package:market/features/purchase/domain/repositories/purchases_repositories.dart';
import 'package:market/features/purchase/domain/use_cases/addPurchasesInvoiceUseCase.dart';
import 'package:market/features/purchase/domain/use_cases/add_purchase_use_case.dart';
import 'package:market/features/purchase/domain/use_cases/check_barcode_use_case.dart';
import 'package:market/features/purchase/domain/use_cases/check_name_use_case.dart';
import 'package:market/features/purchase/domain/use_cases/delete_purchase_use_case.dart';
import 'package:market/features/purchase/domain/use_cases/get_product_purchases_use_case.dart';
import 'package:market/features/purchase/domain/use_cases/get_purchases_operation_use_case.dart';
import 'package:market/features/purchase/domain/use_cases/get_purchases_use_case.dart';
import 'package:market/features/rewards/data/repositories/rewards_repositories_implementation.dart';
import 'package:market/features/rewards/domain/repositories/rewards_repositories.dart';
import 'package:market/features/rewards/domain/use_cases/edit_currency_reward.dart';
import 'package:market/features/rewards/domain/use_cases/get_specific_reward_use_case.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/features/sales/data/repositories/invoice_repositories_implementation.dart';
import 'package:market/features/sales/data/repositories/sales_repositories_implementation.dart';
import 'package:market/features/sales/domain/repositories/invoice_repositories.dart';
import 'package:market/features/sales/domain/repositories/sales_repositories.dart';
import 'package:market/features/sales/domain/use_cases/add_invoice_use_case.dart';
import 'package:market/features/sales/domain/use_cases/add_return_invoice_use_case.dart';
import 'package:market/features/sales/domain/use_cases/delete_invoice_use_case.dart';
import 'package:market/features/sales/domain/use_cases/get_invoices_day_use_case.dart';
import 'package:market/features/sales/domain/use_cases/get_product_sales_use_case.dart';
import 'package:market/features/sales/domain/use_cases/get_sale_date_use_case.dart';
import 'package:market/features/setting/domain/repositories/system_logs_repository.dart';
import 'package:market/features/setting/domain/use_cases/add_system_log_use_case.dart';
import 'package:market/global/global.dart';
import 'package:market/features/sales/domain/use_cases/get_sales_operation_use_case.dart';
import '../features/customers/domain/use_cases/get_customer_use_case.dart';
import '../features/employers/domain/use_cases/delete_employer_use_case.dart';
import '../features/products/domain/entities/category.dart';
import '../features/products/domain/use_cases/add_category_use_case.dart';
import '../features/products/domain/use_cases/add_product_use_case.dart';
import '../features/products/domain/use_cases/add_products_to_categories_use_case.dart';
import '../features/products/domain/use_cases/delete_product_use_case.dart';
import '../features/products/domain/use_cases/edit_product_use_case.dart';
import '../features/products/domain/use_cases/get_cat_products.dart';
import '../features/products/domain/use_cases/get_categories.dart';
import '../features/products/domain/use_cases/get_products_use_case.dart';
import '../features/products/domain/use_cases/search_product_by_name_use_case.dart';
import '../features/products/domain/use_cases/search_product_use_case.dart';
import '../features/purchase/domain/use_cases/get_day_purchases_use_case.dart';
import '../features/purchase/domain/use_cases/update_purchase_use_case.dart';
import '../features/rewards/domain/use_cases/get_rewards_use_case.dart';
import '../features/sales/domain/use_cases/get_invoices_use_case.dart';
import '../features/sales/domain/use_cases/get_return_invoices_use_case.dart';
import '../features/setting/domain/entities/system_log_entity.dart';
import '../features/setting/domain/use_cases/get_system_logs_use_case.dart';

class SalesUseCases {
  static SalesRepositories salesRepositories =
      SalesRepositoriesImplementation();
  static InvoiceRepositories invoiceRepositories =
      InvoiceRepositoriesImplementation();

  static addInvoiceUseCase(InvoiceModel invoice) =>
      AddInvoiceUseCase(invoiceRepositories)(invoice);

  static addReturnInvoiceUseCase(InvoiceModel invoice) =>
      AddReturnInvoiceUseCase(invoiceRepositories)(invoice);

  static deleteInvoiceUseCase(InvoiceModel invoice, double price) =>
      DeleteInvoiceUseCase(invoiceRepositories)(invoice, price);

  static getInvoicesDayUseCase(String date) =>
      GetInvoicesDayUseCase(invoiceRepositories)(date);

  static getInvoicesUseCase() => GetInvoicesUseCase(invoiceRepositories)();

  static getReturnInvoicesUseCase() =>
      GetReturnInvoicesUseCase(invoiceRepositories)();

  static getProductSalesUseCase(int productId) =>
      GetProductSalesUseCase(salesRepositories)(productId);

  static getSaleDateUseCase(int invoiceNumber) =>
      GetSaleDateUseCase(invoiceRepositories)(invoiceNumber);

  static getSalesOperationsUseCase(int productId) =>
      GetSalesOperationUseCase(salesRepositories)(productId);
}

class SystemLogsUseCases {
  static Future<void> add(String operation, String details) =>
      AddSystemLogUseCase(sl<SystemLogsRepository>())(
        operation: operation,
        details: details,
        userName: currentUserName,
      );

  static Future<List<SystemLogEntity>> getAll() =>
      GetSystemLogsUseCase(sl<SystemLogsRepository>())();
}

class RewardsUseCase {
  static RewardsRepositories rewardsRepositories =
      RewardsRepositoriesImplementation();

  static getRewardsUseCase() => GetRewardsUseCase(rewardsRepositories)();

  static getSpecificRewardsUseCase(String date) =>
      GetSpecificRewardUseCase(rewardsRepositories)(date);

  static editCurrencyRewardUseCase(double percentage) =>
      EditCurrencyReward(rewardsRepositories)(percentage);
}

class ProductsUseCases {
  static ProductsRepositories productsRepositories =
      ProductsRepositoriesImplementation();

  static getProductsUseCase() => GetProductsUseCase(productsRepositories)();

  static getCategoriesUseCase() => GetCategories(productsRepositories)();

  static getCatProducts(int id) => GetCatProducts(productsRepositories)(id);

  static editProductsUseCase(
    ProductModel productModel,
  ) =>
      EditProductUseCase(productsRepositories)(
        productModel,
      );

  static searchProductUseCase(String id) =>
      SearchProductUseCase(productsRepositories)(id);

  static deleteProductUseCase(int id) =>
      DeleteProductUseCase(productsRepositories)(id);

  static searchProductByNameUseCase(String name) =>
      SearchProductByNameUseCase(productsRepositories)(name);

  static searchProductByNameInCatUseCase(String name, int catId) =>
      SearchProductByNameInCatUseCase(productsRepositories)(name, catId);

  static addCategoryUseCase(CategoryEntity category) =>
      AddCategoryUseCase(productsRepositories)(category);

  static addProductUseCase(ProductModel product) =>
      AddProductUseCase(productsRepositories)(product);

  static searchProductIdUseCase(int productId) =>
      SearchProductIdUseCase(productsRepositories)(productId);

  static addProductsToCategoriesUseCase(List<int> products, int categoryId) =>
      AddProductsToCategoriesUseCase(productsRepositories)(
          products, categoryId);
}

class PurchasesUseCases {
  static PurchasesRepositories purchasesRepositories =
      PurchasesRepositoriesImplementation();

  static addPurchasesInvoiceUseCase({
    required String note,
    required double price,
    required int? companyId,
    required double? payingAmount,
    required List<PurchaseModel> purchases,
  }) =>
      AddPurchasesInvoiceUseCase(purchasesRepositories)(
        companyId: companyId,
        note: note,
        payingAmount: payingAmount,
        price: price,
        purchases: purchases,
      );

  static addPurchaseUseCase(PurchaseModel purchaseModel,) =>
      AddPurchaseUseCase(purchasesRepositories)(
        purchaseModel,
      );

  static deletePurchaseUseCase(PurchaseModel purchaseModel) =>
      DeletePurchaseUseCase(purchasesRepositories)(purchaseModel);

  static getProductPurchaseUseCase(int id) =>
      GetProductPurchasesUseCase(purchasesRepositories)(id);

  static getPurchasesUseCase() => GetPurchasesUseCase(purchasesRepositories)();

  static getDayPurchasesUseCase(String date) =>
      GetDayPurchasesUseCase(purchasesRepositories)(date);

  static updatePurchaseUseCase(PurchaseModel purchaseModel) =>
      UpdatePurchaseUseCase(purchasesRepositories)(purchaseModel);

  static getPurchasesOperationsUseCase(int productId) =>
      GetPurchasesOperationUseCase(purchasesRepositories)(productId);

  static checkBarcodeUseCase(String barcode, BuildContext context) =>
      CheckBarcodeUseCase(purchasesRepositories)(barcode, context);

  static checkNameUseCase(String name, BuildContext context) =>
      CheckNameUseCase(purchasesRepositories)(name, context);
}

class CustomersUseCases {
  static CustomersRepositories customersRepositories =
      CustomersRepositoriesImplementation();

  static getCustomersUseCase() => GetCustomersUseCase(customersRepositories)();

  static getCustomerUseCase(int customerId) =>
      GetCustomerUseCase(customersRepositories)(customerId);

  static addCustomersUseCase(CustomerModel customer) =>
      AddCustomerUseCase(customersRepositories)(customer);

  static updateCustomerUseCase(CustomerModel customer) =>
      UpdateCustomerUseCAse(customersRepositories)(customer);

  static resetAccountUseCase(CustomerModel customer) =>
      ResetAccountUseCase(customersRepositories)(customer);

  static deleteCustomerUseCase(int id) =>
      DeleteCustomerUseCase(customersRepositories)(id);
}

class EmployersUseCases {
  static EmployersRepositories employersRepositories =
      EmployersRepositoriesImplementation();

  static addEmployerUseCase(EmployerModel employersModel) =>
      AddEmployerUseCase(employersRepositories)(employersModel);

  static deleteEmployerUseCase(int id) =>
      DeleteEmployerUseCase(employersRepositories)(id);

  static getEmployersUseCase() => GetEmployersUseCase(employersRepositories)();

  static updateEmployerUseCase(EmployerModel employersModel) =>
      UpdateEmployerUseCase(employersRepositories)(employersModel);

  static getInvoicesUseCaseEmployer(String user) =>
      GetInvoicesEmployerUseCase(employersRepositories)(user);

  static getInvoicesDayUseCaseEmployer(String date, String user) =>
      GetDayInvoicesEmployerUseCase(employersRepositories)(date, user);

  static getDayPurchasesUseCaseEmployer(String userName, String date) =>
      GetDayPurchasesEmployerUseCase(employersRepositories)(date, userName);

  static getPurchasesUseCaseEmployer(String user) =>
      GetPurchasesEmployerUseCase(employersRepositories)(user);
}

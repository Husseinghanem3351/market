import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

late Database database;

Future<void> createDatabase() async {
  try {
    String dbPath = await getDatabasesPath();
    String fullPath = p.join(dbPath, 'green market.db');

    database = await openDatabase(
      fullPath,
      singleInstance: false,
      version: 3,
      onConfigure: (database) {},
        onCreate: (database,
            version,) async {
          await database.execute(
            'create table if not exists purchaseInvoices('
                'id integer primary key autoincrement,'
                'dateAndTime text,'
                'userName text,'
                'note text,'
                'price double,'
                'companyId int,'
                'payingAmount double'
                ')',
          );
          await database.execute(
            'create table if not exists purchaseNew('
                'id integer primary key,'
                'productName text,'
                'productId int,'
                'quantity double,'
                'dateAndTime text,'
                'sellingPrice double,'
                'buyingPrice double,'
                'packageQuantity integer,'
                'buyingPriceDollar double,'
                'purchaseInvoiceId int,'
                'userName text'
                ')',
          );
          // await database.execute('drop table if exists salesNew');
          await database.execute(
            'create table if not exists productsNew('
                'id integer primary key,'
                'name text unique,'
                'quantity double,'
                'sellingPrice double,'
                'buyingPrice double,'
                'packageQuantity integer,'
                'categoryId integer,'
                'packagePrice double,'
                'buyingPriceDollar double,'
                'dollarPrice double'
                ')',
          );

          await database.execute(
            'create table if not exists salesNew('
                'id integer primary key,'
                'productName text,'
                'productId int,'
                'quantity double,'
                'price double,'
                'saleInvoice int,'
                'userName text, '
                'customerName text,'
                'customerId integer'
                ')',
          );

          await database.execute(
            'create table if not exists payments('
                'id integer primary key,'
                'description text,'
                'amount double,'
                'userName text,'
                'dateAndTime text'
                ')',
          );
          await database.execute(
            'create table if not exists employers('
                'id integer primary key,'
                'userName text unique,'
                'name text ,'
                'password text,'
                'position text,'
                'salary double,'
                'goalAmount double'
                ')',
          );
          await database.execute(
            'create table if not exists sessions('
                'id integer primary key,'
                'userName text,'
                'dateAndTime text,'
                'sellingAmount double,'
                'buyingAmount double'
                ')',
          );

          await database.execute(
            'create table if not exists reward('
                'id integer primary key,'
                'dateAndTime text,'
                'balance double,'
                'purchases double,'
                'sales double,'
                'reward double'
                ')',
          );
          await database.execute(
            'create table if not exists customers('
                'id integer primary key,'
                'deptAmount double,'
                'isAdmin bool,'
                'name text'
                ')',
          );
          await database.execute(
            'create table if not exists customerPaying('
                'id integer primary key,'
                'date text,'
                'amount double,'
                'userName text,'
                'customerId int'
                ')',
          );

          await database.execute(
            'create table if not exists salesInvoicesNew('
                'id integer primary key autoincrement,'
                'dateAndTime text,'
                'userName text, '
                'customerName text,'
                'note text,'
                'price double,'
                'reward double,'
                'status text,'
                'customerId int,'
                'discount double'
                ')',
          );

          await database.execute(
            'create table if not exists returnSalesInvoice('
                'id integer primary key autoincrement,'
                'dateAndTime text,'
                'userName text, '
                'customerName text,'
                'price double,'
                'customerId integer,'
                'discount double'
                ')',
          );
          await database.execute(
            'create table if not exists returnSales('
                'id integer primary key,'
                'productName text,'
                'productId int,'
                'quantity double,'
                'price double,'
                'saleInvoice int,'
                'userName text, '
                'customerName text,'
                'customerId integer'
                ')',
          );
          await database.execute(
            'create table if not exists categories('
                'id integer primary key,'
                'categoryName text'
                ')',
          );

          await database.execute(
            'create table if not exists companies('
                'id integer primary key,'
                'companyName text,'
                'amount double'
                ')',
          );
          await database.transaction(
                (txn) =>
                txn.insert(
                  'employers',
                  {
                    'userName': 'mainUser',
                    'password': '12345',
                    'name': 'admin',
                    'salary': 100000,
                    'goalAmount': 500000,
                    'position': 'admin',
                  },
                ),
          );

          await database.execute(
            'create table if not exists barcodes('
                'id integer primary key,'
                'barcode text unique,'
                'productId int'
                ')',
          );
          await database.execute(
            'create table if not exists productTierPrices('
                'id integer primary key autoincrement,'
                'productId integer,'
                'quantity double,'
                'price double'
                ')',
          );
        },
        onOpen: (database) async {
          await database.execute(
            'create table if not exists user_operations_log('
            'id integer primary key autoincrement,'
            'operation text not null,'
            'details text,'
            'userName text,'
            'dateAndTime text not null)',
          );
          await database.execute(
            'create table if not exists productTierPrices('
                'id integer primary key autoincrement,'
                'productId integer,'
                'quantity double,'
                'price double'
                ')',
          );
          await deleteOldData(database);
        });
  } catch (error) {
    print(error);
  }
}

Future<void> deleteOldData(Database database) async {
  final oneYearAgo = DateTime.now()
      .subtract(const Duration(days: 365))
      .toIso8601String()
      .substring(0, 10);
  bool isRewardExists =
  await columnExists(database, 'reward', 'reward');
  if (isRewardExists) {
    await database.rawDelete('DELETE FROM reward WHERE reward is null');
  }
  final value = await database.rawQuery(
      'select id from salesInvoicesNew where dateAndTime < ?', [oneYearAgo]);
  for (final element in value) {
    await database.rawDelete(
        'DELETE FROM salesNew WHERE saleInvoice = ?', [element['id']]);
  }

  await database.delete(
    'purchaseNew',
    where: 'dateAndTime < ?',
    whereArgs: [oneYearAgo],
  );
  await database.delete(
    'returnSalesInvoice',
    where: 'dateAndTime < ?',
    whereArgs: [oneYearAgo],
  );
  await database.delete(
    'salesInvoicesNew',
    where: 'dateAndTime < ?',
    whereArgs: [oneYearAgo],
  );
}



Future<bool> columnExists(Database db, String tableName,
    String columnName) async {
  final List<Map<String, dynamic>> columns =
  await db.rawQuery('PRAGMA table_info($tableName)');
  return columns.any((column) => column['name'] == columnName);
}

Future<void> addColumnIfNotExists(Database db, String tableName,
    String columnName, String columnDefinition) async {
  if (!await columnExists(db, tableName, columnName)) {
    await db.execute(
        'ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition');
    print('Column $columnName added to $tableName');
  } else {
    print('Column $columnName already exists in $tableName');
  }
}

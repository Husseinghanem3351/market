import 'package:flutter/material.dart';
import 'package:market/global/database.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  State<AnalyticsDashboardScreen> createState() =>
      _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen> {
  bool isLoading = true;

  // KPIs
  double grossMarginRatio = 0;
  double inventoryTurnover = 0;
  bool hasInventorySnapshots = false;
  double avgTransactionValue = 0;
  double totalSales = 0;
  double totalProfit = 0;

  // Lists
  List<Map<String, dynamic>> mostSoldItems = [];
  List<Map<String, dynamic>> leastSoldItems = [];
  List<Map<String, dynamic>> mostSoldCategories = [];
  List<Map<String, dynamic>> leastSoldCategories = [];
  List<Map<String, dynamic>> categoryRanking = [];
  List<Map<String, dynamic>> globalRewardsChartData = [];
  List<Map<String, dynamic>> dailyReceiptsChartData = [];

  List<String> availableMonths = ['الكل'];
  String selectedMonth = 'الكل';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadAvailableMonths();
    await _loadAnalytics();
  }

  Future<void> _loadAvailableMonths() async {
    try {
      final result = await database.rawQuery(
          'SELECT DISTINCT SUBSTR(dateAndTime, 1, 7) as month FROM reward ORDER BY month DESC');
      List<String> months = result.map((e) => e['month'].toString()).toList();
      availableMonths = ['الكل', ...months];

      String currentMonth = DateTime.now().toString().substring(0, 7);
      if (months.contains(currentMonth)) {
        selectedMonth = currentMonth;
      } else if (months.isNotEmpty) {
        selectedMonth = months.first;
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _loadAnalytics() async {
    setState(() => isLoading = true);
    try {
      final invoiceFilter = selectedMonth == 'الكل'
          ? ''
          : "AND i.dateAndTime LIKE '$selectedMonth%'";
      final returnFilter = selectedMonth == 'الكل'
          ? ''
          : "AND r.dateAndTime LIKE '$selectedMonth%'";
      final snapshotFilter = selectedMonth == 'الكل'
          ? ''
          : "WHERE dateAndTime LIKE '$selectedMonth%'";

      // 1. Gross Margin Ratio (هامش الربح)
      final rewardResult = await database.rawQuery('''
        SELECT
          COALESCE((SELECT SUM(i.price) FROM salesInvoicesNew i WHERE 1=1 $invoiceFilter), 0)
            - COALESCE((SELECT SUM(r.price) FROM returnSalesInvoice r WHERE 1=1 $returnFilter), 0) AS totalSales,
          COALESCE((SELECT SUM(i.reward) FROM salesInvoicesNew i WHERE 1=1 $invoiceFilter), 0)
            - COALESCE((SELECT SUM(rs.price - COALESCE(p.buyingPrice, 0) * rs.quantity)
                FROM returnSales rs JOIN returnSalesInvoice r ON rs.saleInvoice = r.id
                LEFT JOIN productsNew p ON p.id = rs.productId WHERE 1=1 $returnFilter), 0) AS totalReward
      ''');
      totalSales =
          double.tryParse((rewardResult.first['totalSales'] ?? 0).toString()) ??
              0;
      totalProfit = double.tryParse(
              (rewardResult.first['totalReward'] ?? 0).toString()) ??
          0;
      double cogs = totalSales - totalProfit;
      grossMarginRatio = totalSales > 0 ? (totalProfit / totalSales) * 100 : 0;

      // 2. Inventory Turnover (معدل دوران المخزون)
      // reward.balance is the only historical inventory-at-cost snapshot. It is
      // captured when that day's reward row is initialized, so average those
      // recorded snapshots over the same date period instead of fabricating one.
      final inventoryResult = await database.rawQuery(
          'SELECT AVG(balance) as inventoryValue FROM reward $snapshotFilter');
      double inventoryValue = double.tryParse(
              (inventoryResult.first['inventoryValue'] ?? 0).toString()) ??
          0;
      hasInventorySnapshots = inventoryValue > 0;
      inventoryTurnover = inventoryValue > 0 ? (cogs / inventoryValue) : 0;

      // 3. Average Transaction Value (متوسط قيمة الفاتورة)
      final invoiceResult = await database.rawQuery('''
        SELECT COUNT(*) AS invoicesCount, COALESCE(SUM(price), 0) AS invoiceSales
        FROM salesInvoicesNew i WHERE 1=1 $invoiceFilter
      ''');
      final invoicesCount = int.tryParse(
              (invoiceResult.first['invoicesCount'] ?? 0).toString()) ??
          0;
      final invoiceSales = double.tryParse(
              (invoiceResult.first['invoiceSales'] ?? 0).toString()) ??
          0;
      avgTransactionValue =
          invoicesCount > 0 ? invoiceSales / invoicesCount : 0;

      // 4. Most and Least Sold Items
      mostSoldItems = await database.rawQuery('''
        SELECT p.name AS productName, COALESCE(SUM(x.totalQty), 0) AS totalQty,
          COALESCE(SUM(x.totalSales), 0) AS totalSales
        FROM productsNew p
        LEFT JOIN (
          SELECT s.productId, SUM(s.quantity) AS totalQty, SUM(s.price) AS totalSales
          FROM salesNew s JOIN salesInvoicesNew i ON s.saleInvoice = i.id
          WHERE 1=1 $invoiceFilter
          GROUP BY s.productId
          UNION ALL
          SELECT rs.productId, -SUM(rs.quantity) AS totalQty, -SUM(rs.price) AS totalSales
          FROM returnSales rs JOIN returnSalesInvoice r ON rs.saleInvoice = r.id
          WHERE 1=1 $returnFilter
          GROUP BY rs.productId
        ) x ON x.productId = p.id
        GROUP BY p.id, p.name
        ORDER BY totalSales DESC
        LIMIT 10
      ''');

      leastSoldItems = await database.rawQuery('''
        SELECT p.name AS productName, COALESCE(SUM(x.totalQty), 0) AS totalQty,
          COALESCE(SUM(x.totalSales), 0) AS totalSales
        FROM productsNew p
        LEFT JOIN (
          SELECT s.productId, SUM(s.quantity) AS totalQty, SUM(s.price) AS totalSales
          FROM salesNew s JOIN salesInvoicesNew i ON s.saleInvoice = i.id
          WHERE 1=1 $invoiceFilter
          GROUP BY s.productId
          UNION ALL
          SELECT rs.productId, -SUM(rs.quantity) AS totalQty, -SUM(rs.price) AS totalSales
          FROM returnSales rs JOIN returnSalesInvoice r ON rs.saleInvoice = r.id
          WHERE 1=1 $returnFilter
          GROUP BY rs.productId
        ) x ON x.productId = p.id
        GROUP BY p.id, p.name
        ORDER BY totalSales ASC
        LIMIT 10
      ''');

      // 5. Category Ranking by Sales
      categoryRanking = await database.rawQuery('''
        SELECT COALESCE(c.categoryName, 'غير مصنف') as categoryName, SUM(s.quantity) as categoryQty, SUM(s.price) as categorySales
        FROM salesNew s
        LEFT JOIN productsNew p ON s.productId = p.id
        LEFT JOIN categories c ON p.categoryId = c.id
        JOIN salesInvoicesNew i ON s.saleInvoice = i.id
        WHERE 1=1 $invoiceFilter
        GROUP BY categoryName
        ORDER BY categorySales DESC
      ''');

      // 6. Most and Least Sold Categories (Qty based)
      mostSoldCategories = await database.rawQuery('''
        SELECT COALESCE(c.categoryName, 'غير مصنف') as categoryName, SUM(s.quantity) as totalQty, SUM(s.price) as totalSales
        FROM salesNew s
        LEFT JOIN productsNew p ON s.productId = p.id
        LEFT JOIN categories c ON p.categoryId = c.id
        JOIN salesInvoicesNew i ON s.saleInvoice = i.id
        WHERE 1=1 $invoiceFilter
        GROUP BY categoryName
        ORDER BY totalQty DESC
        LIMIT 10
      ''');

      leastSoldCategories = await database.rawQuery('''
        SELECT COALESCE(c.categoryName, 'غير مصنف') as categoryName, SUM(s.quantity) as totalQty, SUM(s.price) as totalSales
        FROM salesNew s
        LEFT JOIN productsNew p ON s.productId = p.id
        LEFT JOIN categories c ON p.categoryId = c.id
        JOIN salesInvoicesNew i ON s.saleInvoice = i.id
        WHERE 1=1 $invoiceFilter
        GROUP BY categoryName
        ORDER BY totalQty ASC
        LIMIT 10
      ''');

      globalRewardsChartData = await database.rawQuery('''
        SELECT month, SUM(totalReward) AS totalReward FROM (
          SELECT SUBSTR(dateAndTime, 1, 7) AS month, COALESCE(reward, 0) AS totalReward FROM salesInvoicesNew
          UNION ALL
          SELECT SUBSTR(r.dateAndTime, 1, 7) AS month,
            -SUM(rs.price - COALESCE(p.buyingPrice, 0) * rs.quantity) AS totalReward
          FROM returnSalesInvoice r JOIN returnSales rs ON rs.saleInvoice = r.id
          LEFT JOIN productsNew p ON p.id = rs.productId GROUP BY r.id
        ) GROUP BY month ORDER BY month DESC LIMIT 12
      ''');
      final currentMonth = DateTime.now().toString().substring(0, 7);
      dailyReceiptsChartData = await database.rawQuery('''
        SELECT day, SUM(amount) AS totalReceipts FROM (
          SELECT SUBSTR(dateAndTime, 1, 10) AS day, price AS amount
          FROM salesInvoicesNew WHERE customerId IS NULL AND SUBSTR(dateAndTime, 1, 7) = ?
          UNION ALL
          SELECT SUBSTR(date, 1, 10) AS day, amount FROM customerPaying
          WHERE SUBSTR(date, 1, 7) = ?
          UNION ALL
          SELECT SUBSTR(dateAndTime, 1, 10) AS day, -price AS amount
          FROM returnSalesInvoice WHERE SUBSTR(dateAndTime, 1, 7) = ?
        ) GROUP BY day ORDER BY day
      ''', [currentMonth, currentMonth, currentMonth]);
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text(
            'لوحة التحليل المالي والإحصائيات',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            if (availableMonths.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.deepPurple.shade100),
                    ),
                    child: DropdownButton<String>(
                      value: selectedMonth,
                      dropdownColor: Colors.white,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.arrow_drop_down,
                          color: Colors.deepPurple),
                      style: const TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                      items: availableMonths
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m == 'الكل' ? 'كل الأوقات' : m),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => selectedMonth = val);
                          _loadAnalytics();
                        }
                      },
                    ),
                  ),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث البيانات',
              onPressed: _initializeData,
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- KPIs ROW ---
                    Row(
                      children: [
                        _buildKpiCard(
                          title: 'نسبة هامش الربح',
                          value: '${grossMarginRatio.toStringAsFixed(1)}%',
                          subtitle: 'Gross Margin Ratio',
                          icon: Icons.pie_chart,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        _buildKpiCard(
                          title: 'معدل دوران المخزون',
                          value: hasInventorySnapshots
                              ? inventoryTurnover.toStringAsFixed(2)
                              : '—',
                          subtitle: hasInventorySnapshots
                              ? 'COGS ÷ متوسط المخزون المسجل'
                              : 'لا توجد لقطات مخزون لهذه الفترة',
                          icon: Icons.inventory_2,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        _buildKpiCard(
                          title: 'متوسط قيمة الفاتورة',
                          value:
                              '${avgTransactionValue.toStringAsFixed(1)} ل.س',
                          subtitle: 'Avg Transaction Value',
                          icon: Icons.receipt_long,
                          color: Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- GLOBAL REWARDS CHART ---
                    const Row(
                      children: [
                        Icon(Icons.bar_chart, color: Colors.purple),
                        SizedBox(width: 8),
                        Text('أرباح الفواتير حسب تاريخ الفاتورة (آخر 12 شهر)',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 220,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.purple.withValues(alpha: 0.3)),
                      ),
                      child: _SimpleChart(
                        data: globalRewardsChartData,
                        labelKey: 'month',
                        valueKey: 'totalReward',
                        tooltipSuffix: 'ل.س',
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Row(
                      children: [
                        Icon(Icons.payments_outlined, color: Colors.green),
                        SizedBox(width: 8),
                        Text('المبالغ المقبوضة يومياً هذا الشهر',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 220,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: _SimpleChart(
                        data: dailyReceiptsChartData,
                        labelKey: 'day',
                        valueKey: 'totalReceipts',
                        tooltipSuffix: 'ل.س',
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- MOST / LEAST SOLD ITEMS ---
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildListCard(
                            title: 'أكثر المواد مبيعاً',
                            icon: Icons.trending_up,
                            color: Colors.teal,
                            items: mostSoldItems,
                            isCategory: false,
                            emptyMessage: 'لا توجد مبيعات',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildListCard(
                            title: 'أقل المواد مبيعاً',
                            icon: Icons.trending_down,
                            color: Colors.redAccent,
                            items: leastSoldItems,
                            isCategory: false,
                            emptyMessage: 'لا توجد مبيعات',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- MOST / LEAST SOLD CATEGORIES ---
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildListCard(
                            title: 'أكثر الأصناف مبيعاً',
                            icon: Icons.category,
                            color: Colors.deepPurple,
                            items: mostSoldCategories,
                            isCategory: true,
                            emptyMessage: 'لا توجد مبيعات',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildListCard(
                            title: 'أقل الأصناف مبيعاً',
                            icon: Icons.category,
                            color: Colors.deepOrange,
                            items: leastSoldCategories,
                            isCategory: true,
                            emptyMessage: 'لا توجد مبيعات',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- CATEGORY RANKING ---
                    _buildCategoryRankingCard(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(icon, color: color),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Map<String, dynamic>> items,
    required bool isCategory,
    required String emptyMessage,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          if (items.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(emptyMessage),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(height: 16),
              itemBuilder: (context, index) {
                final item = items[index];
                final name = isCategory
                    ? (item['categoryName'] ?? 'غير مصنف')
                    : (item['productName'] ?? 'غير معروف');
                final qty = item['totalQty'] ?? 0;
                final sales = item['totalSales'] ?? 0;

                return InkWell(
                  onTap: isCategory
                      ? () =>
                          _showCategoryDetails(context, name.toString(), color)
                      : () =>
                          _showProductTrend(context, name.toString(), color),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${index + 1}. $name',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$sales ل.س',
                            style: TextStyle(
                                color: color, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '$qty قطعة',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _showProductTrend(
      BuildContext context, String productName, Color color) async {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              'حركة المبيعات: $productName',
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 18, color: color),
              textAlign: TextAlign.center,
            ),
            content: FutureBuilder<List<Map<String, dynamic>>>(
              future: database.rawQuery('''
                SELECT SUBSTR(i.dateAndTime, 1, 7) as month, SUM(s.quantity) as totalQty, SUM(s.price) as totalSales
                FROM salesNew s
                JOIN salesInvoicesNew i ON s.saleInvoice = i.id
                WHERE s.productName = ?
                GROUP BY month
                ORDER BY month DESC
              ''', [productName]),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                      height: 100,
                      child: Center(child: CircularProgressIndicator()));
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return const SizedBox(
                      height: 100, child: Center(child: Text('حدث خطأ')));
                }
                final data = snapshot.data!;
                if (data.isEmpty) {
                  return const SizedBox(
                      height: 100,
                      child: Center(child: Text('لا توجد مبيعات سابقة')));
                }

                return SizedBox(
                  width: double.maxFinite,
                  height: 300,
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: data.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final row = data[index];
                      final m = row['month'] ?? '';
                      final qty = row['totalQty'] ?? 0;
                      final sales = row['totalSales'] ?? 0;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.1),
                          child: Icon(Icons.calendar_month,
                              color: color, size: 20),
                        ),
                        title: Text(
                          m.toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('الكمية المباعة: $qty'),
                        trailing: Text(
                          '$sales ل.س',
                          style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child:
                    const Text('إغلاق', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showCategoryDetails(
      BuildContext context, String categoryName, Color color) async {
    String dateFilter = selectedMonth == 'الكل'
        ? ''
        : "AND i.dateAndTime LIKE '$selectedMonth%'";

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              'تفاصيل الصنف: $categoryName',
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 18, color: color),
              textAlign: TextAlign.center,
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    TabBar(
                      labelColor: color,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: color,
                      tabs: const [
                        Tab(text: 'أهم المنتجات'),
                        Tab(text: 'حركة المبيع'),
                        Tab(text: 'الأرباح'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: TabBarView(
                        children: [
                          // Tab 1: Top 20 products
                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: database.rawQuery('''
                              SELECT s.productName, SUM(s.quantity) as totalQty, SUM(s.price) as totalSales
                              FROM salesNew s
                              LEFT JOIN productsNew p ON s.productId = p.id
                              LEFT JOIN categories c ON p.categoryId = c.id
                              JOIN salesInvoicesNew i ON s.saleInvoice = i.id
                              WHERE COALESCE(c.categoryName, 'غير مصنف') = ? $dateFilter
                              GROUP BY s.productName
                              ORDER BY totalQty DESC
                              LIMIT 20
                            ''', [categoryName]),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }
                              if (snapshot.hasError || !snapshot.hasData) {
                                return const Center(child: Text('حدث خطأ'));
                              }
                              final data = snapshot.data!;
                              if (data.isEmpty) {
                                return const Center(
                                    child: Text('لا توجد مبيعات'));
                              }
                              return ListView.separated(
                                itemCount: data.length,
                                separatorBuilder: (context, index) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final row = data[index];
                                  final name =
                                      row['productName'] ?? 'غير معروف';
                                  final qty = row['totalQty'] ?? 0;
                                  final sales = row['totalSales'] ?? 0;
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundColor:
                                          color.withValues(alpha: 0.1),
                                      child: Text('${index + 1}',
                                          style: TextStyle(
                                              color: color,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    title: Text(name.toString(),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text('الكمية: $qty'),
                                    trailing: Text('$sales ل.س',
                                        style: TextStyle(
                                            color: Colors.green.shade700,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                  );
                                },
                              );
                            },
                          ),
                          // Tab 2: Trend
                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: database.rawQuery('''
                              SELECT SUBSTR(i.dateAndTime, 1, 7) as month, SUM(s.quantity) as totalQty, SUM(s.price) as totalSales
                              FROM salesNew s
                              LEFT JOIN productsNew p ON s.productId = p.id
                              LEFT JOIN categories c ON p.categoryId = c.id
                              JOIN salesInvoicesNew i ON s.saleInvoice = i.id
                              WHERE COALESCE(c.categoryName, 'غير مصنف') = ?
                              GROUP BY month
                              ORDER BY month DESC
                            ''', [categoryName]),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }
                              if (snapshot.hasError || !snapshot.hasData) {
                                return const Center(child: Text('حدث خطأ'));
                              }
                              final data = snapshot.data!;
                              if (data.isEmpty) {
                                return const Center(
                                    child: Text('لا توجد مبيعات سابقة'));
                              }
                              return Column(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: _SimpleChart(
                                      data: data,
                                      labelKey: 'month',
                                      valueKey: 'totalQty',
                                      tooltipSuffix: 'قطعة',
                                      color: color,
                                    ),
                                  ),
                                  const Divider(height: 1),
                                  Expanded(
                                    flex: 3,
                                    child: ListView.separated(
                                      itemCount: data.length,
                                      separatorBuilder: (context, index) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, index) {
                                        final row = data[index];
                                        final m = row['month'] ?? '';
                                        final qty = row['totalQty'] ?? 0;
                                        final sales = row['totalSales'] ?? 0;
                                        return ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: CircleAvatar(
                                            backgroundColor:
                                                color.withValues(alpha: 0.1),
                                            child: Icon(Icons.calendar_month,
                                                color: color, size: 20),
                                          ),
                                          title: Text(m.toString(),
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          subtitle:
                                              Text('الكمية المباعة: $qty'),
                                          trailing: Text('$sales ل.س',
                                              style: TextStyle(
                                                  color: Colors.green.shade700,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14)),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          // Tab 3: Monthly Rewards for Category
                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: database.rawQuery('''
                              SELECT SUBSTR(i.dateAndTime, 1, 7) as month, SUM(COALESCE(s.price, 0) - (COALESCE(p.buyingPrice, 0) * COALESCE(s.quantity, 0))) as totalRewards
                              FROM salesNew s
                              LEFT JOIN productsNew p ON s.productId = p.id
                              LEFT JOIN categories c ON p.categoryId = c.id
                              JOIN salesInvoicesNew i ON s.saleInvoice = i.id
                              WHERE COALESCE(c.categoryName, 'غير مصنف') = ?
                              GROUP BY month
                              ORDER BY month DESC
                              LIMIT 12
                            ''', [categoryName]),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }
                              if (snapshot.hasError || !snapshot.hasData) {
                                return const Center(child: Text('حدث خطأ'));
                              }
                              final data = snapshot.data!;
                              if (data.isEmpty) {
                                return const Center(
                                    child: Text('لا توجد مبيعات سابقة'));
                              }
                              return Column(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: _SimpleChart(
                                      data: data,
                                      labelKey: 'month',
                                      valueKey: 'totalRewards',
                                      tooltipSuffix: 'ل.س',
                                      color: Colors.green,
                                    ),
                                  ),
                                  const Divider(height: 1),
                                  Expanded(
                                    flex: 3,
                                    child: ListView.separated(
                                      itemCount: data.length,
                                      separatorBuilder: (context, index) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, index) {
                                        final row = data[index];
                                        final month = row['month'] ?? '';
                                        final rewards = double.tryParse(
                                                row['totalRewards']
                                                        ?.toString() ??
                                                    '0') ??
                                            0;
                                        return ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: CircleAvatar(
                                            backgroundColor: Colors.green
                                                .withValues(alpha: 0.1),
                                            child: const Icon(Icons.show_chart,
                                                color: Colors.green, size: 20),
                                          ),
                                          title: Text(month.toString(),
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          trailing: Text(
                                              'الربح: ${rewards.toStringAsFixed(1)}',
                                              style: TextStyle(
                                                  color: Colors.green.shade700,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13)),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child:
                    const Text('إغلاق', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryRankingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.category, color: Colors.deepPurple),
              SizedBox(width: 8),
              Text(
                'ترتيب الأصناف حسب إجمالي المبيعات',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          if (categoryRanking.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('لا توجد مبيعات مرتبطة بالأصناف'),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categoryRanking.length,
              separatorBuilder: (context, index) => const Divider(height: 16),
              itemBuilder: (context, index) {
                final item = categoryRanking[index];
                final name = item['categoryName'] ?? 'صنف غير معروف';
                final sales = item['categorySales'] ?? 0;
                double percentage = 0;
                if (totalSales > 0) {
                  percentage =
                      (double.parse(sales.toString()) / totalSales) * 100;
                }

                return InkWell(
                  onTap: () => _showCategoryDetails(
                      context, name.toString(), Colors.deepPurple),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple.shade700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: totalSales > 0
                                  ? (double.parse(sales.toString()) /
                                      totalSales)
                                  : 0,
                              backgroundColor: Colors.grey.shade200,
                              color: Colors.deepPurple,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$sales ل.س',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            '${percentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SimpleChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final String labelKey;
  final String valueKey;
  final String tooltipSuffix;
  final Color color;

  const _SimpleChart({
    required this.data,
    required this.labelKey,
    required this.valueKey,
    required this.tooltipSuffix,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('لا توجد بيانات للرسم البياني'));
    }

    double maxVal = 0;
    for (var row in data) {
      final val = double.tryParse(row[valueKey]?.toString() ?? '0') ?? 0;
      if (val > maxVal) maxVal = val;
    }
    if (maxVal <= 0) maxVal = 1; // Prevent division by zero or negative max

    final reversedData = data.reversed.toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: reversedData.map((row) {
          final label = row[labelKey]?.toString() ?? '';
          final val = double.tryParse(row[valueKey]?.toString() ?? '0') ?? 0;
          double heightF = val / maxVal;
          if (heightF < 0) heightF = 0; // Prevent crash on negative values
          if (heightF > 1) heightF = 1;

          return Expanded(
            child: Tooltip(
              message: '$label\n${val.toStringAsFixed(0)} $tooltipSuffix',
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    val.abs() >= 1000
                        ? '${(val / 1000).toStringAsFixed(1)}k'
                        : val.toStringAsFixed(0),
                    style: TextStyle(
                        fontSize: 10, color: val < 0 ? Colors.red : null),
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: FractionallySizedBox(
                      heightFactor: heightF,
                      child: Container(
                        width: 24,
                        decoration: BoxDecoration(
                          color: val < 0 ? Colors.red : color,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(label,
                      style: const TextStyle(fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

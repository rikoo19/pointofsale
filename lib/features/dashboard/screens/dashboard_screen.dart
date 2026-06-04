import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/product_provider.dart';
import '../../../core/providers/transaction_provider.dart';
import '../../../core/providers/category_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/providers/inventory_activity_provider.dart';
import '../../inventory/screens/inventory_activity_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Use WidgetsBinding to delay data loading until after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() async {
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final activityProvider = Provider.of<InventoryActivityProvider>(context, listen: false);
    
    final currentUserId = authProvider.currentUser?.id;
    
    await Future.wait([
      productProvider.loadProducts(userId: currentUserId),
      activityProvider.loadActivities(userId: currentUserId),
      transactionProvider.loadTransactions(userId: currentUserId),
      categoryProvider.loadCategories(userId: currentUserId),
      settingsProvider.loadSettings(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Text(
                        authProvider.currentUser?.name.substring(0, 1).toUpperCase() ?? 'U',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authProvider.currentUser?.name ?? 'User',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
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
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Message
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.waving_hand,
                            color: Colors.orange[600],
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Selamat datang, ${authProvider.currentUser?.name ?? 'User'}!',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now()),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Online Platform Statistics
              Consumer<TransactionProvider>(
                builder: (context, transactionProvider, child) {
                  final today = DateTime.now();
                  final startOfDay = DateTime(today.year, today.month, today.day);
                  final endOfDay = startOfDay.add(const Duration(days: 1));
                  
                  final todayTransactions = transactionProvider.getTransactionsByDateRange(startOfDay, endOfDay);
                  
                  // Calculate sales only for Cash and QRIS (Penjualan Hari Ini)
                  final cashQrisSales = todayTransactions
                      .where((t) => t.paymentMethod.toLowerCase() == 'cash' || 
                                   t.paymentMethod.toLowerCase() == 'qris')
                      .fold(0.0, (sum, t) => sum + t.total);
                  
                  // Calculate sales by payment method for each platform
                  final shopeeFoodSales = todayTransactions
                      .where((t) => t.paymentMethod.toLowerCase() == 'shopeefood')
                      .fold(0.0, (sum, t) => sum + t.total);
                  
                  final goFoodSales = todayTransactions
                      .where((t) => t.paymentMethod.toLowerCase() == 'gofood')
                      .fold(0.0, (sum, t) => sum + t.total);
                  
                  final grabFoodSales = todayTransactions
                      .where((t) => t.paymentMethod.toLowerCase() == 'grabfood')
                      .fold(0.0, (sum, t) => sum + t.total);

                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: 'Penjualan Hari Ini',
                              value: NumberFormat.currency(
                                locale: 'id_ID',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(cashQrisSales),
                              icon: Icons.attach_money,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              title: 'ShopeeFood',
                              value: NumberFormat.currency(
                                locale: 'id_ID',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(shopeeFoodSales),
                              icon: Icons.shopping_bag,
                              color: const Color(0xFFEE4D2D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: 'GoFood',
                              value: NumberFormat.currency(
                                locale: 'id_ID',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(goFoodSales),
                              icon: Icons.delivery_dining,
                              color: const Color(0xFF00AA13),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              title: 'GrabFood',
                              value: NumberFormat.currency(
                                locale: 'id_ID',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(grabFoodSales),
                              icon: Icons.restaurant,
                              color: const Color(0xFF00B14F),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Inventory Activities
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Aktivitas Inventory',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InventoryActivityScreen(),
                        ),
                      );
                    },
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInventoryActivitiesSection(),
              const SizedBox(height: 24),

              // Recent Transactions section removed per request
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryActivitiesSection() {
    return Consumer<InventoryActivityProvider>(
      builder: (context, activityProvider, child) {
        final todayActivities = activityProvider.todayActivities.take(2).toList();

        if (todayActivities.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.history,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada aktivitas hari ini',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          children: todayActivities.map((activity) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getActivityColor(activity.activityType).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getActivityIcon(activity.activityType),
                    color: _getActivityColor(activity.activityType),
                    size: 20,
                  ),
                ),
                title: Text(
                  activity.ingredientName,
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                ),
                subtitle: Text(
                  activity.activityLabel,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                trailing: Text(
                  DateFormat('HH:mm').format(activity.createdAt),
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  IconData _getActivityIcon(String activityType) {
    switch (activityType) {
      case 'add':
        return Icons.add_circle;
      case 'add_stock':
        return Icons.arrow_upward;
      case 'reduce_stock':
        return Icons.arrow_downward;
      case 'delete':
        return Icons.delete;
      default:
        return Icons.info;
    }
  }

  Color _getActivityColor(String activityType) {
    switch (activityType) {
      case 'add':
        return Colors.blue;
      case 'add_stock':
        return Colors.green;
      case 'reduce_stock':
        return Colors.orange;
      case 'delete':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

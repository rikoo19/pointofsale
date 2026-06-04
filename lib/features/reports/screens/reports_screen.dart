import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/transaction_provider.dart';
import '../../../core/providers/product_provider.dart';
import '../../../core/providers/auth_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final DateTime _selectedDate = DateTime.now();
  String _selectedPeriod = 'Hari Ini';
  final List<String> _periodOptions = ['Hari Ini', 'Minggu Ini', 'Bulan Ini', 'Custom'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.currentUser?.id;
    
    await Future.wait([
      transactionProvider.loadTransactions(userId: currentUserId),
      productProvider.loadProducts(userId: currentUserId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
                _updateDateRange();
              });
            },
            itemBuilder: (context) => _periodOptions.map((period) {
              return PopupMenuItem<String>(
                value: period,
                child: Text(period),
              );
            }).toList(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedPeriod,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Consumer2<TransactionProvider, ProductProvider>(
            builder: (context, transactionProvider, productProvider, child) {
              final dateRange = _getDateRange();
              final transactions = transactionProvider.getTransactionsByDateRange(
                dateRange['start']!,
                dateRange['end']!,
              );
              final totalSales = transactionProvider.getTotalSalesByDateRange(
                dateRange['start']!,
                dateRange['end']!,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Periode Laporan',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${DateFormat('dd MMM yyyy').format(dateRange['start']!)} - ${DateFormat('dd MMM yyyy').format(dateRange['end']!)}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Sales Overview
                  Text(
                    'Ringkasan Penjualan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSalesCard(
                          title: 'Total Penjualan',
                          value: NumberFormat.currency(
                            locale: 'id_ID',
                            symbol: 'Rp ',
                            decimalDigits: 0,
                          ).format(totalSales),
                          icon: Icons.attach_money,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSalesCard(
                          title: 'Jumlah Transaksi',
                          value: transactions.length.toString(),
                          icon: Icons.receipt_long,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSalesCard(
                          title: 'Rata-rata per Transaksi',
                          value: transactions.isNotEmpty
                              ? NumberFormat.currency(
                                  locale: 'id_ID',
                                  symbol: 'Rp ',
                                  decimalDigits: 0,
                                ).format(totalSales / transactions.length)
                              : 'Rp 0',
                          icon: Icons.trending_up,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSalesCard(
                          title: 'Stok Menipis',
                          value: productProvider.lowStockProducts.length.toString(),
                          icon: Icons.warning,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Top Products
                  Text(
                    'Produk Terlaris',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildTopProductsList(transactions),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Payment Methods
                  Text(
                    'Metode Pembayaran',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildPaymentMethodsChart(transactions),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Recent Transactions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Transaksi Terbaru',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to transactions screen
                        },
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...transactions.take(5).map((transaction) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue[100],
                          child: Icon(
                            Icons.receipt,
                            color: Colors.blue[700],
                          ),
                        ),
                        title: Text(
                          'Transaksi #${transaction.id.substring(4, 10)}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          DateFormat('dd MMM yyyy, HH:mm').format(transaction.createdAt),
                        ),
                        trailing: Text(
                          NumberFormat.currency(
                            locale: 'id_ID',
                            symbol: 'Rp ',
                            decimalDigits: 0,
                          ).format(transaction.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSalesCard({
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
                fontSize: 18,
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

  Widget _buildTopProductsList(List<dynamic> transactions) {
    // Calculate product sales
    Map<String, Map<String, dynamic>> productSales = {};
    
    for (final transaction in transactions) {
      for (final item in transaction.items) {
        final productId = item.productId;
        if (productSales.containsKey(productId)) {
          productSales[productId]!['quantity'] += item.quantity;
          productSales[productId]!['total'] += item.total;
        } else {
          productSales[productId] = {
            'name': item.productName,
            'quantity': item.quantity,
            'total': item.total,
          };
        }
      }
    }

    // Sort by quantity sold
    final sortedProducts = productSales.entries.toList()
      ..sort((a, b) => b.value['quantity'].compareTo(a.value['quantity']));

    if (sortedProducts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Belum ada data penjualan produk',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: sortedProducts.take(5).map((entry) {
        final product = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Terjual: ${product['quantity']} unit',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                ).format(product['total']),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPaymentMethodsChart(List<dynamic> transactions) {
    // Calculate payment method usage
    Map<String, int> paymentMethods = {};
    
    for (final transaction in transactions) {
      final method = transaction.paymentMethod;
      paymentMethods[method] = (paymentMethods[method] ?? 0) + 1;
    }

    if (paymentMethods.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Belum ada data metode pembayaran',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final total = paymentMethods.values.fold(0, (sum, count) => sum + count);

    return Column(
      children: paymentMethods.entries.map((entry) {
        final method = entry.key;
        final count = entry.value;
        final percentage = (count / total * 100).round();
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(_getPaymentMethodIcon(method)),
                      const SizedBox(width: 8),
                      Text(_getPaymentMethodLabel(method)),
                    ],
                  ),
                  Text('$count ($percentage%)'),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: count / total,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getPaymentMethodColor(method),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  IconData _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money;
      case 'card':
        return Icons.credit_card;
      case 'digital_wallet':
        return Icons.account_balance_wallet;
      default:
        return Icons.payment;
    }
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Tunai';
      case 'card':
        return 'Kartu';
      case 'digital_wallet':
        return 'E-Wallet';
      default:
        return method;
    }
  }

  Color _getPaymentMethodColor(String method) {
    switch (method) {
      case 'cash':
        return Colors.green;
      case 'card':
        return Colors.blue;
      case 'digital_wallet':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Map<String, DateTime> _getDateRange() {
    final now = DateTime.now();
    DateTime start, end;

    switch (_selectedPeriod) {
      case 'Hari Ini':
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        break;
      case 'Minggu Ini':
        final weekday = now.weekday;
        start = DateTime(now.year, now.month, now.day - weekday + 1);
        end = start.add(const Duration(days: 7));
        break;
      case 'Bulan Ini':
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 1);
        break;
      default:
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
    }

    return {'start': start, 'end': end};
  }

  void _updateDateRange() {
    // This method can be expanded to handle custom date selection
    setState(() {});
  }
}

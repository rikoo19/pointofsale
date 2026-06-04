import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/product_provider.dart';
import '../../../core/providers/category_provider.dart';
import '../../../core/providers/transaction_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/models/product.dart';
import '../../../core/models/transaction.dart';
import '../../../core/models/payment_method.dart';
import '../widgets/payment_method_dialog.dart';
import 'package:go_router/go_router.dart';

class MokaPosScreen extends StatefulWidget {
  const MokaPosScreen({super.key});

  @override
  State<MokaPosScreen> createState() => _MokaPosScreenState();
}

class _MokaPosScreenState extends State<MokaPosScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final currentUserId = authProvider.currentUser?.id;
      
      await Future.wait([
        productProvider.loadProducts(userId: currentUserId),
        categoryProvider.loadCategories(userId: currentUserId),
      ]);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Consumer3<ProductProvider, CategoryProvider, TransactionProvider>(
        builder: (context, productProvider, categoryProvider, transactionProvider, child) {
          if (productProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = _getFilteredProducts(productProvider.activeProducts);

          final media = MediaQuery.of(context);
          final isPortrait = media.orientation == Orientation.portrait;
          final isSmallWidth = media.size.width < 800;

          // Small phones or portrait: stack cart below products (scroll to view)
          if (isPortrait || isSmallWidth) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(child: _buildCategoryTabs(categoryProvider)),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: media.size.height * 0.5,
                    child: _buildProductsGrid(products, isCompact: true),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: media.size.height * 0.7,
                    child: Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: _buildCartSidebar(transactionProvider),
                    ),
                  ),
                ),
              ],
            );
          }

          // Wide screens: split view side by side
          return Row(
            children: [
              // Left side - Products
              Expanded(
                flex: 7,
                child: Column(
                  children: [
                    _buildHeader(),
                    _buildCategoryTabs(categoryProvider),
                    Expanded(child: _buildProductsGrid(products)),
                  ],
                ),
              ),
              // Right side - Cart
              Container(
                width: 400,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(-2, 0),
                    ),
                  ],
                ),
                child: _buildCartSidebar(transactionProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          // Search bar
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(CategoryProvider categoryProvider) {
    final categories = categoryProvider.activeCategories;
    
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // All category
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Semua'),
              selected: _selectedCategoryId == null,
              onSelected: (selected) {
                setState(() {
                  _selectedCategoryId = null;
                });
              },
              selectedColor: Colors.blue,
              labelStyle: TextStyle(
                color: _selectedCategoryId == null ? Colors.white : Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Dynamic categories
          ...categories.map((category) {
            final isSelected = _selectedCategoryId == category.id;
            final categoryColor = Color(int.parse(category.color?.replaceFirst('#', '0xFF') ?? '0xFF2196F3'));
            
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getIconData(category.icon),
                      size: 18,
                      color: isSelected ? Colors.white : categoryColor,
                    ),
                    const SizedBox(width: 6),
                    Text(category.name),
                  ],
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategoryId = selected ? category.id : null;
                  });
                },
                selectedColor: categoryColor,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildProductsGrid(List<Product> products, {bool isCompact = false}) {
    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No products found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final media = MediaQuery.of(context);
    int crossAxis = 4;
    if (isCompact || media.size.width < 500) {
      crossAxis = 2;
    } else if (media.size.width < 900) {
      crossAxis = 3;
    }

    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxis,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return _buildProductCard(product);
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        return GestureDetector(
          onTap: () {
            transactionProvider.addToCart(product);
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Product image placeholder
                AspectRatio(
                  aspectRatio: 1.2,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inventory_2,
                                size: 40,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Product',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Product info
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        NumberFormat.currency(
                          locale: 'id_ID',
                          symbol: 'Rp ',
                          decimalDigits: 0,
                        ).format(product.price),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blue[600],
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
    );
  }

  Widget _buildCartSidebar(TransactionProvider transactionProvider) {
    final cartItems = transactionProvider.currentCart;
    final subtotal = transactionProvider.subtotal;
    final tax = transactionProvider.tax;
    final total = transactionProvider.total;

    return Column(
      children: [
        // Cart header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey[200]!),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_cart, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'Current Order',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (cartItems.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        transactionProvider.clearCart();
                      },
                      child: const Text('Clear All'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // View Saved Bills button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/saved-bills'),
                  icon: const Icon(Icons.receipt_long, size: 18),
                  label: const Text('Pesanan Tersimpan'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: BorderSide(color: Colors.blue[600]!),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Cart items
        Expanded(
          child: cartItems.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No items in cart',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return _buildCartItem(item, transactionProvider);
                  },
                ),
        ),

        // Cart summary and checkout
        if (cartItems.isNotEmpty) _buildCartSummary(subtotal, tax, total, transactionProvider),
      ],
    );
  }

  Widget _buildCartItem(TransactionItem item, TransactionProvider transactionProvider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  transactionProvider.removeFromCart(item.productId);
                },
                icon: const Icon(Icons.close, size: 18),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Quantity controls
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        if (item.quantity > 1) {
                          transactionProvider.updateCartItemQuantity(
                            item.productId,
                            item.quantity - 1,
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: const Icon(Icons.remove, size: 16),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text(
                        'x${item.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        transactionProvider.updateCartItemQuantity(
                          item.productId,
                          item.quantity + 1,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: const Icon(Icons.add, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                ).format(item.totalPrice),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartSummary(double subtotal, double tax, double total, TransactionProvider transactionProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Column(
        children: [
          // Subtotal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sub-Total'),
              Text(
                NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                ).format(subtotal),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Discount
          if (transactionProvider.discountAmount > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Diskon ${transactionProvider.discountPercentage > 0 ? "(${transactionProvider.discountPercentage.toStringAsFixed(0)}%)" : ""}',
                      style: TextStyle(color: Colors.red[600]),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => transactionProvider.clearDiscount(),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.red[600],
                      ),
                    ),
                  ],
                ),
                Text(
                  '-${NumberFormat.currency(
                    locale: 'id_ID',
                    symbol: 'Rp ',
                    decimalDigits: 0,
                  ).format(transactionProvider.discountAmount)}',
                  style: TextStyle(color: Colors.red[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          
          // Add discount button
          if (transactionProvider.discountAmount == 0) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showDiscountDialog(context, transactionProvider),
                    icon: const Icon(Icons.percent, size: 16),
                    label: const Text('Add Discount'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      side: BorderSide(color: Colors.green[400]!),
                      foregroundColor: Colors.green[600],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          
          // Tax (includes service charge)
          Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text('${settingsProvider.taxLabel} (${settingsProvider.taxPercentage.toStringAsFixed(0)}%)'),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _showTaxSettingsDialog(context, settingsProvider),
                      child: Icon(
                        Icons.settings,
                        size: 16,
                        color: Colors.blue[600],
                      ),
                    ),
                  ],
                ),
                Text(
                  NumberFormat.currency(
                    locale: 'id_ID',
                    symbol: 'Rp ',
                    decimalDigits: 0,
                  ).format(tax),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          const Divider(),
          
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                ).format(total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: transactionProvider.currentCart.isEmpty
                      ? null
                      : () => _showSaveBillDialog(context, transactionProvider),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Save Bill'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: transactionProvider.currentCart.isEmpty
                      ? null
                      : () {
                          // TODO: Print bill
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Print Bill'),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Charge button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: transactionProvider.currentCart.isEmpty
                  ? null
                  : () {
                      _showPaymentDialog(context, total, transactionProvider);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Charge ${NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                ).format(total)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Product> _getFilteredProducts(List<Product> products) {
    var filtered = products;

    // Filter by category
    if (_selectedCategoryId != null) {
      filtered = filtered.where((product) => product.category == _selectedCategoryId).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((product) =>
        product.name.toLowerCase().contains(query) ||
        (product.description?.toLowerCase().contains(query) ?? false)
      ).toList();
    }

    return filtered;
  }

  void _showPaymentDialog(BuildContext context, double total, TransactionProvider transactionProvider) async {
    final result = await showDialog<PaymentResult>(
      context: context,
      builder: (context) => PaymentMethodDialog(totalAmount: total),
    );

    if (result != null && context.mounted) {
      _processPayment(context, transactionProvider, result);
    }
  }

  void _processPayment(BuildContext context, TransactionProvider transactionProvider, PaymentResult result) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      
      // Simpan total sebelum memproses transaksi (karena cart akan dikosongkan setelahnya)
      final transactionTotal = transactionProvider.total;
      
      await transactionProvider.processTransaction(
        userId: authProvider.currentUser?.id ?? '1',
        paymentMethod: result.method.value,
        productProvider: productProvider,
      );
      
      // Reload transactions to refresh pending bills list
      await transactionProvider.loadTransactions(userId: authProvider.currentUser?.id);
      
      if (mounted) {
        final currencyFormat = NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        );
        
        // Build success message with total and change info
        String message = 'Pembayaran Berhasil!\n';
        message += 'Total: ${currencyFormat.format(transactionTotal)}';
        
        if (result.method == PaymentMethod.cash && result.cashAmount != null) {
          final change = result.cashAmount! - transactionTotal;
          if (change > 0) {
            message += '\nKembalian: ${currencyFormat.format(change)}';
          } else {
            message += '\n(Uang Pas)';
          }
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pembayaran gagal: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSaveBillDialog(BuildContext context, TransactionProvider transactionProvider) {
    final descriptionController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Simpan Pesanan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Masukkan deskripsi untuk pesanan ini (opsional)',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Contoh: Meja 5, Pelanggan VIP, dll',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                enabled: !isSaving,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isSaving ? null : () async {
                setState(() {
                  isSaving = true;
                });

                try {
                  final authProvider = Provider.of<AuthProvider>(context, listen: false);
                  final productProvider = Provider.of<ProductProvider>(context, listen: false);

                  await transactionProvider.savePendingBill(
                    userId: authProvider.currentUser?.id ?? '1',
                    description: descriptionController.text.trim(),
                    productProvider: productProvider,
                  );

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pesanan berhasil disimpan'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal menyimpan: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } finally {
                  if (context.mounted) {
                    setState(() {
                      isSaving = false;
                    });
                  }
                }
              },
              child: isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDiscountDialog(BuildContext context, TransactionProvider transactionProvider) {
    final amountController = TextEditingController();
    final percentageController = TextEditingController();
    bool isPercentage = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Discount'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Toggle between percentage and amount
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('Percentage'),
                      value: true,
                      groupValue: isPercentage,
                      onChanged: (value) {
                        setState(() {
                          isPercentage = value!;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('Amount'),
                      value: false,
                      groupValue: isPercentage,
                      onChanged: (value) {
                        setState(() {
                          isPercentage = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Input field
              if (isPercentage) ...[
                TextField(
                  controller: percentageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Discount Percentage',
                    suffixText: '%',
                    border: OutlineInputBorder(),
                  ),
                ),
              ] else ...[
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Discount Amount',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Quick percentage buttons
              if (isPercentage) ...[
                const Text('Quick Select:', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [5, 10, 15, 20, 25].map((percent) => 
                    OutlinedButton(
                      onPressed: () {
                        percentageController.text = percent.toString();
                      },
                      child: Text('$percent%'),
                    ),
                  ).toList(),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (isPercentage) {
                  final percentage = double.tryParse(percentageController.text) ?? 0;
                  if (percentage > 0 && percentage <= 100) {
                    transactionProvider.applyDiscountPercentage(percentage);
                    Navigator.pop(context);
                  }
                } else {
                  final amount = double.tryParse(amountController.text) ?? 0;
                  if (amount > 0 && amount <= transactionProvider.subtotal) {
                    transactionProvider.applyDiscountAmount(amount);
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTaxSettingsDialog(BuildContext context, SettingsProvider settingsProvider) {
    final taxPercentageController = TextEditingController(
      text: settingsProvider.taxPercentage.toStringAsFixed(1),
    );
    final taxLabelController = TextEditingController(
      text: settingsProvider.taxLabel,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tax Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tax Label
            TextField(
              controller: taxLabelController,
              decoration: const InputDecoration(
                labelText: 'Tax Label',
                hintText: 'e.g., Pajak & Service',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            // Tax Percentage
            TextField(
              controller: taxPercentageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tax Percentage',
                suffixText: '%',
                hintText: 'e.g., 10',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            // Quick percentage buttons
            const Text('Quick Select:', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [0, 5, 10, 11, 15, 20].map((percent) => 
                OutlinedButton(
                  onPressed: () {
                    taxPercentageController.text = percent.toString();
                  },
                  child: Text('$percent%'),
                ),
              ).toList(),
            ),
            
            const SizedBox(height: 16),
            
            // Info text
            Text(
              'Tax will be calculated from subtotal (after discount)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final percentage = double.tryParse(taxPercentageController.text) ?? 0;
              final label = taxLabelController.text.trim();
              
              if (percentage >= 0 && percentage <= 100 && label.isNotEmpty) {
                await settingsProvider.updateTaxRate(percentage / 100);
                await settingsProvider.updateTaxLabel(label);
                
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tax settings updated successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String? iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'local_cafe':
        return Icons.local_cafe;
      case 'fastfood':
        return Icons.fastfood;
      case 'local_bar':
        return Icons.local_bar;
      case 'cake':
        return Icons.cake;
      default:
        return Icons.category;
    }
  }
}

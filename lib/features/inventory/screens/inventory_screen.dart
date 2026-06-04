import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/ingredient_provider.dart';
import '../../../core/providers/inventory_activity_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/ingredient.dart';
import 'add_ingredient_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadIngredients();
    });
  }

  Future<void> _loadIngredients() async {
    final ingredientProvider = Provider.of<IngredientProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.currentUser?.id;
    await ingredientProvider.loadIngredients(userId: currentUserId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Bahan Baku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadIngredients,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari bahan baku...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Ingredients List
          Expanded(
            child: Consumer<IngredientProvider>(
              builder: (context, ingredientProvider, child) {
                if (ingredientProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                List<Ingredient> filteredIngredients = _searchQuery.isEmpty
                    ? ingredientProvider.activeIngredients
                    : ingredientProvider.searchIngredients(_searchQuery);

                if (filteredIngredients.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Belum ada bahan baku'
                              : 'Bahan baku tidak ditemukan',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadIngredients,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredIngredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = filteredIngredients[index];
                      return _buildIngredientCard(ingredient, ingredientProvider);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddIngredientScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Bahan'),
      ),
    );
  }

  Widget _buildIngredientCard(Ingredient ingredient, IngredientProvider provider) {
    final isLowStock = ingredient.isLowStock;
    final stockController = TextEditingController();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Icon, Name, Delete Button
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isLowStock ? Colors.red[50] : Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.inventory_2,
                    color: isLowStock ? Colors.red : Colors.blue,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ingredient.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.inventory, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            'Stok: ${ingredient.stock.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: isLowStock ? Colors.red[600] : Colors.grey[600],
                              fontSize: 13,
                              fontWeight: isLowStock ? FontWeight.w500 : FontWeight.normal,
                            ),
                          ),
                          if (isLowStock) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red[100],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Stok Menipis',
                                style: TextStyle(
                                  color: Colors.red[700],
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteIngredient(ingredient, provider),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Stock Control: - Button, Input Field, + Button
            Row(
              children: [
                // Minus Button
                SizedBox(
                  width: 40,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => _showStockDialog(ingredient, provider, false, stockController),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.remove, color: Colors.white, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                // Input Field
                Expanded(
                  child: TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: 'Jumlah',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Plus Button
                SizedBox(
                  width: 40,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => _showStockDialog(ingredient, provider, true, stockController),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showStockDialog(Ingredient ingredient, IngredientProvider provider, bool isAdding, TextEditingController stockController) async {
    final amount = double.tryParse(stockController.text);
    
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan jumlah yang valid'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final newStock = isAdding 
        ? ingredient.stock + amount
        : ingredient.stock - amount;
    
    if (newStock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stok tidak boleh negatif'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Show confirmation dialog with reason and name
    final reasonController = TextEditingController();
    final nameController = TextEditingController();
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAdding ? 'Konfirmasi Tambah Stok' : 'Konfirmasi Kurangi Stok'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ingredient.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text('Perubahan: ${ingredient.stock.toStringAsFixed(0)} → ${newStock.toStringAsFixed(0)}'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  labelText: 'Alasan *',
                  hintText: 'Contoh: Pembelian baru, Rusak, dll',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Penanggung Jawab *',
                  hintText: 'Nama Anda',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isEmpty || nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Alasan dan nama harus diisi'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              Navigator.pop(context, true);
            },
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );
    
    if (confirmed != true) {
      reasonController.dispose();
      nameController.dispose();
      return;
    }
    
    try {
      final activityProvider = Provider.of<InventoryActivityProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.currentUser?.id;
      
      await provider.updateStock(ingredient.id, newStock);
      
      // Log activity with reason and name
      if (currentUserId != null) {
        if (isAdding) {
          await activityProvider.logAddStock(
            userId: currentUserId,
            ingredientId: ingredient.id,
            ingredientName: ingredient.name,
            stockBefore: ingredient.stock,
            stockAfter: newStock,
            reason: reasonController.text.trim(),
            responsiblePerson: nameController.text.trim(),
          );
        } else {
          await activityProvider.logReduceStock(
            userId: currentUserId,
            ingredientId: ingredient.id,
            ingredientName: ingredient.name,
            stockBefore: ingredient.stock,
            stockAfter: newStock,
            reason: reasonController.text.trim(),
            responsiblePerson: nameController.text.trim(),
          );
        }
      }
      
      stockController.clear();
      reasonController.dispose();
      nameController.dispose();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAdding 
                  ? 'Stok berhasil ditambahkan'
                  : 'Stok berhasil dikurangi',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      reasonController.dispose();
      nameController.dispose();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui stok: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _deleteIngredient(Ingredient ingredient, IngredientProvider provider) {
    final reasonController = TextEditingController();
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Bahan Baku'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Yakin ingin menghapus ${ingredient.name}?'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  labelText: 'Alasan Penghapusan *',
                  hintText: 'Contoh: Tidak digunakan lagi, dll',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Penanggung Jawab *',
                  hintText: 'Nama Anda',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              reasonController.dispose();
              nameController.dispose();
              Navigator.pop(context);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.trim().isEmpty || nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Alasan dan nama harus diisi'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              
              final activityProvider = Provider.of<InventoryActivityProvider>(context, listen: false);
              
              // Log activity before delete
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              final currentUserId = authProvider.currentUser?.id;
              if (currentUserId != null) {
                await activityProvider.logDeleteIngredient(
                  userId: currentUserId,
                  ingredientId: ingredient.id,
                  ingredientName: ingredient.name,
                  lastStock: ingredient.stock,
                  reason: reasonController.text.trim(),
                  responsiblePerson: nameController.text.trim(),
                );
              }
              
              await provider.deleteIngredient(ingredient.id, userId: currentUserId);
              
              reasonController.dispose();
              nameController.dispose();
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Bahan baku berhasil dihapus'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

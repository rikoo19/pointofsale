import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== PRODUCTS ====================

  /// Add or update product in Firestore (scoped by user)
  Future<bool> saveProduct(String userId, Map<String, dynamic> product) async {
    try {
      final productId = product['id'] as String;
      
      await _firestore.collection('users').doc(userId).collection('products').doc(productId).set({
        ...product,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('🔥 Firestore: Product saved - $productId');
      return true;
    } catch (e) {
      print('❌ Save product error: $e');
      return false;
    }
  }

  /// Get all products from Firestore (scoped by user)
  Future<List<Map<String, dynamic>>> getProducts(String userId) async {
    try {
      final snapshot = await _firestore.collection('users').doc(userId).collection('products').get();
      
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('❌ Get products error: $e');
      return [];
    }
  }

  /// Delete product from Firestore (scoped by user)
  Future<bool> deleteProduct(String userId, String productId) async {
    try {
      await _firestore.collection('users').doc(userId).collection('products').doc(productId).delete();
      
      print('🔥 Firestore: Product deleted - $productId');
      return true;
    } catch (e) {
      print('❌ Delete product error: $e');
      return false;
    }
  }

  // ==================== CATEGORIES ====================

  /// Add or update category in Firestore
  Future<bool> saveCategory(Map<String, dynamic> category) async {
    try {
      final categoryId = category['id'] as String;
      
      await _firestore.collection('categories').doc(categoryId).set({
        ...category,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('🔥 Firestore: Category saved - $categoryId');
      return true;
    } catch (e) {
      print('❌ Save category error: $e');
      return false;
    }
  }

  /// Get all categories from Firestore
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('❌ Get categories error: $e');
      return [];
    }
  }

  /// Delete category from Firestore
  Future<bool> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories').doc(categoryId).delete();
      
      print('🔥 Firestore: Category deleted - $categoryId');
      return true;
    } catch (e) {
      print('❌ Delete category error: $e');
      return false;
    }
  }

  // ==================== TRANSACTIONS ====================

  /// Add transaction to Firestore
  Future<bool> saveTransaction(Map<String, dynamic> transaction) async {
    try {
      final transactionId = transaction['id'] as String;
      
      await _firestore.collection('transactions').doc(transactionId).set({
        ...transaction,
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('🔥 Firestore: Transaction saved - $transactionId');
      return true;
    } catch (e) {
      print('❌ Save transaction error: $e');
      return false;
    }
  }

  /// Get all transactions from Firestore
  Future<List<Map<String, dynamic>>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query query = _firestore.collection('transactions');

      if (startDate != null) {
        query = query.where('date', isGreaterThanOrEqualTo: startDate.toIso8601String());
      }

      if (endDate != null) {
        query = query.where('date', isLessThanOrEqualTo: endDate.toIso8601String());
      }

      final snapshot = await query.get();
      
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('❌ Get transactions error: $e');
      return [];
    }
  }

  // ==================== INGREDIENTS ====================

  /// Add or update ingredient in Firestore (scoped by user)
  Future<bool> saveIngredient(String userId, Map<String, dynamic> ingredient) async {
    try {
      final ingredientId = ingredient['id'] as String;
      
      await _firestore.collection('users').doc(userId).collection('ingredients').doc(ingredientId).set({
        ...ingredient,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('🔥 Firestore: Ingredient saved - $ingredientId');
      return true;
    } catch (e) {
      print('❌ Save ingredient error: $e');
      return false;
    }
  }

  /// Get all ingredients from Firestore (scoped by user)
  Future<List<Map<String, dynamic>>> getIngredients(String userId) async {
    try {
      final snapshot = await _firestore.collection('users').doc(userId).collection('ingredients').get();
      
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('❌ Get ingredients error: $e');
      return [];
    }
  }

  /// Delete ingredient from Firestore (scoped by user)
  Future<bool> deleteIngredient(String userId, String ingredientId) async {
    try {
      await _firestore.collection('users').doc(userId).collection('ingredients').doc(ingredientId).delete();
      
      print('🔥 Firestore: Ingredient deleted - $ingredientId');
      return true;
    } catch (e) {
      print('❌ Delete ingredient error: $e');
      return false;
    }
  }

  // ==================== BATCH OPERATIONS ====================

  /// Batch upload multiple items
  Future<bool> batchUpload(String collection, List<Map<String, dynamic>> items) async {
    try {
      final batch = _firestore.batch();

      for (var item in items) {
        final docRef = _firestore.collection(collection).doc(item['id'] as String);
        batch.set(docRef, {
          ...item,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      await batch.commit();
      
      print('🔥 Firestore: Batch upload completed - ${items.length} items');
      return true;
    } catch (e) {
      print('❌ Batch upload error: $e');
      return false;
    }
  }

  // ==================== SYNC STATUS ====================

  /// Get last sync timestamp for a collection
  Future<DateTime?> getLastSyncTime(String userId, String collection) async {
    try {
      final doc = await _firestore
          .collection('sync_status')
          .doc('$userId\_$collection')
          .get();

      if (!doc.exists) return null;

      final timestamp = doc.data()?['lastSync'] as Timestamp?;
      return timestamp?.toDate();
    } catch (e) {
      print('❌ Get last sync time error: $e');
      return null;
    }
  }

  /// Update last sync timestamp
  Future<bool> updateLastSyncTime(String userId, String collection) async {
    try {
      await _firestore
          .collection('sync_status')
          .doc('$userId\_$collection')
          .set({
        'userId': userId,
        'collection': collection,
        'lastSync': FieldValue.serverTimestamp(),
      });

      print('🔥 Firestore: Sync time updated - $collection');
      return true;
    } catch (e) {
      print('❌ Update sync time error: $e');
      return false;
    }
  }
}

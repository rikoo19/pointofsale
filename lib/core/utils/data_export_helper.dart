import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../services/hive_service.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class DataExportHelper {
  static Future<void> exportAllDataFromHive() async {
    if (!kIsWeb) {
      print('❌ This function only works on web');
      return;
    }

    try {
      print('📦 Exporting data from Hive...');
      
      final exportData = {
        'users': [],
        'products': [],
        'ingredients': [],
        'categories': [],
        'transactions': [],
        'settings': {},
        'exported_at': DateTime.now().toIso8601String(),
      };

      // Export users
      final usersBox = HiveService.instance.usersBox;
      for (var key in usersBox.keys) {
        final userData = usersBox.get(key);
        if (userData != null) {
          exportData['users']!.add(Map<String, dynamic>.from(userData as Map));
        }
      }
      print('✅ Exported ${exportData['users']!.length} users');

      // Export products
      final productsBox = HiveService.instance.productsBox;
      for (var key in productsBox.keys) {
        final productData = productsBox.get(key);
        if (productData != null) {
          exportData['products']!.add(Map<String, dynamic>.from(productData as Map));
        }
      }
      print('✅ Exported ${exportData['products']!.length} products');

      // Export ingredients
      final ingredientsBox = HiveService.instance.ingredientsBox;
      for (var key in ingredientsBox.keys) {
        final ingredientData = ingredientsBox.get(key);
        if (ingredientData != null) {
          exportData['ingredients']!.add(Map<String, dynamic>.from(ingredientData as Map));
        }
      }
      print('✅ Exported ${exportData['ingredients']!.length} ingredients');

      // Export categories
      final categoriesBox = HiveService.instance.categoriesBox;
      for (var key in categoriesBox.keys) {
        final categoryData = categoriesBox.get(key);
        if (categoryData != null) {
          exportData['categories']!.add(Map<String, dynamic>.from(categoryData as Map));
        }
      }
      print('✅ Exported ${exportData['categories']!.length} categories');

      // Export transactions
      final transactionsBox = HiveService.instance.transactionsBox;
      for (var key in transactionsBox.keys) {
        final transactionData = transactionsBox.get(key);
        if (transactionData != null) {
          exportData['transactions']!.add(Map<String, dynamic>.from(transactionData as Map));
        }
      }
      print('✅ Exported ${exportData['transactions']!.length} transactions');

      // Convert to JSON
      final jsonString = JsonEncoder.withIndent('  ').convert(exportData);
      
      // Download as file
      final bytes = utf8.encode(jsonString);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..style.display = 'none'
        ..download = 'pos_data_export_${DateTime.now().millisecondsSinceEpoch}.json';
      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);

      print('✅ Data exported successfully! Check your Downloads folder.');
    } catch (e) {
      print('❌ Error exporting data: $e');
    }
  }
}

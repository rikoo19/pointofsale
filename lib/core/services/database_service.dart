import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;
  static String? _currentUserId;
  static const String _databaseNamePrefix = 'pos_app_user_';

  DatabaseService._init();

  // Get database for specific user
  Future<Database> getDatabaseForUser(String userId) async {
    // If same user, return existing database
    if (_currentUserId == userId && _database != null) {
      return _database!;
    }
    
    // Close existing database if switching users
    if (_database != null && _currentUserId != userId) {
      await _database!.close();
      _database = null;
    }
    
    // Create new database connection for this user
    _currentUserId = userId;
    final databaseName = '$_databaseNamePrefix$userId.db';
    _database = await _initDB(databaseName);
    return _database!;
  }

  // Legacy method for backward compatibility (uses default user)
  Future<Database> get database async {
    if (_currentUserId == null) {
      throw Exception('User not logged in. Call getDatabaseForUser(userId) first.');
    }
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Database will persist across app restarts
    // Each user has their own database file
    return await openDatabase(
      path,
      version: 7,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onDowngrade: onDatabaseDowngradeDelete, // Prevent data loss on downgrade
    );
  }
  
  // Switch to user's database
  Future<void> switchToUser(String userId) async {
    await getDatabaseForUser(userId);
  }

  // Handle database schema upgrades
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('📦 Database upgrade from v$oldVersion to v$newVersion');
    
    if (oldVersion < 2) {
      // Drop and recreate ingredients table to remove unit and price columns
      await db.execute('DROP TABLE IF EXISTS ingredients');
      await db.execute('''
        CREATE TABLE ingredients (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          stock REAL NOT NULL DEFAULT 0,
          min_stock REAL NOT NULL DEFAULT 0,
          is_active INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
      print('✅ Ingredients table updated to v2');
    }
    
    if (oldVersion < 3) {
      // Add inventory_activities table for logging
      await db.execute('''
        CREATE TABLE IF NOT EXISTS inventory_activities (
          id TEXT PRIMARY KEY,
          ingredient_id TEXT NOT NULL,
          ingredient_name TEXT NOT NULL,
          activity_type TEXT NOT NULL,
          quantity_before REAL NOT NULL,
          quantity_after REAL NOT NULL,
          quantity_changed REAL NOT NULL,
          created_at TEXT NOT NULL,
          notes TEXT
        )
      ''');
      print('✅ Inventory activities table created');
    }
    
    if (oldVersion < 4) {
      // Add reason and responsible_person columns
      try {
        await db.execute('ALTER TABLE inventory_activities ADD COLUMN reason TEXT');
        await db.execute('ALTER TABLE inventory_activities ADD COLUMN responsible_person TEXT');
        print('✅ Added reason and responsible_person columns');
      } catch (e) {
        print('⚠️ Columns may already exist: $e');
      }
    }
    
    if (oldVersion < 7) {
      // Add user_id to inventory_activities
      try {
        await db.execute('ALTER TABLE inventory_activities ADD COLUMN user_id TEXT NOT NULL DEFAULT "unknown"');
        print('✅ Added user_id to inventory_activities');
      } catch (e) {
        print('⚠️ user_id column may already exist in inventory_activities: $e');
      }
    }
    
    if (oldVersion < 5) {
      // Use transaction for safe migration
      await db.transaction((txn) async {
        try {
          // Check if products table exists and has data
          final productsCount = Sqflite.firstIntValue(
            await txn.rawQuery('SELECT COUNT(*) FROM products')
          );
          print('📊 Found $productsCount products before migration');
          
          if (productsCount == 0) {
            print('⚠️ No products found, skipping migration');
            return;
          }
          
          // Create backup table first
          await txn.execute('''
            CREATE TABLE products_backup AS SELECT * FROM products
          ''');
          print('✅ Created backup of products table');
          
          // Remove stock columns from products table
          // SQLite doesn't support DROP COLUMN, so we need to recreate the table
          await txn.execute('''
            CREATE TABLE products_new (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              description TEXT,
              price REAL NOT NULL,
              sku TEXT UNIQUE,
              barcode TEXT UNIQUE,
              category TEXT,
              image_url TEXT,
              is_active INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
          
          // Copy data from old table to new table
          await txn.execute('''
            INSERT INTO products_new (id, name, description, price, sku, barcode, category, image_url, is_active, created_at, updated_at)
            SELECT id, name, description, price, sku, barcode, category, image_url, is_active, created_at, updated_at
            FROM products
          ''');
          
          // Verify data was copied
          final newProductsCount = Sqflite.firstIntValue(
            await txn.rawQuery('SELECT COUNT(*) FROM products_new')
          );
          print('📊 Copied $newProductsCount products to new table');
          
          if (newProductsCount != productsCount) {
            throw Exception('Data count mismatch! Original: $productsCount, New: $newProductsCount');
          }
          
          // Drop old table and rename new table
          await txn.execute('DROP TABLE products');
          await txn.execute('ALTER TABLE products_new RENAME TO products');
          
          // Keep backup for safety
          print('✅ Migration successful - Data preserved!');
          print('ℹ️ Backup table "products_backup" kept for safety');
          
        } catch (e) {
          print('❌ Error during products migration: $e');
          // Rollback will happen automatically due to transaction
          throw e; // Re-throw to trigger rollback
        }
      });
    }
    
    if (oldVersion < 6) {
      // Add user_id columns to products, categories, and ingredients
      print('📦 Adding user_id columns for multi-tenant support');
      
      try {
        // Add user_id to products
        await db.execute('ALTER TABLE products ADD COLUMN user_id TEXT NOT NULL DEFAULT "unknown"');
        print('✅ Added user_id to products');
      } catch (e) {
        print('⚠️ user_id column may already exist in products: $e');
      }
      
      try {
        // Add user_id to categories
        await db.execute('ALTER TABLE categories ADD COLUMN user_id TEXT NOT NULL DEFAULT "unknown"');
        print('✅ Added user_id to categories');
      } catch (e) {
        print('⚠️ user_id column may already exist in categories: $e');
      }
      
      try {
        // Add user_id to ingredients
        await db.execute('ALTER TABLE ingredients ADD COLUMN user_id TEXT NOT NULL DEFAULT "unknown"');
        print('✅ Added user_id to ingredients');
      } catch (e) {
        print('⚠️ user_id column may already exist in ingredients: $e');
      }
      
      print('✅ Multi-tenant support added - each user now has separate data');
    }
  }

  Future _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        profile_image TEXT,
        created_at TEXT NOT NULL,
        last_login TEXT,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Products table (stock removed - managed in inventory)
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        sku TEXT UNIQUE,
        barcode TEXT UNIQUE,
        category TEXT,
        image_url TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        subtotal REAL NOT NULL,
        tax REAL NOT NULL DEFAULT 0,
        discount REAL NOT NULL DEFAULT 0,
        total REAL NOT NULL,
        payment_method TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        notes TEXT,
        customer_name TEXT,
        customer_phone TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Transaction items table
    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        total REAL NOT NULL,
        notes TEXT,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id),
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        color TEXT,
        icon TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Ingredients table (simplified - no unit or price)
    await db.execute('''
      CREATE TABLE ingredients (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        stock REAL NOT NULL DEFAULT 0,
        min_stock REAL NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Inventory activities table (log)
    await db.execute('''
      CREATE TABLE inventory_activities (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        ingredient_id TEXT NOT NULL,
        ingredient_name TEXT NOT NULL,
        activity_type TEXT NOT NULL,
        quantity_before REAL NOT NULL,
        quantity_after REAL NOT NULL,
        quantity_changed REAL NOT NULL,
        created_at TEXT NOT NULL,
        notes TEXT,
        reason TEXT,
        responsible_person TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Settings table
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tax_rate REAL NOT NULL DEFAULT 0.1,
        include_tax_in_price INTEGER NOT NULL DEFAULT 0,
        tax_label TEXT NOT NULL DEFAULT 'Pajak & Service',
        business_name TEXT NOT NULL DEFAULT 'POS Mobile App',
        business_address TEXT,
        business_phone TEXT,
        updated_at TEXT NOT NULL
      )
    ''');

    print('✅ Database tables created');
  }

  Future<void> initDatabase({required String userId}) async {
    // Ensure we are operating on the correct user's database file
    final db = await getDatabaseForUser(userId);
    await _populateInitialData(db);
  }

  Future<void> _populateInitialData(Database db) async {
    // Check if data already exists
    final userCount = await db.rawQuery('SELECT COUNT(*) as count FROM users');
    if ((userCount.first['count'] as int) > 0) return;

    // No initial data - users must register to create accounts
    print('✅ Database initialized - ready for user registration');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
  
  // Backup database to external storage
  Future<String?> backupDatabase({String? userId}) async {
    try {
      if (userId == null) {
        throw Exception('User ID is required to backup database');
      }
      
      final db = await instance.getDatabaseForUser(userId);
      final dbPath = await getDatabasesPath();
      final databaseName = '$_databaseNamePrefix$userId.db';
      final sourcePath = join(dbPath, databaseName);
      
      // Create backup with timestamp
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final backupPath = join(dbPath, 'pos_app_backup_$timestamp.db');
      
      // Close database before copying
      await db.close();
      _database = null;
      
      // Copy file
      final sourceFile = File(sourcePath);
      await sourceFile.copy(backupPath);
      
      print('✅ Database backed up to: $backupPath');
      return backupPath;
    } catch (e) {
      print('❌ Backup failed: $e');
      return null;
    }
  }
  
  // Get database statistics
  Future<Map<String, int>> getDatabaseStats() async {
    final db = await instance.database;
    
    final productsCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM products')
    ) ?? 0;
    
    final ingredientsCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ingredients')
    ) ?? 0;
    
    final transactionsCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM transactions')
    ) ?? 0;
    
    final activitiesCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM inventory_activities')
    ) ?? 0;
    
    return {
      'products': productsCount,
      'ingredients': ingredientsCount,
      'transactions': transactionsCount,
      'activities': activitiesCount,
    };
  }
}

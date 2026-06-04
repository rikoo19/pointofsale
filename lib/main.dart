import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/product_provider.dart';
import 'core/providers/transaction_provider.dart';
import 'core/providers/category_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/ingredient_provider.dart';
import 'core/providers/inventory_activity_provider.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  
  
  // Initialize date formatting for locale support
  try {
    await initializeDateFormatting('id_ID', null);
  } catch (e) {
    print('Date formatting initialization failed: $e');
  }
  
  
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => IngredientProvider()),
        ChangeNotifierProvider(create: (_) => InventoryActivityProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProxyProvider<SettingsProvider, TransactionProvider>(
          create: (_) => TransactionProvider(),
          update: (_, settingsProvider, transactionProvider) {
            transactionProvider?.setSettingsProvider(settingsProvider);
            return transactionProvider ?? TransactionProvider();
          },
        ),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
      ],
      child: MaterialApp.router(
        title: 'POS Mobile App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/api_services.dart';
import 'services/product_service.dart';
import 'services/product_cache_service.dart';
import 'provider/product_provider.dart';
import 'screens/product_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  final cacheService = ProductCacheService();
  await cacheService.init();

  runApp(
    MyApp(cacheService: cacheService),
  );
}

class MyApp extends StatelessWidget {
  final ProductCacheService cacheService;

  const MyApp({
    super.key,
    required this.cacheService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),

        ProxyProvider<ApiService, ProductService>(
          update: (_, apiService, _) =>
              ProductService(apiService),
        ),

        Provider<ProductCacheService>.value(
          value: cacheService,
        ),

        ChangeNotifierProvider<ProductProvider>(
          create: (context) => ProductProvider(
            context.read<ProductService>(),
            context.read<ProductCacheService>(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Product Explorer',
        theme: ThemeData(
          primarySwatch: Colors.green,
          scaffoldBackgroundColor: Colors.white,
        ),
        home: const ProductListScreen(),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_theme.dart';
import 'core/routes/app_router.dart';
import 'core/utils/logger/app_logger.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/products/data/repositories/product_repository.dart';

class AnissaAtelierApp extends StatelessWidget {
  const AnissaAtelierApp({super.key});

  @override
  Widget build(BuildContext context) {
    AppLogger.info('🚀 App: Building AnissaAtelierApp');

    return RepositoryProvider(
      create: (context) {
        AppLogger.info('🚀 App: Creating ProductsRepository');
        return ProductsRepository();
      },
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) {
              AppLogger.info('🚀 App: Creating CartBloc');
              final cartBloc = CartBloc(
                productsRepository: context.read<ProductsRepository>(),
              );
              // Load cart products on app start
              cartBloc.add(const LoadCartProducts());
              return cartBloc;
            },
          ),
        ],
        child: MaterialApp.router(
          title: 'Anissa Atelier',
          debugShowCheckedModeBanner: false,

          // Themes
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,

          // Routing
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
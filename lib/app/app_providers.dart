import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection.dart';
import '../features/categories/cubit/categories_cubit.dart';
import '../features/invoices/cubit/invoices_cubit.dart';
import '../features/pos/cubit/pos_cubit.dart';
import '../features/products/cubit/products_cubit.dart';
import '../features/purchases/cubit/purchases_cubit.dart';
import '../features/sales_returns/cubit/sales_returns_cubit.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ProductsCubit>()),
        BlocProvider(create: (_) => getIt<CategoriesCubit>()),
        BlocProvider(create: (_) => getIt<PosCubit>()),
        BlocProvider(
          create: (context) => getIt<PurchaseCubit>(
            param1: context.read<ProductsCubit>(),
          ),
        ),
        BlocProvider(
          create: (context) => getIt<SalesReturnCubit>(
            param1: context.read<ProductsCubit>(),
          ),
        ),
        BlocProvider(create: (_) => getIt<InvoicesCubit>()),
      ],
      child: child,
    );
  }
}

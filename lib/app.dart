import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/product/data/repositories/product_repository.dart';
import 'features/product/presentation/bloc/product_bloc.dart';
import 'features/product/presentation/screens/home_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository()),
        RepositoryProvider(create: (_) => ProductRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) => AuthBloc(ctx.read<AuthRepository>())
              ..add(const AuthEvent.checkSession()),
          ),
          BlocProvider(
            create: (ctx) => ProductBloc(ctx.read<ProductRepository>()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Daraz Flutter',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE2231A)),
            useMaterial3: true,
          ),
          home: const _RootRouter(),
        ),
      ),
    );
  }
}

/// RootRouter listens to AuthBloc and routes to Login or Home
class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // On successful login, load products
        state.maybeWhen(
          authenticated: (_) {
            context.read<ProductBloc>().add(const ProductEvent.load());
          },
          orElse: () {},
        );
      },
      builder: (context, state) {
        print("State is $state");
        return state.when(
          initial: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          authenticated: (_) => const HomePage(),
          unauthenticated: () => const LoginScreen(),
          error: (msg) => LoginScreen(errorMessage: msg),
        );
      },
    );
  }
}

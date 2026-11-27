import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reservas_tardo/app_router.dart';
import 'package:reservas_tardo/data/app_repositories.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final AppRepositories _repositories = AppRepositories.demo();
  static final GoRouter _router = createAppRouter(repositories: _repositories);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Reservas Tardos',
      theme: ThemeData(
        fontFamily: 'PlayfairDisplay',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
      ),
      routerConfig: _router,
    );
  }
}

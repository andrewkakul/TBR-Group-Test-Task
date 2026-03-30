import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tbrgrouptesttask/ui/home_screen.dart';

import 'data/providers/home_provider.dart';
import 'data/services/spacex_api_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SpaceXApp());
}

class SpaceXApp extends StatelessWidget {
  const SpaceXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeProvider>(
      create: (_) => HomeProvider(
        apiService: SpaceXApiService(),
      )..initialize(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
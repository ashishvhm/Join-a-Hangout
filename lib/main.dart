import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'features/hangouts/data/models/hangout_adapter.dart';
import 'features/hangouts/domain/entities/hangout.dart';
import 'features/hangouts/presentation/providers/hangout_providers.dart';
import 'features/hangouts/presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(HangoutAdapter());
  final hangoutBox = await Hive.openBox<Hangout>('hangouts');

  runApp(
    ProviderScope(
      overrides: [
        hangoutBoxProvider.overrideWithValue(hangoutBox),
      ],
      child: const PraigoApp(),
    ),
  );
}

class PraigoApp extends StatelessWidget {
  const PraigoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PRAiGO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}

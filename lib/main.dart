import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ui/screens/bangkok_map_screen.dart';
import 'ui/theme/syndicate_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: SpacelessSyndicateApp(),
    ),
  );
}

class SpacelessSyndicateApp extends StatelessWidget {
  const SpacelessSyndicateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Spaceless Syndicate: Echoes of Bangkok',
      debugShowCheckedModeBanner: false,
      theme: SyndicateTheme.darkTheme,
      home: const BangkokMapScreen(),
    );
  }
}

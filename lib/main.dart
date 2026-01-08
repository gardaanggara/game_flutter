import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/loading_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  runApp(const GameBunaLoveYou());
}

class GameBunaLoveYou extends StatelessWidget {
  const GameBunaLoveYou({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Game Buna Love You',
      home: LoadingScreen(),
    );
  }
}

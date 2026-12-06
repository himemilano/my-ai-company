import 'package:flutter/material.dart';
import 'screens/pump_calculator_screen.dart';

void main() {
  runApp(const GeoMasterApp());
}

class GeoMasterApp extends StatelessWidget {
  const GeoMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '地質マスター - 地質調査技士試験対策',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B4332),
          primary: const Color(0xFF1B4332),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/calculator/pump': (context) => const PumpCalculatorScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1B4332);

    return Scaffold(
      appBar: AppBar(
        title: const Text('地質マスター'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD8F3DC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.calculate, color: primaryColor, size: 28),
              ),
              title: const Text(
                'ボーリングポンプ所要馬力シミュレーター',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              subtitle: const Text(
                'ユニット1：吐出圧・吐出量・原動機補正の公式連動計算',
                style: TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: () {
                Navigator.of(context).pushNamed('/calculator/pump');
              },
            ),
          ),
        ],
      ),
    );
  }
}

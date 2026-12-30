import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'models/water_data.dart';
import 'pages/history_page.dart';
import 'pages/home_page.dart';
import 'services/firebase_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService.init();

  runApp(const MonitoringMujaerApp());
}

class MonitoringMujaerApp extends StatelessWidget {
  const MonitoringMujaerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monitoring Mujaer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF235B4E),
        ),
      ),
      home: const MainNavigationPage(),
    );
  }
}

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  final FirebaseService firebaseService = FirebaseService();

  StreamSubscription<WaterData?>? latestSubscription;

  int selectedIndex = 0;
  int? lastNotificationTs;

  late final List<Widget> pages = [
    HomePage(),
    HistoryPage(),
  ];

  @override
  void initState() {
    super.initState();

    latestSubscription = firebaseService.streamLatest().listen((data) {
      if (data == null) return;

      if (data.harusDikuras && data.ts != lastNotificationTs) {
        lastNotificationTs = data.ts;
        NotificationService.showKurasAlert(data);
      }
    });
  }

  @override
  void dispose() {
    latestSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEFE7),
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}
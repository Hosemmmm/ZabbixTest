import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/problems_provider.dart';
import 'screens/dashboard_screen.dart';
import 'utils/theme.dart';

void main() {
  runApp(const ZabbixMonitorApp());
}

class ZabbixMonitorApp extends StatelessWidget {
  const ZabbixMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProblemsProvider(),
      child: MaterialApp(
        title: 'Zabbix',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const DashboardScreen(),
      ),
    );
  }
}
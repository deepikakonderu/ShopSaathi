import 'package:flutter/material.dart';
import '../localization/app_strings.dart';

class SummaryPage extends StatelessWidget {
  final String languageCode;
  final double totalSales;
  final int lowStockCount;
  final int totalReminders;

  const SummaryPage({
    super.key,
    required this.languageCode,
    required this.totalSales,
    required this.lowStockCount,
    required this.totalReminders,
  });

  String _tr(String key) => AppStrings.t(languageCode, key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFCCFBF1), child: Icon(Icons.currency_rupee, color: Color(0xFF0F766E))),
            title: Text(_tr('todays_sales')),
            trailing: Text('₹${totalSales.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFFEE2E2), child: Icon(Icons.warning_amber_rounded, color: Colors.red)),
            title: Text(_tr('low_stock_alert')),
            trailing: Text('$lowStockCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFFEF3C7), child: Icon(Icons.schedule_send_rounded, color: Colors.orange)),
            title: Text(_tr('reminders_sent_today')),
            trailing: Text('$totalReminders', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ],
    );
  }
}
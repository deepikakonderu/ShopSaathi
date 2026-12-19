import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../models/app_models.dart';

class HomePage extends StatelessWidget {
  final ShopProfile profile;
  final double totalSales;
  final double totalDues;
  final int lowStockCount;
  final int pendingRestockCount;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onEditProfile;

  const HomePage({
    super.key,
    required this.profile,
    required this.totalSales,
    required this.totalDues,
    required this.lowStockCount,
    required this.pendingRestockCount,
    required this.onNavigateTab,
    required this.onEditProfile,
  });

  String _tr(String key) => AppStrings.t(profile.languageCode, key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Welcome Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_tr('greeting')}, ${profile.ownerName} 👋',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.shopName} • ${profile.shopCategory}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: onEditProfile,
                icon: const Icon(Icons.edit_rounded, color: Color(0xFF0F766E)),
                tooltip: _tr('edit_profile'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // KPI Grid (Live from Serverpod PostgreSQL)
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            _KpiCard(
              title: _tr('todays_sales'),
              value: '₹${totalSales.toStringAsFixed(0)}',
              icon: Icons.currency_rupee_rounded,
              color: const Color(0xFF0F766E),
            ),
            _KpiCard(
              title: _tr('pending_dues'),
              value: '₹${totalDues.toStringAsFixed(0)}',
              icon: Icons.account_balance_wallet_rounded,
              color: const Color(0xFFDC2626),
            ),
            _KpiCard(
              title: _tr('low_stock_items'),
              value: '$lowStockCount',
              icon: Icons.inventory_2_rounded,
              color: const Color(0xFFD97706),
            ),
            _KpiCard(
              title: _tr('restock_ready'),
              value: '$pendingRestockCount',
              icon: Icons.local_shipping_rounded,
              color: const Color(0xFF7C3AED),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Text(_tr('quick_actions'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                icon: Icons.mic_rounded,
                label: _tr('open_voice'),
                color: const Color(0xFF0F766E),
                onTap: () => onNavigateTab(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionTile(
                icon: Icons.document_scanner_rounded,
                label: _tr('scan_bill'),
                color: const Color(0xFF2563EB),
                onTap: () => onNavigateTab(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                icon: Icons.inventory_rounded,
                label: _tr('view_stock'),
                color: const Color(0xFFD97706),
                onTap: () => onNavigateTab(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionTile(
                icon: Icons.schedule_send_rounded,
                label: _tr('send_reminders'),
                color: const Color(0xFFDC2626),
                onTap: () => onNavigateTab(3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
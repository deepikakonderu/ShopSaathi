import 'package:flutter/material.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import '../client.dart';
import '../localization/app_strings.dart';
import '../models/app_models.dart' hide ChatMessage;
import 'dues_page.dart';
import 'home_page.dart';
import 'inventory_page.dart';
import 'profile_login_page.dart';
import 'summary_page.dart';
import 'voice_chat_page.dart';

class MainShell extends StatefulWidget {
  final ShopProfile profile;
  final ValueChanged<ShopProfile> onProfileUpdated;

  const MainShell({super.key, required this.profile, required this.onProfileUpdated});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _isOffline = false;
  bool _isLoading = true;

  List<Product> _products = [];
  List<Customer> _customers = [];
  List<RestockDraft> _restockDrafts = [];
  List<ChatMessage> _chatHistory = [];
  List<ShopOrder> _orders = [];

  String _tr(String key) => AppStrings.t(widget.profile.languageCode, key);

  @override
  void initState() {
    super.initState();
    _loadAllFromDatabase();
  }

  Future<void> _loadAllFromDatabase() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        client.shop.getProducts(),
        client.shop.getCustomers(),
        client.shop.getPendingRestocks(),
        client.shop.getChatHistory(),
        client.shop.getOrders(),
      ]);
      if (!mounted) return;
      setState(() {
        _products = results[0] as List<Product>;
        _customers = results[1] as List<Customer>;
        _restockDrafts = results[2] as List<RestockDraft>;
        _chatHistory = results[3] as List<ChatMessage>;
        _orders = results[4] as List<ShopOrder>;
        _isOffline = false;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isOffline = true;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not reach Serverpod DB: $e')),
      );
    }
  }

  Future<void> _seedDatabase() async {
    try {
      final msg = await client.shop.seedSampleData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
      await _loadAllFromDatabase();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Seed failed: $e')));
      }
    }
  }

  void _toggleOffline() async {
    setState(() => _isOffline = !_isOffline);
    if (!_isOffline) {
      await _loadAllFromDatabase();
    }
  }

  void _openEditProfile() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ProfileLoginPage(
        existingProfile: widget.profile,
        onProfileSaved: (updated) {
          widget.onProfileUpdated(updated);
          Navigator.of(context).pop();
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final totalDues = _customers.fold<double>(0, (sum, c) => sum + c.dueAmount);
    final totalSales = _orders.fold<double>(0, (sum, o) => sum + o.totalAmount);
    final lowStockCount = _products.where((p) => p.stockQty <= p.lowStockLevel).length;
    final totalReminders = _customers.fold<int>(0, (sum, c) => sum + c.reminderCount);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_tr('app_name'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            Text(_tr('subtitle'), style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _seedDatabase,
            tooltip: 'Seed Sample Data',
            icon: const Icon(Icons.storage_rounded, size: 20),
          ),
          IconButton(
            onPressed: _loadAllFromDatabase,
            tooltip: 'Refresh from DB',
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
          TextButton.icon(
            onPressed: _toggleOffline,
            icon: Icon(
              _isOffline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
              size: 16,
              color: _isOffline ? Colors.amberAccent : Colors.greenAccent,
            ),
            label: Text(
              _isOffline ? _tr('offline') : _tr('online'),
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isOffline)
            Container(
              width: double.infinity,
              color: const Color(0xFFFEF3C7),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(_tr('offline_banner'), style: const TextStyle(fontSize: 12, color: Color(0xFF92400E))),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : IndexedStack(
                    index: _index,
                    children: [
                      HomePage(
                        profile: widget.profile,
                        totalSales: totalSales,
                        totalDues: totalDues,
                        lowStockCount: lowStockCount,
                        pendingRestockCount: _restockDrafts.length,
                        onNavigateTab: (i) => setState(() => _index = i),
                        onEditProfile: _openEditProfile,
                      ),
                      VoiceChatPage(
                        languageCode: widget.profile.languageCode,
                        isOffline: _isOffline,
                        initialMessages: _chatHistory,
                        onRefreshDb: _loadAllFromDatabase,
                      ),
                      InventoryPage(
                        languageCode: widget.profile.languageCode,
                        products: _products,
                        restockDrafts: _restockDrafts,
                        onRefreshDb: _loadAllFromDatabase,
                      ),
                      DuesPage(
                        languageCode: widget.profile.languageCode,
                        customers: _customers,
                        isOffline: _isOffline,
                        onRefreshDb: _loadAllFromDatabase,
                      ),
                      SummaryPage(
                        languageCode: widget.profile.languageCode,
                        totalSales: totalSales,
                        lowStockCount: lowStockCount,
                        totalReminders: totalReminders,
                      ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFCCFBF1),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_rounded), label: _tr('nav_home')),
          NavigationDestination(icon: const Icon(Icons.mic_rounded), label: _tr('nav_voice')),
          NavigationDestination(icon: const Icon(Icons.inventory_2_outlined), label: _tr('nav_stock')),
          NavigationDestination(icon: const Icon(Icons.account_balance_wallet_outlined), label: _tr('nav_dues')),
          NavigationDestination(icon: const Icon(Icons.insights_rounded), label: _tr('nav_summary')),
        ],
      ),
    );
  }
}
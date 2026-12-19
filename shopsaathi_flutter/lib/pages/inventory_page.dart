import 'package:flutter/material.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import '../client.dart';
import '../localization/app_strings.dart';
import '../services/api_services.dart';

class InventoryPage extends StatelessWidget {
  final String languageCode;
  final List<Product> products;
  final List<RestockDraft> restockDrafts;
  final Future<void> Function() onRefreshDb;

  const InventoryPage({
    super.key,
    required this.languageCode,
    required this.products,
    required this.restockDrafts,
    required this.onRefreshDb,
  });

  String _tr(String key) => AppStrings.t(languageCode, key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ...restockDrafts.map((draft) => Card(
              color: const Color(0xFFFFFBEB),
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_tr('restock_ready'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 6),
                    Text('${draft.supplierName}: ${draft.summaryText}'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: () async {
                            if (draft.id == null) return;
                            await client.shop.updateRestockStatus(draftId: draft.id!, newStatus: 'APPROVED');
                            await N8nWebhookService.sendEvent('restock-approval', {'draftId': draft.id, 'approved': true});
                            await onRefreshDb();
                          },
                          icon: const Icon(Icons.check, size: 18),
                          label: Text(_tr('approve')),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            if (draft.id == null) return;
                            await client.shop.updateRestockStatus(draftId: draft.id!, newStatus: 'DISMISSED');
                            await onRefreshDb();
                          },
                          icon: const Icon(Icons.close, size: 16),
                          label: const Text('Dismiss'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
        if (products.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No products found. Tap the database icon in the top bar to seed data.'),
            ),
          ),
        ...products.map((item) {
          final isLow = item.stockQty <= item.lowStockLevel;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('₹${item.price.toStringAsFixed(0)} / ${item.unit}${item.supplierName != null ? ' • ${item.supplierName}' : ''}'),
              trailing: Text(
                '${item.stockQty.toStringAsFixed(0)} ${_tr('left')}',
                style: TextStyle(fontWeight: FontWeight.bold, color: isLow ? Colors.red : Colors.teal),
              ),
            ),
          );
        }),
      ],
    );
  }
}
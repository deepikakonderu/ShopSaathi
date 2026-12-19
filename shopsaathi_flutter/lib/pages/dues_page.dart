import 'package:flutter/material.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import '../client.dart';
import '../localization/app_strings.dart';
import '../services/api_services.dart';

class DuesPage extends StatelessWidget {
  final String languageCode;
  final List<Customer> customers;
  final bool isOffline;
  final Future<void> Function() onRefreshDb;

  const DuesPage({
    super.key,
    required this.languageCode,
    required this.customers,
    required this.isOffline,
    required this.onRefreshDb,
  });

  String _tr(String key) => AppStrings.t(languageCode, key);

  @override
  Widget build(BuildContext context) {
    final total = customers.fold<double>(0, (sum, c) => sum + c.dueAmount);
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          color: const Color(0xFF0F766E),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_tr('pending_dues'), style: const TextStyle(color: Colors.white70)),
                Text('₹${total.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (customers.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No customers found. Tap the database icon in the top bar to seed data.'),
            ),
          ),
        ...customers.map((c) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${c.phone} • Reminded ${c.reminderCount}x'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '₹${c.dueAmount.toStringAsFixed(0)}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: c.dueAmount > 0 ? Colors.redAccent : Colors.green),
                    ),
                    if (c.dueAmount > 0)
                      InkWell(
                        onTap: () async {
                          await N8nWebhookService.sendEvent('payment-reminder', {
                            'customerName': c.name,
                            'phone': c.phone,
                            'dueAmount': c.dueAmount.toStringAsFixed(0),
                            'shopName': 'ShopSaathi Store',
                          });
                          if (c.id != null && !isOffline) {
                            await client.shop.markCustomerReminded(c.id!);
                            await onRefreshDb();
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${_tr('reminder_sent')}: ${c.name}')),
                            );
                          }
                        },
                        child: Text(_tr('remind'), style: const TextStyle(fontSize: 12, color: Color(0xFF0F766E), fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                onTap: () async {
                  if (c.id == null || c.dueAmount <= 0 || isOffline) return;
                  final amountCtrl = TextEditingController();
                  final paid = await showDialog<double>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Reduce Due: ${c.name}'),
                      content: TextField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText: 'Amount paid (max ₹${c.dueAmount.toStringAsFixed(0)})',
                          prefixText: '₹ ',
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        FilledButton(
                          onPressed: () {
                            final val = double.tryParse(amountCtrl.text.trim());
                            if (val != null && val > 0) Navigator.pop(ctx, val);
                          },
                          child: const Text('Update'),
                        ),
                      ],
                    ),
                  );
                  if (paid != null) {
                    await client.shop.recordDuePayment(customerId: c.id!, amountPaid: paid, paymentMode: 'UPI');
                    await onRefreshDb();
                  }
                },
              ),
            )),
      ],
    );
  }
}
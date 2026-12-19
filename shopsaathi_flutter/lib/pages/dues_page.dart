import 'package:flutter/material.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import '../client.dart';
import '../localization/app_strings.dart';

class DuesPage extends StatefulWidget {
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

  @override
  State<DuesPage> createState() => _DuesPageState();
}

class _DuesPageState extends State<DuesPage> {
  final Set<int> _sendingIds = {};

  String _tr(String key) => AppStrings.t(widget.languageCode, key);

  Future<void> _sendReminder(Customer c) async {
    if (c.id == null || widget.isOffline) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cannot send reminder while offline.')),
        );
      }
      return;
    }

    if (_sendingIds.contains(c.id)) return;

    setState(() => _sendingIds.add(c.id!));
    try {
      final sent = await client.shop.sendDueReminder(c.id!);
      await widget.onRefreshDb();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sent
                  ? '${_tr('reminder_sent')}: ${c.name}'
                  : 'No pending due for ${c.name}.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send reminder: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sendingIds.remove(c.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.customers.fold<double>(0, (sum, c) => sum + c.dueAmount);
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
                Text(
                  '₹${total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (widget.customers.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No customers found. Tap the database icon in the top bar to seed data.'),
            ),
          ),
        ...widget.customers.map((c) {
          final isSending = c.id != null && _sendingIds.contains(c.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${c.phone} • Reminded ${c.reminderCount}x'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '₹${c.dueAmount.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: c.dueAmount > 0 ? Colors.redAccent : Colors.green,
                    ),
                  ),
                  if (c.dueAmount > 0)
                    InkWell(
                      onTap: isSending ? null : () => _sendReminder(c),
                      child: isSending
                          ? const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _tr('remind'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF0F766E),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                ],
              ),
              onTap: () async {
                if (c.id == null || c.dueAmount <= 0 || widget.isOffline) return;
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
                  await client.shop.recordDuePayment(
                    customerId: c.id!,
                    amountPaid: paid,
                    paymentMode: 'UPI',
                  );
                  await widget.onRefreshDb();
                }
              },
            ),
          );
        }),
      ],
    );
  }
}
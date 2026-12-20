import 'package:flutter/material.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import '../client.dart';
import '../localization/app_strings.dart';
import '../services/api_services.dart';

class _ApprovedOrderRecord {
  final String title;
  final String subtitle;
  final double? totalCost;
  final DateTime approvedAt;

  const _ApprovedOrderRecord({
    required this.title,
    required this.subtitle,
    this.totalCost,
    required this.approvedAt,
  });
}

class InventoryPage extends StatefulWidget {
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

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final Set<int> _busyProductIds = {};
  final List<_ApprovedOrderRecord> _approvedOrders = [];
  bool _isApprovingAll = false;

  String _tr(String key) => AppStrings.t(widget.languageCode, key);

  double _suggestedQty(Product item) {
    final target = (item.lowStockLevel * 2) - item.stockQty;
    final rounded = target.ceilToDouble();
    return rounded < 1 ? 1 : rounded;
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  Future<void> _showSingleRebuyDialog(Product item) async {
    if (item.id == null) return;
    double orderQty = _suggestedQty(item);
    final qtyController = TextEditingController(
      text: orderQty.toStringAsFixed(0),
    );

    final confirmedQty = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final estCost = orderQty * item.price;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Row(
              children: [
                const Icon(
                  Icons.shopping_cart_checkout_rounded,
                  color: Color(0xFF0F766E),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Rebuy ${item.name}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current stock: ${item.stockQty.toStringAsFixed(0)} ${item.unit} '
                  '(min: ${item.lowStockLevel.toStringAsFixed(0)})',
                  style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 13),
                ),
                if (item.supplierName != null &&
                    item.supplierName!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Supplier: ${item.supplierName}',
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Quantity to purchase',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: orderQty > 1
                          ? () {
                              setDialogState(() {
                                orderQty = (orderQty - 1).clamp(1, 9999);
                                qtyController.text = orderQty.toStringAsFixed(0);
                              });
                            }
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          suffixText: item.unit,
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (v) {
                          final parsed = double.tryParse(v.trim());
                          if (parsed != null && parsed > 0) {
                            setDialogState(() => orderQty = parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: () {
                        setDialogState(() {
                          orderQty = (orderQty + 1).clamp(1, 9999);
                          qtyController.text = orderQty.toStringAsFixed(0);
                        });
                      },
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF99F6E4)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Estimated cost',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '₹${estCost.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF0F766E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                ),
                onPressed: () {
                  final parsed = double.tryParse(qtyController.text.trim());
                  final finalQty = (parsed != null && parsed > 0)
                      ? parsed
                      : orderQty;
                  Navigator.pop(ctx, finalQty);
                },
                icon: const Icon(Icons.check_circle_rounded, size: 18),
                label: const Text('Approve & Purchase'),
              ),
            ],
          );
        },
      ),
    );

    qtyController.dispose();
    if (confirmedQty == null || !mounted) return;

    setState(() => _busyProductIds.add(item.id!));
    try {
      final updated = await client.shop.approveLowStockPurchase(
        productId: item.id!,
        orderQty: confirmedQty,
      );
      if (updated != null) {
        setState(() {
          _approvedOrders.insert(
            0,
            _ApprovedOrderRecord(
              title: item.name,
              subtitle:
                  'Ordered +${confirmedQty.toStringAsFixed(0)} ${item.unit}'
                  '${item.supplierName != null && item.supplierName!.trim().isNotEmpty ? ' • ${item.supplierName}' : ''}'
                  ' • Now ${updated.stockQty.toStringAsFixed(0)} ${item.unit}',
              totalCost: confirmedQty * item.price,
              approvedAt: DateTime.now(),
            ),
          );
        });
      }
      await N8nWebhookService.sendEvent('restock-approval', {
        'productId': item.id,
        'productName': item.name,
        'orderQty': confirmedQty,
        'approved': true,
      });
      await widget.onRefreshDb();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated != null
                ? 'Approved! Bought ${confirmedQty.toStringAsFixed(0)} ${item.unit} '
                    'of ${item.name}. Stock is now ${updated.stockQty.toStringAsFixed(0)} ${item.unit}.'
                : 'Could not update stock for ${item.name}.',
          ),
          backgroundColor: const Color(0xFF0F766E),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Purchase approval failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _busyProductIds.remove(item.id));
      }
    }
  }

  Future<void> _showRebuyAllDialog(List<Product> lowStockItems) async {
    if (lowStockItems.isEmpty) return;
    final totalCost = lowStockItems.fold<double>(
      0,
      (sum, item) => sum + (_suggestedQty(item) * item.price),
    );

    final approved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.playlist_add_check_rounded, color: Color(0xFF0F766E)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Approve All (${lowStockItems.length} items)',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...lowStockItems.map((item) {
                final qty = _suggestedQty(item);
                final cost = qty * item.price;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '• ${item.name}: +${qty.toStringAsFixed(0)} ${item.unit}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Text(
                        '₹${cost.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total estimated cost',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '₹${totalCost.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.check_circle_rounded, size: 18),
            label: const Text('Approve All'),
          ),
        ],
      ),
    );

    if (approved != true || !mounted) return;

    setState(() => _isApprovingAll = true);
    var successCount = 0;
    try {
      final newlyApproved = <_ApprovedOrderRecord>[];
      for (final item in lowStockItems) {
        if (item.id == null) continue;
        final qty = _suggestedQty(item);
        final updated = await client.shop.approveLowStockPurchase(
          productId: item.id!,
          orderQty: qty,
        );
        if (updated != null) {
          successCount++;
          newlyApproved.add(
            _ApprovedOrderRecord(
              title: item.name,
              subtitle:
                  'Ordered +${qty.toStringAsFixed(0)} ${item.unit}'
                  '${item.supplierName != null && item.supplierName!.trim().isNotEmpty ? ' • ${item.supplierName}' : ''}'
                  ' • Now ${updated.stockQty.toStringAsFixed(0)} ${item.unit}',
              totalCost: qty * item.price,
              approvedAt: DateTime.now(),
            ),
          );
          await N8nWebhookService.sendEvent('restock-approval', {
            'productId': item.id,
            'productName': item.name,
            'orderQty': qty,
            'approved': true,
          });
        }
      }
      if (newlyApproved.isNotEmpty && mounted) {
        setState(() => _approvedOrders.insertAll(0, newlyApproved));
      }
      await widget.onRefreshDb();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Approved and restocked $successCount low stock item${successCount == 1 ? '' : 's'}!',
          ),
          backgroundColor: const Color(0xFF0F766E),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bulk approval failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isApprovingAll = false);
      }
    }
  }

  Future<void> _confirmDraftApproval(RestockDraft draft) async {
    if (draft.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Approve Restock Order?'),
        content: Text('${draft.supplierName}\n${draft.summaryText}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.check, size: 18),
            label: Text(_tr('approve')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await client.shop.updateRestockStatus(
      draftId: draft.id!,
      newStatus: 'APPROVED',
    );
    setState(() {
      _approvedOrders.insert(
        0,
        _ApprovedOrderRecord(
          title: draft.supplierName,
          subtitle: draft.summaryText,
          approvedAt: DateTime.now(),
        ),
      );
    });
    await N8nWebhookService.sendEvent('restock-approval', {
      'draftId': draft.id,
      'approved': true,
    });
    await widget.onRefreshDb();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Approved restock order from ${draft.supplierName}.'),
        backgroundColor: const Color(0xFF0F766E),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lowStockItems =
        widget.products.where((p) => p.stockQty <= p.lowStockLevel).toList()
          ..sort((a, b) => a.stockQty.compareTo(b.stockQty));
    final regularItems =
        widget.products.where((p) => p.stockQty > p.lowStockLevel).toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // 1. Pinned Low Stock Items section at the very top of Stock page
        if (lowStockItems.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Low Stock Items (${lowStockItems.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                    ),
                    if (lowStockItems.length > 1)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        onPressed: _isApprovingAll
                            ? null
                            : () => _showRebuyAllDialog(lowStockItems),
                        icon: _isApprovingAll
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.done_all_rounded, size: 16),
                        label: const Text('Rebuy All'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                ...lowStockItems.map((item) {
                  final isBusy =
                      item.id != null && _busyProductIds.contains(item.id);
                  final suggested = _suggestedQty(item);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.stockQty.toStringAsFixed(0)} ${item.unit} left '
                                  '(min: ${item.lowStockLevel.toStringAsFixed(0)})',
                                  style: const TextStyle(
                                    color: Color(0xFFDC2626),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  'Suggested: +${suggested.toStringAsFixed(0)} ${item.unit} '
                                  '(₹${(suggested * item.price).toStringAsFixed(0)})'
                                  '${item.supplierName != null ? ' • ${item.supplierName}' : ''}',
                                  style: const TextStyle(
                                    color: Color(0xFF475569),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF0F766E),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            onPressed: isBusy || _isApprovingAll
                                ? null
                                : () => _showSingleRebuyDialog(item),
                            icon: isBusy
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.shopping_cart_rounded, size: 16),
                            label: const Text('Rebuy'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // 2. Pending supplier restock drafts (with easy confirmation dialog)
        ...widget.restockDrafts.map(
          (draft) => Card(
            color: const Color(0xFFFFFBEB),
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tr('restock_ready'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('${draft.supplierName}: ${draft.summaryText}'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                        ),
                        onPressed: () => _confirmDraftApproval(draft),
                        icon: const Icon(Icons.check, size: 18),
                        label: Text(_tr('approve')),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          if (draft.id == null) return;
                          await client.shop.updateRestockStatus(
                            draftId: draft.id!,
                            newStatus: 'DISMISSED',
                          );
                          await widget.onRefreshDb();
                        },
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('Dismiss'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // 3. Remaining healthy stock items
        if (widget.products.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No products found. Tap the database icon in the top bar to seed data.',
              ),
            ),
          )
        else if (regularItems.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              'In Stock (${regularItems.length})',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          ...regularItems.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '₹${item.price.toStringAsFixed(0)} / ${item.unit}'
                  '${item.supplierName != null ? ' • ${item.supplierName}' : ''}',
                ),
                trailing: Text(
                  '${item.stockQty.toStringAsFixed(0)} ${item.unit}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ),
          ),
        ],

        // 4. Approved Items section at the bottom of all stock items
        if (_approvedOrders.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: Color(0xFF15803D),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Approved Items (${_approvedOrders.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _approvedOrders.clear()),
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: Color(0xFF15803D)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._approvedOrders.map(
                  (order) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Color(0xFF86EFAC)),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF16A34A),
                      ),
                      title: Text(
                        order.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${order.subtitle} • Approved at ${_formatTime(order.approvedAt)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: order.totalCost != null
                          ? Text(
                              '₹${order.totalCost!.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF15803D),
                              ),
                            )
                          : const Text(
                              'Approved',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Color(0xFF15803D),
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
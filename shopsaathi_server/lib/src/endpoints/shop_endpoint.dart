import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class ShopEndpoint extends Endpoint {
  /// One-click seed with realistic Kirana shop data (safe to run multiple times)
  Future<String> seedSampleData(Session session) async {
    final existing = await Product.db.count(session);
    if (existing > 0) return 'Already seeded ($existing products found).';

    await Product.db.insert(session, [
      Product(name: 'Sugar', unit: 'kg', price: 45, stockQty: 25, lowStockLevel: 10, supplierName: 'Metro Wholesale', supplierPhone: '919876500001'),
      Product(name: 'Toor Dal', unit: 'kg', price: 140, stockQty: 4, lowStockLevel: 8, supplierName: 'Metro Wholesale', supplierPhone: '919876500001'),
      Product(name: 'Sunflower Oil', unit: 'liter', price: 135, stockQty: 3, lowStockLevel: 6, supplierName: 'Sri Sai Traders', supplierPhone: '919876500002'),
      Product(name: 'Milk', unit: 'packet', price: 28, stockQty: 30, lowStockLevel: 15, supplierName: 'Heritage Dairy', supplierPhone: '919876500003'),
      Product(name: 'Rice (Sona Masoori)', unit: 'kg', price: 58, stockQty: 40, lowStockLevel: 15, supplierName: 'Sri Sai Traders', supplierPhone: '919876500002'),
    ]);

    await Customer.db.insert(session, [
      Customer(name: 'Ramesh', phone: '919876543210', dueAmount: 450, lastRemindedAt: null, reminderCount: 0),
      Customer(name: 'Suresh', phone: '919876543211', dueAmount: 1200, lastRemindedAt: null, reminderCount: 0),
      Customer(name: 'Lakshmi', phone: '919876543212', dueAmount: 0, lastRemindedAt: null, reminderCount: 0),
      Customer(name: 'Venkat', phone: '919876543213', dueAmount: 320, lastRemindedAt: null, reminderCount: 0),
    ]);

    final now = DateTime.now();
    await ShopOrder.db.insert(session, [
      ShopOrder(
        customerName: 'Ramesh',
        itemsJson: '[{"name":"Sugar","qty":2,"price":45},{"name":"Sunflower Oil","qty":2,"price":135}]',
        itemsSummary: '2 kg Sugar, 2 liter Sunflower Oil',
        totalAmount: 360,
        paymentStatus: 'DUE',
        rawMessage: 'Send 2kg sugar and 2L oil to Ramesh udhar',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ShopOrder(
        customerName: 'Lakshmi',
        itemsJson: '[{"name":"Rice (Sona Masoori)","qty":5,"price":58},{"name":"Milk","qty":2,"price":28}]',
        itemsSummary: '5 kg Rice, 2 packet Milk',
        totalAmount: 346,
        paymentStatus: 'PAID',
        rawMessage: 'Lakshmi took 5kg rice and 2 milk paid cash',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ]);

    await RestockDraft.db.insert(session, [
      RestockDraft(
        supplierName: 'Metro Wholesale',
        itemsJson: '[{"name":"Toor Dal","qty":10,"unit":"kg"}]',
        summaryText: 'Toor Dal: 10 kg (Current stock: 4 kg)',
        status: 'PENDING',
        createdAt: now,
      ),
      RestockDraft(
        supplierName: 'Sri Sai Traders',
        itemsJson: '[{"name":"Sunflower Oil","qty":12,"unit":"liter"}]',
        summaryText: 'Sunflower Oil: 12 liter (Current stock: 3 liter)',
        status: 'PENDING',
        createdAt: now,
      ),
    ]);

    await ChatMessage.db.insert(session, [
      ChatMessage(
        sender: 'AI',
        messageText: 'Namaste! Send me any order, payment, expense, or stock update and I will handle the rest.',
        intent: 'QUESTION',
        needsClarification: false,
        createdAt: now,
      ),
    ]);

    return 'All 6 tables seeded successfully!';
  }

  /// Adds a single product directly from the app
  Future<Product> addProduct(
    Session session, {
    required String name,
    required String unit,
    required double price,
    required double stockQty,
    double lowStockLevel = 5,
    String? supplierName,
  }) async {
    return await Product.db.insertRow(
      session,
      Product(
        name: name,
        unit: unit,
        price: price,
        stockQty: stockQty,
        lowStockLevel: lowStockLevel,
        supplierName: supplierName,
      ),
    );
  }

  /// Adds a single customer directly from the app
  Future<Customer> addCustomer(
    Session session, {
    required String name,
    required String phone,
    double dueAmount = 0,
  }) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    return await Customer.db.insertRow(
      session,
      Customer(
        name: name,
        phone: cleanPhone,
        dueAmount: dueAmount,
        lastRemindedAt: null,
        reminderCount: 0,
      ),
    );
  }

  /// Helper: finds a customer by case-insensitive exact or partial match
  Future<Customer?> _findCustomerByName(Session session, String rawName) async {
    final target = rawName.trim().toLowerCase();
    if (target.isEmpty) return null;
    final all = await Customer.db.find(session);
    for (final c in all) {
      if (c.name.toLowerCase() == target) return c;
    }
    for (final c in all) {
      if (c.name.toLowerCase().contains(target)) return c;
    }
    return null;
  }

  /// Helper: finds a product by case-insensitive exact or partial match
  Future<Product?> _findProductByName(Session session, String rawName) async {
    final target = rawName.trim().toLowerCase();
    if (target.isEmpty) return null;
    final all = await Product.db.find(session);
    for (final p in all) {
      if (p.name.toLowerCase() == target) return p;
    }
    for (final p in all) {
      if (p.name.toLowerCase().contains(target) || target.contains(p.name.toLowerCase())) {
        return p;
      }
    }
    return null;
  }

  /// Helper: sums amounts logged inside ChatMessage for a given intent and date range
  Future<double> _sumLoggedExpenses(
    Session session, {
    required DateTime since,
    List<String> intents = const ['EXPENSE', 'DAMAGE_LOSS'],
  }) async {
    final msgs = await ChatMessage.db.find(
      session,
      where: (t) => t.createdAt >= since,
    );
    double total = 0;
    final amtRegex = RegExp(r'₹\s*(\d+(?:\.\d+)?)');
    for (final m in msgs) {
      if (intents.contains(m.intent)) {
        final match = amtRegex.firstMatch(m.messageText);
        if (match != null) {
          total += double.tryParse(match.group(1)!) ?? 0;
        }
      }
    }
    return total;
  }

  /// Helper: parses itemsJson from ShopOrder into sales count per product name
  Map<String, double> _aggregateItemSales(List<ShopOrder> orders) {
    final Map<String, double> salesByItem = {};
    for (final order in orders) {
      try {
        final list = jsonDecode(order.itemsJson) as List<dynamic>;
        for (final raw in list) {
          final item = raw as Map<String, dynamic>;
          final name = (item['name'] ?? '').toString().trim();
          final qty = (item['qty'] as num?)?.toDouble() ?? 1;
          if (name.isNotEmpty) {
            salesByItem[name] = (salesByItem[name] ?? 0) + qty;
          }
        }
      } catch (_) {}
    }
    return salesByItem;
  }

  /// Helper: builds the complete Morning Brief / Current Shop Status report
  Future<String> _buildMorningBrief(Session session, DateTime todayStart) async {
    final products = await Product.db.find(session, orderBy: (t) => t.name);
    final lowStock = products.where((p) => p.stockQty <= p.lowStockLevel).toList();
    final customers = await Customer.db.find(session, orderBy: (t) => t.dueAmount.desc());
    final pendingDues = customers.where((c) => c.dueAmount > 0).toList();
    final totalDue = pendingDues.fold<double>(0, (sum, c) => sum + c.dueAmount);

    final todayOrders = await ShopOrder.db.find(
      session,
      where: (t) => t.createdAt >= todayStart,
    );
    final todayEarnings = todayOrders.fold<double>(0, (sum, o) => sum + o.totalAmount);
    final paidToday = todayOrders
        .where((o) => o.paymentStatus.toUpperCase() == 'PAID')
        .fold<double>(0, (sum, o) => sum + o.totalAmount);

    final todayPayments = await PaymentLog.db.find(
      session,
      where: (t) => t.createdAt >= todayStart,
    );
    final duesCollectedToday =
        todayPayments.fold<double>(0, (sum, p) => sum + p.amountPaid);

    final drafts = await RestockDraft.db.find(
      session,
      where: (t) => t.status.equals('PENDING'),
    );

    final stockSummary = products.isEmpty
        ? '• No products in stock yet.'
        : products
            .map((p) =>
                '• ${p.name}: ${p.stockQty.toStringAsFixed(0)} ${p.unit} (₹${p.price.toStringAsFixed(0)})')
            .join('\n');

    final lowSummary = lowStock.isEmpty
        ? 'None'
        : lowStock
            .map((p) => '${p.name} (${p.stockQty.toStringAsFixed(0)} ${p.unit})')
            .join(', ');

    final duesSummary = pendingDues.isEmpty
        ? 'None'
        : pendingDues
            .map((c) => '${c.name}: ₹${c.dueAmount.toStringAsFixed(0)}')
            .join(', ');

    return 'Good morning! Here is your shop\'s current status:\n\n'
        'Today\'s Earnings\n'
        '• Sales Today: ₹${todayEarnings.toStringAsFixed(0)} (${todayOrders.length} orders, ₹${paidToday.toStringAsFixed(0)} paid)\n'
        '• Dues Collected Today: ₹${duesCollectedToday.toStringAsFixed(0)}\n\n'
        'Current Stock (${products.length} items)\n'
        '$stockSummary\n\n'
        'Low Stock (${lowStock.length}): $lowSummary\n'
        'Pending Dues (${pendingDues.length}): ₹${totalDue.toStringAsFixed(0)} ($duesSummary)\n'
        'Pending Supplier Restocks: ${drafts.length}\n\n'
        'Next Action: ${lowStock.isNotEmpty ? "Approve pending restock drafts first." : "Send reminders for pending customer dues."}';
  }

  /// Main AI prompt processor supporting all 20 ShopSaathi workflows via Gemini
  Future<ChatMessage> processPrompt(Session session, String prompt) async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final trimmed = prompt.trim();
    final lower = trimmed.toLowerCase();

    // Save owner message permanently
    await ChatMessage.db.insertRow(
      session,
      ChatMessage(
        sender: 'OWNER',
        messageText: trimmed,
        intent: 'PROMPT',
        needsClarification: false,
        createdAt: now,
      ),
    );

    // #20 Instant local bypass: Morning Brief / Complete Shop Status
    if (lower.contains('good morning') ||
        lower.contains('shop status') ||
        lower.contains("shop's current status") ||
        lower.contains('morning brief') ||
        lower.contains('current status')) {
      final replyText = await _buildMorningBrief(session, todayStart);
      return await ChatMessage.db.insertRow(
        session,
        ChatMessage(
          sender: 'AI',
          messageText: replyText,
          intent: 'MORNING_BRIEF',
          needsClarification: false,
          createdAt: DateTime.now(),
        ),
      );
    }

    final apiKey = session.serverpod.getPassword('geminiApiKey') ?? '';
    if (apiKey.isEmpty) {
      return await ChatMessage.db.insertRow(
        session,
        ChatMessage(
          sender: 'AI',
          messageText: 'Missing geminiApiKey in config/passwords.yaml. Add your Google AI Studio key and restart Serverpod.',
          intent: 'ERROR',
          needsClarification: false,
          createdAt: DateTime.now(),
        ),
      );
    }

    // Load live DB snapshot for Gemini context
    final products = await Product.db.find(session, orderBy: (t) => t.name);
    final customers = await Customer.db.find(session, orderBy: (t) => t.dueAmount.desc());
    final productListStr = products
        .map((p) => '${p.name} (${p.stockQty} ${p.unit}, ₹${p.price}, min:${p.lowStockLevel})')
        .join(', ');
    final customerListStr = customers
        .map((c) => '${c.name} (due: ₹${c.dueAmount})')
        .join(', ');

    final systemPrompt = '''
You are ShopSaathi AI for an Indian kirana shop. You understand English, Hindi, Telugu, and Hinglish.
Current Products: [$productListStr]
Current Customers: [$customerListStr]

Classify the user message into ONE strict JSON object using these exact schemas:
1. UPDATE_STOCK: {"action":"UPDATE_STOCK","items":[{"name":"Aashirvaad Atta","qty":50,"unit":"packet","price":0}]}
2. CHECK_AVAILABILITY: {"action":"CHECK_AVAILABILITY","names":["Parle-G","Maggi","Milk"]}
3. LOW_STOCK_ALERTS: {"action":"LOW_STOCK_ALERTS","threshold":10}
4. REMOVE_DAMAGED: {"action":"REMOVE_DAMAGED","name":"Sunflower Oil","qty":5,"lossAmount":0,"reason":"damaged"}
5. RECORD_SALE: {"action":"RECORD_SALE","customerName":"Walk-in","paymentStatus":"PAID","items":[{"name":"Rice","qty":2,"price":600}]}
6. GENERATE_BILL: {"action":"GENERATE_BILL","gstPercent":5,"items":[{"name":"Rice","qty":2,"unit":"kg"}]}
7. DAILY_SALES_REPORT: {"action":"DAILY_SALES_REPORT"}
8. RECORD_EXPENSE: {"action":"RECORD_EXPENSE","expenses":[{"category":"transportation","amount":500},{"category":"electricity","amount":300}]}
9. CALCULATE_PROFIT: {"action":"CALCULATE_PROFIT","period":"month"}
10. CHECK_CASH_FLOW: {"action":"CHECK_CASH_FLOW","days":7}
11. ADD_DUE: {"action":"ADD_DUE","customerName":"Ravi","amount":1500}
12. REDUCE_DUE: {"action":"REDUCE_DUE","customerName":"Ravi","amount":500,"paymentMode":"UPI"}
13. SHOW_DUES: {"action":"SHOW_DUES"}
14. GENERATE_PURCHASE_LIST: {"action":"GENERATE_PURCHASE_LIST"}
15. SUPPLIER_PAYMENTS: {"action":"SUPPLIER_PAYMENTS"}
16. BEST_SELLING: {"action":"BEST_SELLING","days":30}
17. SLOW_MOVING: {"action":"SLOW_MOVING","days":15}
18. SALES_COMPARISON: {"action":"SALES_COMPARISON"}
19. DAILY_SUMMARY: {"action":"DAILY_SUMMARY"}
20. MORNING_BRIEF: {"action":"MORNING_BRIEF"}
21. ADD_CUSTOMER: {"action":"ADD_CUSTOMER","name":"Mohan","phone":"919876543210","due":300}
22. UNCLEAR: {"action":"UNCLEAR","reply":"Short helpful question asking for clarification"}

Rules:
- For RECORD_SALE, "price" in each item should be the UNIT price if the user gave total (e.g. "2 rice bags for 1200" -> qty: 2, price: 600).
- Return ONLY raw valid JSON, no markdown fences.
''';

    String intent = 'UNCLEAR';
    String replyText = '';
    bool needsClarification = false;

    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=$apiKey',
      );
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [{'text': systemPrompt}]
          },
          'contents': [
            {'role': 'user', 'parts': [{'text': trimmed}]}
          ],
          'generationConfig': {
            'temperature': 0.0,
            'responseMimeType': 'application/json',
          },
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Gemini HTTP ${response.statusCode}: ${response.body}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = data['candidates'][0]['content']['parts'][0]['text'] as String;
      final parsed = jsonDecode(content) as Map<String, dynamic>;
      final action = (parsed['action'] ?? 'UNCLEAR').toString().toUpperCase();
      intent = action;

      switch (action) {
        // #1: Update / Increase Stock
        case 'UPDATE_STOCK':
          final items = (parsed['items'] as List<dynamic>? ?? []);
          final lines = <String>[];
          for (final raw in items) {
            final item = raw as Map<String, dynamic>;
            final name = (item['name'] ?? '').toString().trim();
            final qty = (item['qty'] as num?)?.toDouble() ?? 0;
            final unit = (item['unit'] ?? 'pcs').toString().trim();
            final price = (item['price'] as num?)?.toDouble() ?? 0;
            final existing = await _findProductByName(session, name);
            if (existing != null) {
              existing.stockQty = existing.stockQty + qty;
              if (price > 0) existing.price = price;
              await Product.db.updateRow(session, existing);
              lines.add('• ${existing.name}: +${qty.toStringAsFixed(0)} → ${existing.stockQty.toStringAsFixed(0)} ${existing.unit}');
            } else {
              await addProduct(session, name: name, unit: unit, price: price, stockQty: qty);
              lines.add('• Added new: $name (${qty.toStringAsFixed(0)} $unit at ₹${price.toStringAsFixed(0)})');
            }
          }
          replyText = lines.isEmpty
              ? 'No items found to update.'
              : 'Inventory updated permanently:\n${lines.join('\n')}';
          break;

        // #2: Check Product Availability
        case 'CHECK_AVAILABILITY':
          final names = (parsed['names'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
          if (names.isEmpty) {
            replyText = products.map((p) => '• ${p.name}: ${p.stockQty.toStringAsFixed(0)} ${p.unit}').join('\n');
          } else {
            final lines = <String>[];
            for (final n in names) {
              final match = await _findProductByName(session, n);
              lines.add(match == null
                  ? '• $n: Not found in inventory'
                  : '• ${match.name}: ${match.stockQty.toStringAsFixed(0)} ${match.unit} (₹${match.price.toStringAsFixed(0)}/${match.unit})');
            }
            replyText = 'Current availability:\n${lines.join('\n')}';
          }
          break;

        // #3: Low-Stock Alerts
        case 'LOW_STOCK_ALERTS':
          final threshold = (parsed['threshold'] as num?)?.toDouble();
          final low = products.where((p) => p.stockQty <= (threshold ?? p.lowStockLevel)).toList();
          replyText = low.isEmpty
              ? 'All products are above ${threshold?.toStringAsFixed(0) ?? "their reorder"} units!'
              : 'Low Stock Alerts (${low.length}):\n${low.map((p) => '• ${p.name}: ${p.stockQty.toStringAsFixed(0)} ${p.unit} left').join('\n')}';
          break;

        // #4: Remove Damaged Products & Record Loss
        case 'REMOVE_DAMAGED':
          final name = (parsed['name'] ?? '').toString();
          final qty = (parsed['qty'] as num?)?.toDouble() ?? 0;
          final product = await _findProductByName(session, name);
          if (product == null) {
            intent = 'UNCLEAR';
            needsClarification = true;
            replyText = 'Could not find "$name" in inventory.';
          } else {
            final prev = product.stockQty;
            product.stockQty = (prev - qty).clamp(0.0, double.infinity);
            await Product.db.updateRow(session, product);
            final loss = (parsed['lossAmount'] as num?)?.toDouble() ?? 0;
            final finalLoss = loss > 0 ? loss : qty * product.price;
            intent = 'DAMAGE_LOSS';
            replyText = 'Removed ${qty.toStringAsFixed(0)} ${product.unit} damaged ${product.name}.\n'
                'Stock: ${prev.toStringAsFixed(0)} → ${product.stockQty.toStringAsFixed(0)} ${product.unit}.\n'
                'Recorded loss: ₹${finalLoss.toStringAsFixed(0)}';
          }
          break;

        // #5: Record a Sale & Update Inventory
        case 'RECORD_SALE':
          final items = (parsed['items'] as List<dynamic>? ?? []);
          final custName = (parsed['customerName'] ?? 'Walk-in').toString().trim();
          final payStatus = (parsed['paymentStatus'] ?? 'PAID').toString().toUpperCase();
          double total = 0;
          final summaryParts = <String>[];
          var storedItems = [];

          for (final raw in items) {
            final item = raw as Map<String, dynamic>;
            final name = (item['name'] ?? '').toString().trim();
            final qty = (item['qty'] as num?)?.toDouble() ?? 1;
            double unitPrice = (item['price'] as num?)?.toDouble() ?? 0;
            final product = await _findProductByName(session, name);
            if (product != null) {
              if (unitPrice <= 0) unitPrice = product.price;
              product.stockQty = (product.stockQty - qty).clamp(0.0, double.infinity);
              await Product.db.updateRow(session, product);
              summaryParts.add('${qty.toStringAsFixed(0)} ${product.unit} ${product.name}');
              storedItems.add({'name': product.name, 'qty': qty, 'price': unitPrice});
            } else {
              summaryParts.add('${qty.toStringAsFixed(0)} $name');
              storedItems.add({'name': name, 'qty': qty, 'price': unitPrice});
            }
            total += qty * unitPrice;
          }

          await ShopOrder.db.insertRow(
            session,
            ShopOrder(
              customerName: custName,
              itemsJson: jsonEncode(storedItems),
              itemsSummary: summaryParts.join(', '),
              totalAmount: total,
              paymentStatus: payStatus,
              rawMessage: trimmed,
              createdAt: now,
            ),
          );

          if (payStatus == 'DUE' && custName.toLowerCase() != 'walk-in') {
            final c = await _findCustomerByName(session, custName);
            if (c != null) {
              c.dueAmount = c.dueAmount + total;
              await Customer.db.updateRow(session, c);
            }
          }

          replyText = 'Sale recorded ($payStatus) for $custName:\n'
              '${summaryParts.join(', ')}\n'
              'Total: ₹${total.toStringAsFixed(0)} (inventory updated).';
          break;

        // #6: Generate Customer Bill with GST
        case 'GENERATE_BILL':
          final items = (parsed['items'] as List<dynamic>? ?? []);
          final gstPct = (parsed['gstPercent'] as num?)?.toDouble() ?? 5.0;
          double subtotal = 0;
          final lines = <String>[];
          for (final raw in items) {
            final item = raw as Map<String, dynamic>;
            final name = (item['name'] ?? '').toString();
            final qty = (item['qty'] as num?)?.toDouble() ?? 1;
            final p = await _findProductByName(session, name);
            final price = p?.price ?? (item['price'] as num?)?.toDouble() ?? 0;
            final lineTotal = qty * price;
            subtotal += lineTotal;
            lines.add('• ${p?.name ?? name} x${qty.toStringAsFixed(0)}: ₹${lineTotal.toStringAsFixed(0)}');
          }
          final gstAmt = subtotal * (gstPct / 100);
          final grandTotal = subtotal + gstAmt;
          replyText = 'Customer Bill:\n${lines.join('\n')}\n'
              'Subtotal: ₹${subtotal.toStringAsFixed(2)}\n'
              'GST (${gstPct.toStringAsFixed(0)}%): ₹${gstAmt.toStringAsFixed(2)}\n'
              'Grand Total: ₹${grandTotal.toStringAsFixed(2)}';
          break;

        // #7: Daily Sales Report
        case 'DAILY_SALES_REPORT':
          final orders = await ShopOrder.db.find(session, where: (t) => t.createdAt >= todayStart);
          final revenue = orders.fold<double>(0, (sum, o) => sum + o.totalAmount);
          final itemSales = _aggregateItemSales(orders);
          final top = itemSales.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final topStr = top.take(3).map((e) => '${e.key} (${e.value.toStringAsFixed(0)})').join(', ');
          replyText = 'Today\'s Sales Report:\n'
              '• Total Revenue: ₹${revenue.toStringAsFixed(0)}\n'
              '• Transactions: ${orders.length}\n'
              '• Top Products: ${topStr.isEmpty ? "None yet" : topStr}';
          break;

        // #8: Record Expenses
        case 'RECORD_EXPENSE':
          final expenses = (parsed['expenses'] as List<dynamic>? ?? []);
          double totalExp = 0;
          final parts = <String>[];
          for (final raw in expenses) {
            final e = raw as Map<String, dynamic>;
            final cat = (e['category'] ?? 'misc').toString();
            final amt = (e['amount'] as num?)?.toDouble() ?? 0;
            totalExp += amt;
            parts.add('$cat: ₹${amt.toStringAsFixed(0)}');
          }
          intent = 'EXPENSE';
          replyText = 'Recorded expenses (${parts.join(', ')}). Total: ₹${totalExp.toStringAsFixed(0)}';
          break;

        // #9: Calculate Profit (Month)
        case 'CALCULATE_PROFIT':
          final monthStart = DateTime(now.year, now.month, 1);
          final orders = await ShopOrder.db.find(session, where: (t) => t.createdAt >= monthStart);
          final revenue = orders.fold<double>(0, (sum, o) => sum + o.totalAmount);
          final expenses = await _sumLoggedExpenses(session, since: monthStart);
          final estCogs = revenue * 0.80; // Assumes 20% average kirana margin
          final netProfit = revenue - estCogs - expenses;
          replyText = 'Monthly Profit Summary:\n'
              '• Sales Revenue: ₹${revenue.toStringAsFixed(0)}\n'
              '• Est. Purchase Cost (80%): ₹${estCogs.toStringAsFixed(0)}\n'
              '• Recorded Expenses & Losses: ₹${expenses.toStringAsFixed(0)}\n'
              '• Estimated Net Profit: ₹${netProfit.toStringAsFixed(0)}';
          break;

        // #10: Check Cash Flow (Last N Days)
        case 'CHECK_CASH_FLOW':
          final days = (parsed['days'] as num?)?.toInt() ?? 7;
          final since = now.subtract(Duration(days: days));
          final paidOrders = await ShopOrder.db.find(
            session,
            where: (t) => (t.createdAt >= since) & t.paymentStatus.equals('PAID'),
          );
          final payments = await PaymentLog.db.find(session, where: (t) => t.createdAt >= since);
          final cashIn = paidOrders.fold<double>(0, (s, o) => s + o.totalAmount) +
              payments.fold<double>(0, (s, p) => s + p.amountPaid);
          final cashOut = await _sumLoggedExpenses(session, since: since);
          replyText = 'Cash Flow (Last $days Days):\n'
              '• Money In (Cash/UPI Sales + Due Collections): ₹${cashIn.toStringAsFixed(0)}\n'
              '• Money Out (Expenses & Losses): ₹${cashOut.toStringAsFixed(0)}\n'
              '• Net Cash Flow: ₹${(cashIn - cashOut).toStringAsFixed(0)}';
          break;

        // #11: Record Customer Credit
        case 'ADD_DUE':
          final targetName = (parsed['customerName'] ?? '').toString();
          final amount = (parsed['amount'] as num?)?.toDouble() ?? 0;
          final c = await _findCustomerByName(session, targetName);
          if (c == null) {
            intent = 'UNCLEAR';
            needsClarification = true;
            replyText = 'Could not find customer "$targetName". Add them first with "add customer $targetName <phone> due $amount".';
          } else {
            final prev = c.dueAmount;
            c.dueAmount = prev + amount;
            await Customer.db.updateRow(session, c);
            replyText = 'Added ₹${amount.toStringAsFixed(0)} credit under ${c.name}.\n'
                'Previous due: ₹${prev.toStringAsFixed(0)} → New due: ₹${c.dueAmount.toStringAsFixed(0)}.';
          }
          break;

        // #12: Record Customer Payment
        case 'REDUCE_DUE':
          final targetName = (parsed['customerName'] ?? '').toString();
          final amount = (parsed['amount'] as num?)?.toDouble() ?? 0;
          final mode = (parsed['paymentMode'] ?? 'UPI').toString().toUpperCase();
          final c = await _findCustomerByName(session, targetName);
          if (c == null) {
            intent = 'UNCLEAR';
            needsClarification = true;
            replyText = 'Could not find customer "$targetName".';
          } else {
            final prev = c.dueAmount;
            final updated = await recordDuePayment(session, customerId: c.id!, amountPaid: amount, paymentMode: mode);
            replyText = 'Recorded ₹${amount.toStringAsFixed(0)} payment from ${c.name} ($mode).\n'
                'Previous due: ₹${prev.toStringAsFixed(0)} → New due: ₹${updated!.dueAmount.toStringAsFixed(0)}.';
          }
          break;

        // #13: Customer Dues
        case 'SHOW_DUES':
          final dueList = customers.where((c) => c.dueAmount > 0).toList();
          final totalDue = dueList.fold<double>(0, (s, c) => s + c.dueAmount);
          replyText = dueList.isEmpty
              ? 'No pending customer dues!'
              : 'Pending Customer Dues (Total ₹${totalDue.toStringAsFixed(0)}):\n'
                  '${dueList.map((c) => '• ${c.name}: ₹${c.dueAmount.toStringAsFixed(0)}').join('\n')}';
          break;

        // #14: Generate Purchase List
        case 'GENERATE_PURCHASE_LIST':
          final low = products.where((p) => p.stockQty <= p.lowStockLevel).toList();
          replyText = low.isEmpty
              ? 'Stock looks healthy — no urgent purchases needed right now.'
              : 'Suggested Purchase List:\n${low.map((p) => '• ${p.name}: Order ${((p.lowStockLevel * 2) - p.stockQty).clamp(1, 999).toStringAsFixed(0)} ${p.unit} (${p.supplierName ?? "Supplier"})').join('\n')}';
          break;

        // #15: Supplier Payment Tracking
        case 'SUPPLIER_PAYMENTS':
          final drafts = await RestockDraft.db.find(session, where: (t) => t.status.equals('PENDING'));
          replyText = drafts.isEmpty
              ? 'No pending supplier orders or payments.'
              : 'Pending Supplier Orders (${drafts.length}):\n${drafts.map((d) => '• ${d.supplierName}: ${d.summaryText} [${d.status}]').join('\n')}';
          break;

        // #16: Best-Selling Products (30 days)
        case 'BEST_SELLING':
          final days = (parsed['days'] as num?)?.toInt() ?? 30;
          final orders = await ShopOrder.db.find(session, where: (t) => t.createdAt >= now.subtract(Duration(days: days)));
          final sales = _aggregateItemSales(orders).entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          replyText = sales.isEmpty
              ? 'Not enough sales data in the last $days days yet.'
              : 'Top Best-Selling Products ($days days):\n${sales.take(10).map((e) => '• ${e.key}: ${e.value.toStringAsFixed(0)} sold').join('\n')}';
          break;

        // #17: Slow-Moving Products (15 days)
        case 'SLOW_MOVING':
          final days = (parsed['days'] as num?)?.toInt() ?? 15;
          final orders = await ShopOrder.db.find(session, where: (t) => t.createdAt >= now.subtract(Duration(days: days)));
          final soldNames = _aggregateItemSales(orders).keys.map((k) => k.toLowerCase()).toSet();
          final slow = products.where((p) => !soldNames.contains(p.name.toLowerCase())).toList();
          replyText = slow.isEmpty
              ? 'All products had sales in the last $days days!'
              : 'Slow-Moving Products (no sales in $days days):\n${slow.map((p) => '• ${p.name} (${p.stockQty.toStringAsFixed(0)} ${p.unit} sitting)').join('\n')}\nTip: Bundle them with fast sellers or offer a 5–10% clearance discount.';
          break;

        // #18: Sales Comparison (This Month vs Last Month)
        case 'SALES_COMPARISON':
          final thisMonthStart = DateTime(now.year, now.month, 1);
          final prevMonthStart = DateTime(now.year, now.month - 1, 1);
          final thisOrders = await ShopOrder.db.find(session, where: (t) => t.createdAt >= thisMonthStart);
          final prevOrders = await ShopOrder.db.find(
            session,
            where: (t) => (t.createdAt >= prevMonthStart) & (t.createdAt < thisMonthStart),
          );
          final thisTotal = thisOrders.fold<double>(0, (s, o) => s + o.totalAmount);
          final prevTotal = prevOrders.fold<double>(0, (s, o) => s + o.totalAmount);
          final trend = thisTotal >= prevTotal ? 'growing' : 'declining';
          replyText = 'Sales Comparison:\n'
              '• This Month: ₹${thisTotal.toStringAsFixed(0)} (${thisOrders.length} orders)\n'
              '• Last Month: ₹${prevTotal.toStringAsFixed(0)} (${prevOrders.length} orders)\n'
              '• Status: Your business is $trend compared to last month.';
          break;

        // #19: Daily Shop Summary
        case 'DAILY_SUMMARY':
          final orders = await ShopOrder.db.find(session, where: (t) => t.createdAt >= todayStart);
          final revenue = orders.fold<double>(0, (s, o) => s + o.totalAmount);
          final expenses = await _sumLoggedExpenses(session, since: todayStart);
          final estProfit = (revenue * 0.20) - expenses;
          final totalDue = customers.fold<double>(0, (s, c) => s + c.dueAmount);
          final lowCount = products.where((p) => p.stockQty <= p.lowStockLevel).length;
          replyText = 'Daily Shop Summary:\n'
              '• Today\'s Sales: ₹${revenue.toStringAsFixed(0)} (${orders.length} orders)\n'
              '• Expenses & Losses: ₹${expenses.toStringAsFixed(0)}\n'
              '• Est. Profit: ₹${estProfit.toStringAsFixed(0)}\n'
              '• Low-Stock Items: $lowCount\n'
              '• Pending Customer Dues: ₹${totalDue.toStringAsFixed(0)}';
          break;

        // #20: Morning Business Assistant (if routed via Gemini)
        case 'MORNING_BRIEF':
          replyText = await _buildMorningBrief(session, todayStart);
          break;

        // Bonus: Add Customer
        case 'ADD_CUSTOMER':
          final name = (parsed['name'] ?? '').toString().trim();
          final phone = (parsed['phone'] ?? '').toString().trim();
          final due = (parsed['due'] as num?)?.toDouble() ?? 0;
          await addCustomer(session, name: name, phone: phone, dueAmount: due);
          replyText = 'Added customer $name ($phone) with ₹${due.toStringAsFixed(0)} due.';
          break;

        default:
          intent = 'UNCLEAR';
          needsClarification = true;
          replyText = (parsed['reply'] ?? 'Could you rephrase that? Try asking about stock, sales, expenses, dues, or today\'s summary.').toString();
      }
    } catch (e) {
      intent = 'ERROR';
      replyText = 'AI error: $e';
    }

    return await ChatMessage.db.insertRow(
      session,
      ChatMessage(
        sender: 'AI',
        messageText: replyText,
        intent: intent,
        needsClarification: needsClarification,
        createdAt: DateTime.now(),
      ),
    );
  }

  // --- READ ENDPOINTS (For Frontend UI) ---
  Future<List<Product>> getProducts(Session session) async =>
      await Product.db.find(session, orderBy: (t) => t.name);

  Future<List<Product>> getLowStockProducts(Session session) async {
    final all = await Product.db.find(session);
    return all.where((p) => p.stockQty <= p.lowStockLevel).toList();
  }

  Future<List<Customer>> getCustomers(Session session) async =>
      await Customer.db.find(session, orderBy: (t) => t.dueAmount.desc());

  Future<List<ShopOrder>> getOrders(Session session) async =>
      await ShopOrder.db.find(session, orderBy: (t) => t.createdAt.desc());

  Future<List<RestockDraft>> getPendingRestocks(Session session) async =>
      await RestockDraft.db.find(session, where: (t) => t.status.equals('PENDING'));

  Future<List<ChatMessage>> getChatHistory(Session session) async =>
      await ChatMessage.db.find(session, orderBy: (t) => t.createdAt);

  // --- WRITE ENDPOINTS (For Frontend Buttons & Make.com) ---
  Future<Customer?> recordDuePayment(
    Session session, {
    required int customerId,
    required double amountPaid,
    String paymentMode = 'UPI',
  }) async {
    final customer = await Customer.db.findById(session, customerId);
    if (customer == null) return null;

    final updatedAmount = (customer.dueAmount - amountPaid).clamp(0.0, double.infinity);
    customer.dueAmount = updatedAmount;
    await Customer.db.updateRow(session, customer);

    await PaymentLog.db.insertRow(
      session,
      PaymentLog(
        customerId: customer.id!,
        customerName: customer.name,
        amountPaid: amountPaid,
        paymentMode: paymentMode,
        createdAt: DateTime.now(),
      ),
    );
    return customer;
  }

  /// Sends a polite WhatsApp due reminder via Make.com webhook & logs it in PostgreSQL
  Future<bool> sendDueReminder(Session session, int customerId) async {
    final customer = await Customer.db.findById(session, customerId);
    if (customer == null || customer.dueAmount <= 0) return false;

    final cleanPhone = customer.phone.replaceAll(RegExp(r'\D'), '');
    final phoneWithCode = cleanPhone.length == 10 ? '91$cleanPhone' : cleanPhone;
    final dueText = customer.dueAmount.toStringAsFixed(0);

    final message =
        'Namaste ${customer.name} garu! 🙏\n'
        'This is a gentle reminder regarding your pending balance of ₹$dueText at our shop.\n'
        'Whenever convenient, please clear it via Cash or UPI. Thank you for your continued support! 😊';

    final makeWebhookUrl = session.serverpod.getPassword('makeReminderWebhookUrl') ?? '';
    if (makeWebhookUrl.isNotEmpty) {
      await http.post(
        Uri.parse(makeWebhookUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'to': phoneWithCode,
          'customerName': customer.name,
          'dueAmount': customer.dueAmount,
          'message': message,
        }),
      );
    }

    customer.lastRemindedAt = DateTime.now();
    customer.reminderCount = customer.reminderCount + 1;
    await Customer.db.updateRow(session, customer);

    return true;
  }

  Future<RestockDraft?> updateRestockStatus(
    Session session, {
    required int draftId,
    required String newStatus,
  }) async {
    final draft = await RestockDraft.db.findById(session, draftId);
    if (draft == null) return null;

    draft.status = newStatus;
    if (newStatus == 'APPROVED') draft.approvedAt = DateTime.now();
    await RestockDraft.db.updateRow(session, draft);
    return draft;
  }

  /// One-tap approval to rebuy a low-stock product: records an APPROVED
  /// RestockDraft and adds the ordered quantity to the product's stock.
  Future<Product?> approveLowStockPurchase(
    Session session, {
    required int productId,
    required double orderQty,
  }) async {
    if (orderQty <= 0) return null;
    final product = await Product.db.findById(session, productId);
    if (product == null) return null;

    final now = DateTime.now();
    final previousQty = product.stockQty;
    product.stockQty = previousQty + orderQty;
    await Product.db.updateRow(session, product);

    await RestockDraft.db.insertRow(
      session,
      RestockDraft(
        supplierName: product.supplierName ?? 'Default Supplier',
        itemsJson: jsonEncode([
          {
            'name': product.name,
            'qty': orderQty,
            'unit': product.unit,
            'unitPrice': product.price,
          },
        ]),
        summaryText:
            '${product.name}: ${orderQty.toStringAsFixed(0)} ${product.unit} '
            '(Stock: ${previousQty.toStringAsFixed(0)} → ${product.stockQty.toStringAsFixed(0)} ${product.unit})',
        status: 'APPROVED',
        createdAt: now,
        approvedAt: now,
      ),
    );

    return product;
  }

  Future<void> markCustomerReminded(Session session, int customerId) async {
    final customer = await Customer.db.findById(session, customerId);
    if (customer == null) return;
    customer.lastRemindedAt = DateTime.now();
    customer.reminderCount = customer.reminderCount + 1;
    await Customer.db.updateRow(session, customer);
  }
}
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
        messageText: 'Namaste! Send me any order, payment, or stock update and I will handle the rest.',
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

  /// Processes a natural-language prompt from the chat box and updates PostgreSQL.
  Future<ChatMessage> processPrompt(Session session, String prompt) async {
    final now = DateTime.now();
    final trimmed = prompt.trim();
    final lower = trimmed.toLowerCase();

    // Save the user's message to chat_messages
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

    String replyText = '';
    String intent = 'QUESTION';
    bool needsClarification = false;

    // 1. ADD PRODUCT: e.g. "add product 10 kg Salt price 25" or "add 10 kg Salt 25"
    final addProductRegex = RegExp(
      r'add\s+(?:product\s+)?(\d+(?:\.\d+)?)\s*(kg|g|liter|l|packet|packets|pcs|piece)?\s+([a-zA-Z0-9\s]+?)\s+(?:price\s+|at\s+|rs\.?\s*|₹\s*)?(\d+(?:\.\d+)?)',
      caseSensitive: false,
    );
    final prodMatch = addProductRegex.firstMatch(trimmed);

    // 2. ADD CUSTOMER: e.g. "add customer Mohan 919876543210 due 300"
    final addCustRegex = RegExp(
      r'add\s+customer\s+([a-zA-Z\s]+?)\s+(\d{10,12})(?:\s+(?:due|udhar)\s+(\d+(?:\.\d+)?))?',
      caseSensitive: false,
    );
    final custMatch = addCustRegex.firstMatch(trimmed);

    if (custMatch != null) {
      final name = custMatch.group(1)!.trim();
      final phone = custMatch.group(2)!.trim();
      final due = double.tryParse(custMatch.group(3) ?? '0') ?? 0;
      await addCustomer(session, name: name, phone: phone, dueAmount: due);
      intent = 'CUSTOMER_ADDED';
      replyText = 'Added customer $name ($phone) with ₹${due.toStringAsFixed(0)} due.';
    } else if (prodMatch != null) {
      final qty = double.parse(prodMatch.group(1)!);
      final unit = (prodMatch.group(2) ?? 'pcs').toLowerCase();
      final name = prodMatch.group(3)!.trim();
      final price = double.parse(prodMatch.group(4)!);

      await addProduct(
        session,
        name: name,
        unit: unit,
        price: price,
        stockQty: qty,
      );
      intent = 'STOCK_UPDATE';
      replyText = 'Added $qty $unit $name at ₹${price.toStringAsFixed(0)}/$unit to your Stock table.';
    } else if (lower.contains('show') || lower.contains('list') || lower.contains('check')) {
      // Quick DB read commands
      if (lower.contains('stock') || lower.contains('product')) {
        final products = await Product.db.find(session);
        intent = 'STOCK_LIST';
        replyText = products.isEmpty
            ? 'No products in database yet.'
            : 'Current Stock (${products.length}):\n${products.map((p) => '• ${p.name}: ${p.stockQty.toStringAsFixed(0)} ${p.unit} (₹${p.price.toStringAsFixed(0)})').join('\n')}';
      } else if (lower.contains('due') || lower.contains('customer') || lower.contains('udhar')) {
        final customers = await Customer.db.find(session, orderBy: (t) => t.dueAmount.desc());
        intent = 'DUES_LIST';
        replyText = customers.isEmpty
            ? 'No customers in database yet.'
            : 'Customer Dues:\n${customers.map((c) => '• ${c.name}: ₹${c.dueAmount.toStringAsFixed(0)}').join('\n')}';
      } else {
        intent = 'QUESTION';
        replyText = 'Try: "show stock", "show dues", "add 10 kg Salt at 25", or "add customer Mohan 919876543210 due 300".';
      }
    } else {
      intent = 'UNCLEAR';
      needsClarification = true;
      replyText = 'I did not quite catch that. Try one of these:\n'
          '• "add 10 kg Salt at 25"\n'
          '• "add customer Mohan 919876543210 due 300"\n'
          '• "show stock"\n'
          '• "show dues"';
    }

    // Save AI reply to chat_messages and return it to Flutter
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
      await Customer.db.find(
        session,
        orderBy: (t) => t.dueAmount.desc(),
      );

  Future<List<ShopOrder>> getOrders(Session session) async =>
      await ShopOrder.db.find(
        session,
        orderBy: (t) => t.createdAt.desc(),
      );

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

  Future<RestockDraft?> updateRestockStatus(
    Session session, {
    required int draftId,
    required String newStatus, // 'APPROVED', 'SENT', 'DISMISSED'
  }) async {
    final draft = await RestockDraft.db.findById(session, draftId);
    if (draft == null) return null;

    draft.status = newStatus;
    if (newStatus == 'APPROVED') draft.approvedAt = DateTime.now();
    await RestockDraft.db.updateRow(session, draft);
    return draft;
  }

  Future<void> markCustomerReminded(Session session, int customerId) async {
    final customer = await Customer.db.findById(session, customerId);
    if (customer == null) return;
    customer.lastRemindedAt = DateTime.now();
    customer.reminderCount = customer.reminderCount + 1;
    await Customer.db.updateRow(session, customer);
  }
}
import 'dart:convert';

class IndianLanguage {
  final String name;
  final String nativeName;
  final String code;

  const IndianLanguage({
    required this.name,
    required this.nativeName,
    required this.code,
  });
}

const List<IndianLanguage> kSupportedLanguages = [
  IndianLanguage(name: 'English', nativeName: 'English', code: 'en-IN'),
  IndianLanguage(name: 'Hindi', nativeName: 'हिन्दी', code: 'hi-IN'),
  IndianLanguage(name: 'Telugu', nativeName: 'తెలుగు', code: 'te-IN'),
  IndianLanguage(name: 'Tamil', nativeName: 'தமிழ்', code: 'ta-IN'),
  IndianLanguage(name: 'Kannada', nativeName: 'ಕನ್ನಡ', code: 'kn-IN'),
  IndianLanguage(name: 'Malayalam', nativeName: 'മലയാളം', code: 'ml-IN'),
  IndianLanguage(name: 'Marathi', nativeName: 'मराठी', code: 'mr-IN'),
  IndianLanguage(name: 'Bengali', nativeName: 'বাংলা', code: 'bn-IN'),
  IndianLanguage(name: 'Gujarati', nativeName: 'ગુજરાતી', code: 'gu-IN'),
  IndianLanguage(name: 'Punjabi', nativeName: 'ਪੰਜਾਬੀ', code: 'pa-IN'),
];

class ShopProfile {
  final String ownerName;
  final String shopName;
  final String phone;
  final String email;
  final String shopAddress;
  final String shopCategory;
  final String languageCode;
  final String upiId;
  final String gstNumber;

  ShopProfile({
    required this.ownerName,
    required this.shopName,
    required this.phone,
    required this.email,
    required this.shopAddress,
    required this.shopCategory,
    required this.languageCode,
    this.upiId = '',
    this.gstNumber = '',
  });

  Map<String, dynamic> toJson() => {
        'ownerName': ownerName,
        'shopName': shopName,
        'phone': phone,
        'email': email,
        'shopAddress': shopAddress,
        'shopCategory': shopCategory,
        'languageCode': languageCode,
        'upiId': upiId,
        'gstNumber': gstNumber,
      };

  factory ShopProfile.fromJson(Map<String, dynamic> j) => ShopProfile(
        ownerName: j['ownerName'] ?? '',
        shopName: j['shopName'] ?? '',
        phone: j['phone'] ?? '',
        email: j['email'] ?? '',
        shopAddress: j['shopAddress'] ?? '',
        shopCategory: j['shopCategory'] ?? 'Kirana / General Store',
        languageCode: j['languageCode'] ?? 'en-IN',
        upiId: j['upiId'] ?? '',
        gstNumber: j['gstNumber'] ?? '',
      );

  String encode() => jsonEncode(toJson());
  static ShopProfile decode(String raw) => ShopProfile.fromJson(jsonDecode(raw));
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final bool isVoice;
  final String? imagePath;
  final String? intentBadge;
  final Map<String, dynamic>? structuredOrder;
  final DateTime time;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    this.isVoice = false,
    this.imagePath,
    this.intentBadge,
    this.structuredOrder,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}

class CustomerDue {
  final String id;
  final String name;
  final String phone;
  double amount;
  int overdueDays;
  bool pendingSync;

  CustomerDue({
    required this.id,
    required this.name,
    required this.phone,
    required this.amount,
    required this.overdueDays,
    this.pendingSync = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'amount': amount,
        'overdueDays': overdueDays,
        'pendingSync': pendingSync,
      };

  factory CustomerDue.fromJson(Map<String, dynamic> j) => CustomerDue(
        id: j['id'],
        name: j['name'],
        phone: j['phone'],
        amount: (j['amount'] as num).toDouble(),
        overdueDays: j['overdueDays'],
        pendingSync: j['pendingSync'] ?? false,
      );
}

class InventoryItem {
  final String name;
  int stock;
  final int reorderLevel;
  final int? expiresInDays;
  final bool isLowDemand;
  final double previousPurchasePrice;
  final double latestPurchasePrice;
  final int weeklyForecast;

  InventoryItem({
    required this.name,
    required this.stock,
    required this.reorderLevel,
    this.expiresInDays,
    this.isLowDemand = false,
    required this.previousPurchasePrice,
    required this.latestPurchasePrice,
    required this.weeklyForecast,
  });
}

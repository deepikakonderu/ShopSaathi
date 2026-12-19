/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class ShopOrder
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ShopOrder._({
    this.id,
    required this.customerName,
    this.customerId,
    required this.itemsJson,
    required this.itemsSummary,
    required this.totalAmount,
    required this.paymentStatus,
    this.rawMessage,
    required this.createdAt,
  });

  factory ShopOrder({
    int? id,
    required String customerName,
    int? customerId,
    required String itemsJson,
    required String itemsSummary,
    required double totalAmount,
    required String paymentStatus,
    String? rawMessage,
    required DateTime createdAt,
  }) = _ShopOrderImpl;

  factory ShopOrder.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShopOrder(
      id: jsonSerialization['id'] as int?,
      customerName: jsonSerialization['customerName'] as String,
      customerId: jsonSerialization['customerId'] as int?,
      itemsJson: jsonSerialization['itemsJson'] as String,
      itemsSummary: jsonSerialization['itemsSummary'] as String,
      totalAmount: (jsonSerialization['totalAmount'] as num).toDouble(),
      paymentStatus: jsonSerialization['paymentStatus'] as String,
      rawMessage: jsonSerialization['rawMessage'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String customerName;

  int? customerId;

  String itemsJson;

  String itemsSummary;

  double totalAmount;

  String paymentStatus;

  String? rawMessage;

  DateTime createdAt;

  /// Returns a shallow copy of this [ShopOrder]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ShopOrder copyWith({
    int? id,
    String? customerName,
    int? customerId,
    String? itemsJson,
    String? itemsSummary,
    double? totalAmount,
    String? paymentStatus,
    String? rawMessage,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShopOrder',
      if (id != null) 'id': id,
      'customerName': customerName,
      if (customerId != null) 'customerId': customerId,
      'itemsJson': itemsJson,
      'itemsSummary': itemsSummary,
      'totalAmount': totalAmount,
      'paymentStatus': paymentStatus,
      if (rawMessage != null) 'rawMessage': rawMessage,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShopOrder',
      if (id != null) 'id': id,
      'customerName': customerName,
      if (customerId != null) 'customerId': customerId,
      'itemsJson': itemsJson,
      'itemsSummary': itemsSummary,
      'totalAmount': totalAmount,
      'paymentStatus': paymentStatus,
      if (rawMessage != null) 'rawMessage': rawMessage,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShopOrderImpl extends ShopOrder {
  _ShopOrderImpl({
    int? id,
    required String customerName,
    int? customerId,
    required String itemsJson,
    required String itemsSummary,
    required double totalAmount,
    required String paymentStatus,
    String? rawMessage,
    required DateTime createdAt,
  }) : super._(
         id: id,
         customerName: customerName,
         customerId: customerId,
         itemsJson: itemsJson,
         itemsSummary: itemsSummary,
         totalAmount: totalAmount,
         paymentStatus: paymentStatus,
         rawMessage: rawMessage,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ShopOrder]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ShopOrder copyWith({
    Object? id = _Undefined,
    String? customerName,
    Object? customerId = _Undefined,
    String? itemsJson,
    String? itemsSummary,
    double? totalAmount,
    String? paymentStatus,
    Object? rawMessage = _Undefined,
    DateTime? createdAt,
  }) {
    return ShopOrder(
      id: id is int? ? id : this.id,
      customerName: customerName ?? this.customerName,
      customerId: customerId is int? ? customerId : this.customerId,
      itemsJson: itemsJson ?? this.itemsJson,
      itemsSummary: itemsSummary ?? this.itemsSummary,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      rawMessage: rawMessage is String? ? rawMessage : this.rawMessage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

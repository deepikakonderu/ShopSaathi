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

abstract class PaymentLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaymentLog._({
    this.id,
    required this.customerId,
    required this.customerName,
    required this.amountPaid,
    required this.paymentMode,
    required this.createdAt,
  });

  factory PaymentLog({
    int? id,
    required int customerId,
    required String customerName,
    required double amountPaid,
    required String paymentMode,
    required DateTime createdAt,
  }) = _PaymentLogImpl;

  factory PaymentLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaymentLog(
      id: jsonSerialization['id'] as int?,
      customerId: jsonSerialization['customerId'] as int,
      customerName: jsonSerialization['customerName'] as String,
      amountPaid: (jsonSerialization['amountPaid'] as num).toDouble(),
      paymentMode: jsonSerialization['paymentMode'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int customerId;

  String customerName;

  double amountPaid;

  String paymentMode;

  DateTime createdAt;

  /// Returns a shallow copy of this [PaymentLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaymentLog copyWith({
    int? id,
    int? customerId,
    String? customerName,
    double? amountPaid,
    String? paymentMode,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaymentLog',
      if (id != null) 'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'amountPaid': amountPaid,
      'paymentMode': paymentMode,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaymentLog',
      if (id != null) 'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'amountPaid': amountPaid,
      'paymentMode': paymentMode,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaymentLogImpl extends PaymentLog {
  _PaymentLogImpl({
    int? id,
    required int customerId,
    required String customerName,
    required double amountPaid,
    required String paymentMode,
    required DateTime createdAt,
  }) : super._(
         id: id,
         customerId: customerId,
         customerName: customerName,
         amountPaid: amountPaid,
         paymentMode: paymentMode,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [PaymentLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaymentLog copyWith({
    Object? id = _Undefined,
    int? customerId,
    String? customerName,
    double? amountPaid,
    String? paymentMode,
    DateTime? createdAt,
  }) {
    return PaymentLog(
      id: id is int? ? id : this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      amountPaid: amountPaid ?? this.amountPaid,
      paymentMode: paymentMode ?? this.paymentMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

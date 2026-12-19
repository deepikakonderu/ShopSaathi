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

abstract class Customer
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Customer._({
    this.id,
    required this.name,
    required this.phone,
    required this.dueAmount,
    this.lastRemindedAt,
    required this.reminderCount,
  });

  factory Customer({
    int? id,
    required String name,
    required String phone,
    required double dueAmount,
    DateTime? lastRemindedAt,
    required int reminderCount,
  }) = _CustomerImpl;

  factory Customer.fromJson(Map<String, dynamic> jsonSerialization) {
    return Customer(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      phone: jsonSerialization['phone'] as String,
      dueAmount: (jsonSerialization['dueAmount'] as num).toDouble(),
      lastRemindedAt: jsonSerialization['lastRemindedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastRemindedAt'],
            ),
      reminderCount: jsonSerialization['reminderCount'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String phone;

  double dueAmount;

  DateTime? lastRemindedAt;

  int reminderCount;

  /// Returns a shallow copy of this [Customer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Customer copyWith({
    int? id,
    String? name,
    String? phone,
    double? dueAmount,
    DateTime? lastRemindedAt = const _isc.$UndefinedDateTime(),
    int? reminderCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Customer',
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'dueAmount': dueAmount,
      if (lastRemindedAt != null) 'lastRemindedAt': lastRemindedAt?.toJson(),
      'reminderCount': reminderCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Customer',
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'dueAmount': dueAmount,
      if (lastRemindedAt != null) 'lastRemindedAt': lastRemindedAt?.toJson(),
      'reminderCount': reminderCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CustomerImpl extends Customer {
  _CustomerImpl({
    int? id,
    required String name,
    required String phone,
    required double dueAmount,
    DateTime? lastRemindedAt,
    required int reminderCount,
  }) : super._(
         id: id,
         name: name,
         phone: phone,
         dueAmount: dueAmount,
         lastRemindedAt: lastRemindedAt,
         reminderCount: reminderCount,
       );

  /// Returns a shallow copy of this [Customer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Customer copyWith({
    Object? id = _Undefined,
    String? name,
    String? phone,
    double? dueAmount,
    DateTime? lastRemindedAt = const _isc.$UndefinedDateTime(),
    int? reminderCount,
  }) {
    return Customer(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      dueAmount: dueAmount ?? this.dueAmount,
      lastRemindedAt: lastRemindedAt is _isc.UndefinedSentinel
          ? this.lastRemindedAt
          : lastRemindedAt,
      reminderCount: reminderCount ?? this.reminderCount,
    );
  }
}

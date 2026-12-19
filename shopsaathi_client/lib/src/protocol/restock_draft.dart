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

abstract class RestockDraft
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RestockDraft._({
    this.id,
    required this.supplierName,
    required this.itemsJson,
    required this.summaryText,
    required this.status,
    required this.createdAt,
    this.approvedAt,
  });

  factory RestockDraft({
    int? id,
    required String supplierName,
    required String itemsJson,
    required String summaryText,
    required String status,
    required DateTime createdAt,
    DateTime? approvedAt,
  }) = _RestockDraftImpl;

  factory RestockDraft.fromJson(Map<String, dynamic> jsonSerialization) {
    return RestockDraft(
      id: jsonSerialization['id'] as int?,
      supplierName: jsonSerialization['supplierName'] as String,
      itemsJson: jsonSerialization['itemsJson'] as String,
      summaryText: jsonSerialization['summaryText'] as String,
      status: jsonSerialization['status'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      approvedAt: jsonSerialization['approvedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['approvedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String supplierName;

  String itemsJson;

  String summaryText;

  String status;

  DateTime createdAt;

  DateTime? approvedAt;

  /// Returns a shallow copy of this [RestockDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RestockDraft copyWith({
    int? id,
    String? supplierName,
    String? itemsJson,
    String? summaryText,
    String? status,
    DateTime? createdAt,
    DateTime? approvedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RestockDraft',
      if (id != null) 'id': id,
      'supplierName': supplierName,
      'itemsJson': itemsJson,
      'summaryText': summaryText,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (approvedAt != null) 'approvedAt': approvedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RestockDraft',
      if (id != null) 'id': id,
      'supplierName': supplierName,
      'itemsJson': itemsJson,
      'summaryText': summaryText,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (approvedAt != null) 'approvedAt': approvedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RestockDraftImpl extends RestockDraft {
  _RestockDraftImpl({
    int? id,
    required String supplierName,
    required String itemsJson,
    required String summaryText,
    required String status,
    required DateTime createdAt,
    DateTime? approvedAt,
  }) : super._(
         id: id,
         supplierName: supplierName,
         itemsJson: itemsJson,
         summaryText: summaryText,
         status: status,
         createdAt: createdAt,
         approvedAt: approvedAt,
       );

  /// Returns a shallow copy of this [RestockDraft]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RestockDraft copyWith({
    Object? id = _Undefined,
    String? supplierName,
    String? itemsJson,
    String? summaryText,
    String? status,
    DateTime? createdAt,
    DateTime? approvedAt = const _isc.$UndefinedDateTime(),
  }) {
    return RestockDraft(
      id: id is int? ? id : this.id,
      supplierName: supplierName ?? this.supplierName,
      itemsJson: itemsJson ?? this.itemsJson,
      summaryText: summaryText ?? this.summaryText,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt is _isc.UndefinedSentinel
          ? this.approvedAt
          : approvedAt,
    );
  }
}

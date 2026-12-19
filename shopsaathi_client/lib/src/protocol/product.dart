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

abstract class Product
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Product._({
    this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.stockQty,
    required this.lowStockLevel,
    this.supplierName,
    this.supplierPhone,
  });

  factory Product({
    int? id,
    required String name,
    required String unit,
    required double price,
    required double stockQty,
    required double lowStockLevel,
    String? supplierName,
    String? supplierPhone,
  }) = _ProductImpl;

  factory Product.fromJson(Map<String, dynamic> jsonSerialization) {
    return Product(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      unit: jsonSerialization['unit'] as String,
      price: (jsonSerialization['price'] as num).toDouble(),
      stockQty: (jsonSerialization['stockQty'] as num).toDouble(),
      lowStockLevel: (jsonSerialization['lowStockLevel'] as num).toDouble(),
      supplierName: jsonSerialization['supplierName'] as String?,
      supplierPhone: jsonSerialization['supplierPhone'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String unit;

  double price;

  double stockQty;

  double lowStockLevel;

  String? supplierName;

  String? supplierPhone;

  /// Returns a shallow copy of this [Product]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Product copyWith({
    int? id,
    String? name,
    String? unit,
    double? price,
    double? stockQty,
    double? lowStockLevel,
    String? supplierName,
    String? supplierPhone,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Product',
      if (id != null) 'id': id,
      'name': name,
      'unit': unit,
      'price': price,
      'stockQty': stockQty,
      'lowStockLevel': lowStockLevel,
      if (supplierName != null) 'supplierName': supplierName,
      if (supplierPhone != null) 'supplierPhone': supplierPhone,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Product',
      if (id != null) 'id': id,
      'name': name,
      'unit': unit,
      'price': price,
      'stockQty': stockQty,
      'lowStockLevel': lowStockLevel,
      if (supplierName != null) 'supplierName': supplierName,
      if (supplierPhone != null) 'supplierPhone': supplierPhone,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductImpl extends Product {
  _ProductImpl({
    int? id,
    required String name,
    required String unit,
    required double price,
    required double stockQty,
    required double lowStockLevel,
    String? supplierName,
    String? supplierPhone,
  }) : super._(
         id: id,
         name: name,
         unit: unit,
         price: price,
         stockQty: stockQty,
         lowStockLevel: lowStockLevel,
         supplierName: supplierName,
         supplierPhone: supplierPhone,
       );

  /// Returns a shallow copy of this [Product]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Product copyWith({
    Object? id = _Undefined,
    String? name,
    String? unit,
    double? price,
    double? stockQty,
    double? lowStockLevel,
    Object? supplierName = _Undefined,
    Object? supplierPhone = _Undefined,
  }) {
    return Product(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      stockQty: stockQty ?? this.stockQty,
      lowStockLevel: lowStockLevel ?? this.lowStockLevel,
      supplierName: supplierName is String? ? supplierName : this.supplierName,
      supplierPhone: supplierPhone is String?
          ? supplierPhone
          : this.supplierPhone,
    );
  }
}

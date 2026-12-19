/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:shopsaathi_client/src/protocol/chat_message.dart' as _i77pas8u;
import 'package:shopsaathi_client/src/protocol/customer.dart' as _i64qxa41;
import 'package:shopsaathi_client/src/protocol/product.dart' as _invkcfhi;
import 'package:shopsaathi_client/src/protocol/restock_draft.dart' as _ihsp51do;
import 'package:shopsaathi_client/src/protocol/shop_order.dart' as _ijdnlzng;
import 'chat_message.dart' as _ivuncx2e;
import 'customer.dart' as _id4xn1l3;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'payment_log.dart' as _iz8z4pqw;
import 'product.dart' as _i8ctgxfn;
import 'restock_draft.dart' as _ilfixst6;
import 'shop_order.dart' as _iokhesfk;
export 'chat_message.dart';
export 'customer.dart';
export 'greetings/greeting.dart';
export 'payment_log.dart';
export 'product.dart';
export 'restock_draft.dart';
export 'shop_order.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ivuncx2e.ChatMessage>,
          _isc.getType<_id4xn1l3.Customer>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_iz8z4pqw.PaymentLog>,
          _isc.getType<_i8ctgxfn.Product>,
          _isc.getType<_ilfixst6.RestockDraft>,
          _isc.getType<_iokhesfk.ShopOrder>,
          _isc.getType<_ivuncx2e.ChatMessage?>,
          _isc.getType<_id4xn1l3.Customer?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_iz8z4pqw.PaymentLog?>,
          _isc.getType<_i8ctgxfn.Product?>,
          _isc.getType<_ilfixst6.RestockDraft?>,
          _isc.getType<_iokhesfk.ShopOrder?>,
          _isc.getType<List<_invkcfhi.Product>>,
          _isc.getType<List<_i64qxa41.Customer>>,
          _isc.getType<List<_ijdnlzng.ShopOrder>>,
          _isc.getType<List<_ihsp51do.RestockDraft>>,
          _isc.getType<List<_i77pas8u.ChatMessage>>,
          _isc.getType<Map<String, String>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'ChatMessage',
          'Customer',
          'Greeting',
          'PaymentLog',
          'Product',
          'RestockDraft',
          'ShopOrder',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ivuncx2e.ChatMessage) {
      return _ivuncx2e.ChatMessage.fromJson(data) as T;
    }
    if (t == _id4xn1l3.Customer) {
      return _id4xn1l3.Customer.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _iz8z4pqw.PaymentLog) {
      return _iz8z4pqw.PaymentLog.fromJson(data) as T;
    }
    if (t == _i8ctgxfn.Product) {
      return _i8ctgxfn.Product.fromJson(data) as T;
    }
    if (t == _ilfixst6.RestockDraft) {
      return _ilfixst6.RestockDraft.fromJson(data) as T;
    }
    if (t == _iokhesfk.ShopOrder) {
      return _iokhesfk.ShopOrder.fromJson(data) as T;
    }
    if (t == _isc.getType<_ivuncx2e.ChatMessage?>()) {
      return (data != null ? _ivuncx2e.ChatMessage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_id4xn1l3.Customer?>()) {
      return (data != null ? _id4xn1l3.Customer.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iz8z4pqw.PaymentLog?>()) {
      return (data != null ? _iz8z4pqw.PaymentLog.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8ctgxfn.Product?>()) {
      return (data != null ? _i8ctgxfn.Product.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilfixst6.RestockDraft?>()) {
      return (data != null ? _ilfixst6.RestockDraft.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iokhesfk.ShopOrder?>()) {
      return (data != null ? _iokhesfk.ShopOrder.fromJson(data) : null) as T;
    }
    if (t == List<_invkcfhi.Product>) {
      return (data as List)
              .map((e) => deserialize<_invkcfhi.Product>(e))
              .toList()
          as T;
    }
    if (t == List<_i64qxa41.Customer>) {
      return (data as List)
              .map((e) => deserialize<_i64qxa41.Customer>(e))
              .toList()
          as T;
    }
    if (t == List<_ijdnlzng.ShopOrder>) {
      return (data as List)
              .map((e) => deserialize<_ijdnlzng.ShopOrder>(e))
              .toList()
          as T;
    }
    if (t == List<_ihsp51do.RestockDraft>) {
      return (data as List)
              .map((e) => deserialize<_ihsp51do.RestockDraft>(e))
              .toList()
          as T;
    }
    if (t == List<_i77pas8u.ChatMessage>) {
      return (data as List)
              .map((e) => deserialize<_i77pas8u.ChatMessage>(e))
              .toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ivuncx2e.ChatMessage => 'ChatMessage',
      _id4xn1l3.Customer => 'Customer',
      _izw8z7ou.Greeting => 'Greeting',
      _iz8z4pqw.PaymentLog => 'PaymentLog',
      _i8ctgxfn.Product => 'Product',
      _ilfixst6.RestockDraft => 'RestockDraft',
      _iokhesfk.ShopOrder => 'ShopOrder',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('shopsaathi.', '');
    }

    switch (data) {
      case _ivuncx2e.ChatMessage():
        return 'ChatMessage';
      case _id4xn1l3.Customer():
        return 'Customer';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _iz8z4pqw.PaymentLog():
        return 'PaymentLog';
      case _i8ctgxfn.Product():
        return 'Product';
      case _ilfixst6.RestockDraft():
        return 'RestockDraft';
      case _iokhesfk.ShopOrder():
        return 'ShopOrder';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ChatMessage') {
      return deserialize<_ivuncx2e.ChatMessage>(data['data']);
    }
    if (dataClassName == 'Customer') {
      return deserialize<_id4xn1l3.Customer>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'PaymentLog') {
      return deserialize<_iz8z4pqw.PaymentLog>(data['data']);
    }
    if (dataClassName == 'Product') {
      return deserialize<_i8ctgxfn.Product>(data['data']);
    }
    if (dataClassName == 'RestockDraft') {
      return deserialize<_ilfixst6.RestockDraft>(data['data']);
    }
    if (dataClassName == 'ShopOrder') {
      return deserialize<_iokhesfk.ShopOrder>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('shopsaathi', this);
    _iacc.Protocol().registerHostProtocol('shopsaathi', this);
  }

  @override
  String getModuleName() => 'shopsaathi';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

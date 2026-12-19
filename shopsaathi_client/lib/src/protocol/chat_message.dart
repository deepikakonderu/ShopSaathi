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

abstract class ChatMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChatMessage._({
    this.id,
    required this.sender,
    required this.messageText,
    this.intent,
    required this.needsClarification,
    required this.createdAt,
  });

  factory ChatMessage({
    int? id,
    required String sender,
    required String messageText,
    String? intent,
    required bool needsClarification,
    required DateTime createdAt,
  }) = _ChatMessageImpl;

  factory ChatMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChatMessage(
      id: jsonSerialization['id'] as int?,
      sender: jsonSerialization['sender'] as String,
      messageText: jsonSerialization['messageText'] as String,
      intent: jsonSerialization['intent'] as String?,
      needsClarification: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['needsClarification'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String sender;

  String messageText;

  String? intent;

  bool needsClarification;

  DateTime createdAt;

  /// Returns a shallow copy of this [ChatMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChatMessage copyWith({
    int? id,
    String? sender,
    String? messageText,
    String? intent,
    bool? needsClarification,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChatMessage',
      if (id != null) 'id': id,
      'sender': sender,
      'messageText': messageText,
      if (intent != null) 'intent': intent,
      'needsClarification': needsClarification,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChatMessage',
      if (id != null) 'id': id,
      'sender': sender,
      'messageText': messageText,
      if (intent != null) 'intent': intent,
      'needsClarification': needsClarification,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ChatMessageImpl extends ChatMessage {
  _ChatMessageImpl({
    int? id,
    required String sender,
    required String messageText,
    String? intent,
    required bool needsClarification,
    required DateTime createdAt,
  }) : super._(
         id: id,
         sender: sender,
         messageText: messageText,
         intent: intent,
         needsClarification: needsClarification,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ChatMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChatMessage copyWith({
    Object? id = _Undefined,
    String? sender,
    String? messageText,
    Object? intent = _Undefined,
    bool? needsClarification,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: id is int? ? id : this.id,
      sender: sender ?? this.sender,
      messageText: messageText ?? this.messageText,
      intent: intent is String? ? intent : this.intent,
      needsClarification: needsClarification ?? this.needsClarification,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

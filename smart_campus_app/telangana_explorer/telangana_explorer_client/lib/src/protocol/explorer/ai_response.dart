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

abstract class AiResponse
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AiResponse._({
    required this.text,
    required this.modelUsed,
    required this.provider,
  });

  factory AiResponse({
    required String text,
    required String modelUsed,
    required String provider,
  }) = _AiResponseImpl;

  factory AiResponse.fromJson(Map<String, dynamic> jsonSerialization) {
    return AiResponse(
      text: jsonSerialization['text'] as String,
      modelUsed: jsonSerialization['modelUsed'] as String,
      provider: jsonSerialization['provider'] as String,
    );
  }

  String text;

  String modelUsed;

  String provider;

  /// Returns a shallow copy of this [AiResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AiResponse copyWith({
    String? text,
    String? modelUsed,
    String? provider,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AiResponse',
      'text': text,
      'modelUsed': modelUsed,
      'provider': provider,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AiResponse',
      'text': text,
      'modelUsed': modelUsed,
      'provider': provider,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AiResponseImpl extends AiResponse {
  _AiResponseImpl({
    required String text,
    required String modelUsed,
    required String provider,
  }) : super._(
         text: text,
         modelUsed: modelUsed,
         provider: provider,
       );

  /// Returns a shallow copy of this [AiResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AiResponse copyWith({
    String? text,
    String? modelUsed,
    String? provider,
  }) {
    return AiResponse(
      text: text ?? this.text,
      modelUsed: modelUsed ?? this.modelUsed,
      provider: provider ?? this.provider,
    );
  }
}

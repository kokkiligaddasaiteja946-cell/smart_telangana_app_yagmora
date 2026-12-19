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
import 'package:telangana_explorer_client/src/protocol/explorer/emergency_contact.dart'
    as _ic4ykh4t;
import 'package:telangana_explorer_client/src/protocol/explorer/favourite_place.dart'
    as _ieg8i7iw;
import 'package:telangana_explorer_client/src/protocol/explorer/sos_alert.dart'
    as _i9crzxbe;
import 'explorer/ai_response.dart' as _ixnvneai;
import 'explorer/emergency_contact.dart' as _indbno3i;
import 'explorer/favourite_place.dart' as _ikn7shfm;
import 'explorer/sos_alert.dart' as _iyk1af5s;
import 'explorer/user_profile.dart' as _iz5j4li1;
import 'greetings/greeting.dart' as _izw8z7ou;
export 'explorer/ai_response.dart';
export 'explorer/emergency_contact.dart';
export 'explorer/favourite_place.dart';
export 'explorer/sos_alert.dart';
export 'explorer/user_profile.dart';
export 'greetings/greeting.dart';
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
          _isc.getType<_ixnvneai.AiResponse>,
          _isc.getType<_indbno3i.EmergencyContact>,
          _isc.getType<_ikn7shfm.FavouritePlace>,
          _isc.getType<_iyk1af5s.SosAlert>,
          _isc.getType<_iz5j4li1.UserProfile>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ixnvneai.AiResponse?>,
          _isc.getType<_indbno3i.EmergencyContact?>,
          _isc.getType<_ikn7shfm.FavouritePlace?>,
          _isc.getType<_iyk1af5s.SosAlert?>,
          _isc.getType<_iz5j4li1.UserProfile?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ieg8i7iw.FavouritePlace>>,
          _isc.getType<List<_ic4ykh4t.EmergencyContact>>,
          _isc.getType<List<_i9crzxbe.SosAlert>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'AiResponse',
          'EmergencyContact',
          'FavouritePlace',
          'SosAlert',
          'UserProfile',
          'Greeting',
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

    if (t == _ixnvneai.AiResponse) {
      return _ixnvneai.AiResponse.fromJson(data) as T;
    }
    if (t == _indbno3i.EmergencyContact) {
      return _indbno3i.EmergencyContact.fromJson(data) as T;
    }
    if (t == _ikn7shfm.FavouritePlace) {
      return _ikn7shfm.FavouritePlace.fromJson(data) as T;
    }
    if (t == _iyk1af5s.SosAlert) {
      return _iyk1af5s.SosAlert.fromJson(data) as T;
    }
    if (t == _iz5j4li1.UserProfile) {
      return _iz5j4li1.UserProfile.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _isc.getType<_ixnvneai.AiResponse?>()) {
      return (data != null ? _ixnvneai.AiResponse.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_indbno3i.EmergencyContact?>()) {
      return (data != null ? _indbno3i.EmergencyContact.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikn7shfm.FavouritePlace?>()) {
      return (data != null ? _ikn7shfm.FavouritePlace.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iyk1af5s.SosAlert?>()) {
      return (data != null ? _iyk1af5s.SosAlert.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iz5j4li1.UserProfile?>()) {
      return (data != null ? _iz5j4li1.UserProfile.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ieg8i7iw.FavouritePlace>) {
      return (data as List)
              .map((e) => deserialize<_ieg8i7iw.FavouritePlace>(e))
              .toList()
          as T;
    }
    if (t == List<_ic4ykh4t.EmergencyContact>) {
      return (data as List)
              .map((e) => deserialize<_ic4ykh4t.EmergencyContact>(e))
              .toList()
          as T;
    }
    if (t == List<_i9crzxbe.SosAlert>) {
      return (data as List)
              .map((e) => deserialize<_i9crzxbe.SosAlert>(e))
              .toList()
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
      _ixnvneai.AiResponse => 'AiResponse',
      _indbno3i.EmergencyContact => 'EmergencyContact',
      _ikn7shfm.FavouritePlace => 'FavouritePlace',
      _iyk1af5s.SosAlert => 'SosAlert',
      _iz5j4li1.UserProfile => 'UserProfile',
      _izw8z7ou.Greeting => 'Greeting',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'telangana_explorer.',
        '',
      );
    }

    switch (data) {
      case _ixnvneai.AiResponse():
        return 'AiResponse';
      case _indbno3i.EmergencyContact():
        return 'EmergencyContact';
      case _ikn7shfm.FavouritePlace():
        return 'FavouritePlace';
      case _iyk1af5s.SosAlert():
        return 'SosAlert';
      case _iz5j4li1.UserProfile():
        return 'UserProfile';
      case _izw8z7ou.Greeting():
        return 'Greeting';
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
    if (dataClassName == 'AiResponse') {
      return deserialize<_ixnvneai.AiResponse>(data['data']);
    }
    if (dataClassName == 'EmergencyContact') {
      return deserialize<_indbno3i.EmergencyContact>(data['data']);
    }
    if (dataClassName == 'FavouritePlace') {
      return deserialize<_ikn7shfm.FavouritePlace>(data['data']);
    }
    if (dataClassName == 'SosAlert') {
      return deserialize<_iyk1af5s.SosAlert>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_iz5j4li1.UserProfile>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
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
    _iaic.Protocol().registerHostProtocol('telangana_explorer', this);
    _iacc.Protocol().registerHostProtocol('telangana_explorer', this);
  }

  @override
  String getModuleName() => 'telangana_explorer';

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

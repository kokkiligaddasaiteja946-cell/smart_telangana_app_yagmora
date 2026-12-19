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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'package:telangana_explorer_server/src/generated/explorer/emergency_contact.dart'
    as _imuhhx6u;
import 'package:telangana_explorer_server/src/generated/explorer/favourite_place.dart'
    as _iw6bvyrw;
import 'package:telangana_explorer_server/src/generated/explorer/sos_alert.dart'
    as _i5rd0qfk;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ixnvneai.AiResponse>,
          _is.getType<_indbno3i.EmergencyContact>,
          _is.getType<_ikn7shfm.FavouritePlace>,
          _is.getType<_iyk1af5s.SosAlert>,
          _is.getType<_iz5j4li1.UserProfile>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ixnvneai.AiResponse?>,
          _is.getType<_indbno3i.EmergencyContact?>,
          _is.getType<_ikn7shfm.FavouritePlace?>,
          _is.getType<_iyk1af5s.SosAlert?>,
          _is.getType<_iz5j4li1.UserProfile?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<List<String>>,
          _is.getType<List<_iw6bvyrw.FavouritePlace>>,
          _is.getType<List<_imuhhx6u.EmergencyContact>>,
          _is.getType<List<_i5rd0qfk.SosAlert>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'emergency_contact',
      dartName: 'EmergencyContact',
      schema: 'public',
      module: 'telangana_explorer',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'relation',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'emergency_contact_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'favourite_place',
      dartName: 'FavouritePlace',
      schema: 'public',
      module: 'telangana_explorer',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'placeName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'savedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'favourite_place_user_place_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'placeName',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'sos_alert',
      dartName: 'SosAlert',
      schema: 'public',
      module: 'telangana_explorer',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'message',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'latitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'longitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'mapsUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'sos_alert_user_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'user_profile',
      dartName: 'UserProfile',
      schema: 'public',
      module: 'telangana_explorer',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'displayName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'user_profile_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_ixnvneai.AiResponse?>()) {
      return (data != null ? _ixnvneai.AiResponse.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_indbno3i.EmergencyContact?>()) {
      return (data != null ? _indbno3i.EmergencyContact.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ikn7shfm.FavouritePlace?>()) {
      return (data != null ? _ikn7shfm.FavouritePlace.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iyk1af5s.SosAlert?>()) {
      return (data != null ? _iyk1af5s.SosAlert.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iz5j4li1.UserProfile?>()) {
      return (data != null ? _iz5j4li1.UserProfile.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iw6bvyrw.FavouritePlace>) {
      return (data as List)
              .map((e) => deserialize<_iw6bvyrw.FavouritePlace>(e))
              .toList()
          as T;
    }
    if (t == List<_imuhhx6u.EmergencyContact>) {
      return (data as List)
              .map((e) => deserialize<_imuhhx6u.EmergencyContact>(e))
              .toList()
          as T;
    }
    if (t == List<_i5rd0qfk.SosAlert>) {
      return (data as List)
              .map((e) => deserialize<_i5rd0qfk.SosAlert>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('telangana_explorer', this);
    _iacs.Protocol().registerHostProtocol('telangana_explorer', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _indbno3i.EmergencyContact:
        return _indbno3i.EmergencyContact.t;
      case _ikn7shfm.FavouritePlace:
        return _ikn7shfm.FavouritePlace.t;
      case _iyk1af5s.SosAlert:
        return _iyk1af5s.SosAlert.t;
      case _iz5j4li1.UserProfile:
        return _iz5j4li1.UserProfile.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

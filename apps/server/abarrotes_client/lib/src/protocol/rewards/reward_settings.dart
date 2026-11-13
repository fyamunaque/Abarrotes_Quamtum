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
import 'package:abarrotes_client/src/protocol/protocol.dart' as _iv4mbvnl;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../users/user.dart' as _iqzoui01;

/// La configuración de las recompensas. Hay un solo registro: singleton es
/// siempre true y su índice único no deja crear otro.
abstract class RewardSettings
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RewardSettings._({
    this.id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    this.updatedByUserId,
    this.updatedBy,
  }) : singleton = singleton ?? true,
       enabled = enabled ?? false,
       inactivityMonths = inactivityMonths ?? 12,
       vipMultiplierPercent = vipMultiplierPercent ?? 100,
       pointsName = pointsName ?? 'puntos',
       updatedAt = updatedAt ?? DateTime.now();

  factory RewardSettings({
    _isc.UuidValue? id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    _isc.UuidValue? updatedByUserId,
    _iqzoui01.User? updatedBy,
  }) = _RewardSettingsImpl;

  factory RewardSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardSettings(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      singleton: jsonSerialization['singleton'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['singleton']),
      enabled: jsonSerialization['enabled'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['enabled']),
      inactivityMonths: jsonSerialization['inactivityMonths'] as int?,
      vipMultiplierPercent: jsonSerialization['vipMultiplierPercent'] as int?,
      pointsName: jsonSerialization['pointsName'] as String?,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      updatedByUserId: jsonSerialization['updatedByUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['updatedByUserId'],
            ),
      updatedBy: jsonSerialization['updatedBy'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['updatedBy'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  bool singleton;

  /// Encendido, la tienda muestra las recompensas y se ganan y canjean
  /// puntos. Apagado, el saldo se conserva y los vales ya dados sirven.
  bool enabled;

  /// Meses sin actividad para que venza todo el saldo (de 1 a 60). Null:
  /// nunca vence. Ojo: el constructor pone 12 si no se pasa; para dejarlo
  /// en null, copyWith(inactivityMonths: null).
  int? inactivityMonths;

  /// El multiplicador de los VIP, en porcentaje (de 100 a 500): 150 es ×1,5.
  int vipMultiplierPercent;

  /// Cómo se llaman los puntos para el cliente, en plural.
  String pointsName;

  DateTime updatedAt;

  /// Quién la editó por última vez.
  _isc.UuidValue? updatedByUserId;

  _iqzoui01.User? updatedBy;

  /// Returns a shallow copy of this [RewardSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RewardSettings copyWith({
    _isc.UuidValue? id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    _isc.UuidValue? updatedByUserId,
    _iqzoui01.User? updatedBy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardSettings',
      if (id != null) 'id': id?.toJson(),
      'singleton': singleton,
      'enabled': enabled,
      if (inactivityMonths != null) 'inactivityMonths': inactivityMonths,
      'vipMultiplierPercent': vipMultiplierPercent,
      'pointsName': pointsName,
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
      if (updatedBy != null) 'updatedBy': updatedBy?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardSettings',
      if (id != null) 'id': id?.toJson(),
      'singleton': singleton,
      'enabled': enabled,
      if (inactivityMonths != null) 'inactivityMonths': inactivityMonths,
      'vipMultiplierPercent': vipMultiplierPercent,
      'pointsName': pointsName,
      'updatedAt': updatedAt.toJson(),
      if (updatedByUserId != null) 'updatedByUserId': updatedByUserId?.toJson(),
      if (updatedBy != null) 'updatedBy': updatedBy?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardSettingsImpl extends RewardSettings {
  _RewardSettingsImpl({
    _isc.UuidValue? id,
    bool? singleton,
    bool? enabled,
    int? inactivityMonths,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    _isc.UuidValue? updatedByUserId,
    _iqzoui01.User? updatedBy,
  }) : super._(
         id: id,
         singleton: singleton,
         enabled: enabled,
         inactivityMonths: inactivityMonths,
         vipMultiplierPercent: vipMultiplierPercent,
         pointsName: pointsName,
         updatedAt: updatedAt,
         updatedByUserId: updatedByUserId,
         updatedBy: updatedBy,
       );

  /// Returns a shallow copy of this [RewardSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RewardSettings copyWith({
    Object? id = _Undefined,
    bool? singleton,
    bool? enabled,
    Object? inactivityMonths = _Undefined,
    int? vipMultiplierPercent,
    String? pointsName,
    DateTime? updatedAt,
    Object? updatedByUserId = _Undefined,
    Object? updatedBy = _Undefined,
  }) {
    return RewardSettings(
      id: id is _isc.UuidValue? ? id : this.id,
      singleton: singleton ?? this.singleton,
      enabled: enabled ?? this.enabled,
      inactivityMonths: inactivityMonths is int?
          ? inactivityMonths
          : this.inactivityMonths,
      vipMultiplierPercent: vipMultiplierPercent ?? this.vipMultiplierPercent,
      pointsName: pointsName ?? this.pointsName,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedByUserId: updatedByUserId is _isc.UuidValue?
          ? updatedByUserId
          : this.updatedByUserId,
      updatedBy: updatedBy is _iqzoui01.User?
          ? updatedBy
          : this.updatedBy?.copyWith(),
    );
  }
}

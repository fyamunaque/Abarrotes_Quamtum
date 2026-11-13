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

/// Los puntos de un cliente: su saldo (lo que suman sus movimientos), su
/// última actividad (para el vencimiento) y su código para invitar. Se crea
/// la primera vez que hace falta (RewardLedger.account).
abstract class RewardAccount
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RewardAccount._({
    this.id,
    required this.userId,
    this.user,
    int? balance,
    required this.lastActivityAt,
    required this.referralCode,
    this.referredByUserId,
    this.referredBy,
    DateTime? createdAt,
  }) : balance = balance ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory RewardAccount({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    int? balance,
    required DateTime lastActivityAt,
    required String referralCode,
    _isc.UuidValue? referredByUserId,
    _iqzoui01.User? referredBy,
    DateTime? createdAt,
  }) = _RewardAccountImpl;

  factory RewardAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardAccount(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      balance: jsonSerialization['balance'] as int?,
      lastActivityAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastActivityAt'],
      ),
      referralCode: jsonSerialization['referralCode'] as String,
      referredByUserId: jsonSerialization['referredByUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['referredByUserId'],
            ),
      referredBy: jsonSerialization['referredBy'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['referredBy'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue userId;

  _iqzoui01.User? user;

  int balance;

  /// El último movimiento que no fue un vencimiento.
  DateTime lastActivityAt;

  /// 8 caracteres sin 0/O/1/I: lo comparte para invitar.
  String referralCode;

  /// Quién lo invitó: se elige una vez, antes de su primer pedido.
  _isc.UuidValue? referredByUserId;

  _iqzoui01.User? referredBy;

  DateTime createdAt;

  /// Returns a shallow copy of this [RewardAccount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RewardAccount copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? userId,
    _iqzoui01.User? user,
    int? balance,
    DateTime? lastActivityAt,
    String? referralCode,
    _isc.UuidValue? referredByUserId,
    _iqzoui01.User? referredBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardAccount',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'balance': balance,
      'lastActivityAt': lastActivityAt.toJson(),
      'referralCode': referralCode,
      if (referredByUserId != null)
        'referredByUserId': referredByUserId?.toJson(),
      if (referredBy != null) 'referredBy': referredBy?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardAccount',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJsonForProtocol(),
      'balance': balance,
      'lastActivityAt': lastActivityAt.toJson(),
      'referralCode': referralCode,
      if (referredByUserId != null)
        'referredByUserId': referredByUserId?.toJson(),
      if (referredBy != null) 'referredBy': referredBy?.toJsonForProtocol(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardAccountImpl extends RewardAccount {
  _RewardAccountImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    int? balance,
    required DateTime lastActivityAt,
    required String referralCode,
    _isc.UuidValue? referredByUserId,
    _iqzoui01.User? referredBy,
    DateTime? createdAt,
  }) : super._(
         id: id,
         userId: userId,
         user: user,
         balance: balance,
         lastActivityAt: lastActivityAt,
         referralCode: referralCode,
         referredByUserId: referredByUserId,
         referredBy: referredBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RewardAccount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RewardAccount copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? userId,
    Object? user = _Undefined,
    int? balance,
    DateTime? lastActivityAt,
    String? referralCode,
    Object? referredByUserId = _Undefined,
    Object? referredBy = _Undefined,
    DateTime? createdAt,
  }) {
    return RewardAccount(
      id: id is _isc.UuidValue? ? id : this.id,
      userId: userId ?? this.userId,
      user: user is _iqzoui01.User? ? user : this.user?.copyWith(),
      balance: balance ?? this.balance,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      referralCode: referralCode ?? this.referralCode,
      referredByUserId: referredByUserId is _isc.UuidValue?
          ? referredByUserId
          : this.referredByUserId,
      referredBy: referredBy is _iqzoui01.User?
          ? referredBy
          : this.referredBy?.copyWith(),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

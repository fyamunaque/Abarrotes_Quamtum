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
import '../rewards/reward_entry_kind.dart' as _iobmm58r;
import '../rewards/reward_rule.dart' as _ix3vyrf7;
import '../rewards/reward_voucher.dart' as _i41h216e;
import '../users/user.dart' as _iqzoui01;

/// Un movimiento del libro de puntos: el saldo de la cuenta es la suma de
/// los suyos. idempotencyKey (única) evita repetir lo automático: un pedido
/// ("order:<id>"), un hito ("milestone:<hito>:<cliente>") o un referido
/// ("referral:<invitado>:<rol>"). Lo manual (ajustes, vencimientos) va sin.
abstract class RewardPointEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RewardPointEntry._({
    this.id,
    required this.userId,
    this.user,
    required this.points,
    required this.kind,
    this.ruleId,
    this.rule,
    this.orderId,
    this.voucherId,
    this.voucher,
    this.staffEmail,
    this.reason,
    this.idempotencyKey,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory RewardPointEntry({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    required int points,
    required _iobmm58r.RewardEntryKind kind,
    _isc.UuidValue? ruleId,
    _ix3vyrf7.RewardRule? rule,
    _isc.UuidValue? orderId,
    _isc.UuidValue? voucherId,
    _i41h216e.RewardVoucher? voucher,
    String? staffEmail,
    String? reason,
    String? idempotencyKey,
    DateTime? createdAt,
  }) = _RewardPointEntryImpl;

  factory RewardPointEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return RewardPointEntry(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_iqzoui01.User>(
              jsonSerialization['user'],
            ),
      points: jsonSerialization['points'] as int,
      kind: _iobmm58r.RewardEntryKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      ruleId: jsonSerialization['ruleId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['ruleId']),
      rule: jsonSerialization['rule'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_ix3vyrf7.RewardRule>(
              jsonSerialization['rule'],
            ),
      orderId: jsonSerialization['orderId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['orderId']),
      voucherId: jsonSerialization['voucherId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['voucherId'],
            ),
      voucher: jsonSerialization['voucher'] == null
          ? null
          : _iv4mbvnl.Protocol().deserialize<_i41h216e.RewardVoucher>(
              jsonSerialization['voucher'],
            ),
      staffEmail: jsonSerialization['staffEmail'] as String?,
      reason: jsonSerialization['reason'] as String?,
      idempotencyKey: jsonSerialization['idempotencyKey'] as String?,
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

  /// Positivo al ganar o devolver; negativo al canjear, vencer o quitar.
  int points;

  _iobmm58r.RewardEntryKind kind;

  _isc.UuidValue? ruleId;

  /// La regla que dio los puntos, si fue una.
  _ix3vyrf7.RewardRule? rule;

  /// El pedido que dio los puntos (sin relación: pedidos no depende de
  /// recompensas).
  _isc.UuidValue? orderId;

  _isc.UuidValue? voucherId;

  /// El vale de un canje o de una devolución.
  _i41h216e.RewardVoucher? voucher;

  /// Quién hizo el ajuste.
  String? staffEmail;

  /// El motivo de un ajuste.
  String? reason;

  String? idempotencyKey;

  DateTime createdAt;

  /// Returns a shallow copy of this [RewardPointEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RewardPointEntry copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? userId,
    _iqzoui01.User? user,
    int? points,
    _iobmm58r.RewardEntryKind? kind,
    _isc.UuidValue? ruleId,
    _ix3vyrf7.RewardRule? rule,
    _isc.UuidValue? orderId,
    _isc.UuidValue? voucherId,
    _i41h216e.RewardVoucher? voucher,
    String? staffEmail,
    String? reason,
    String? idempotencyKey,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RewardPointEntry',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'points': points,
      'kind': kind.toJson(),
      if (ruleId != null) 'ruleId': ruleId?.toJson(),
      if (rule != null) 'rule': rule?.toJson(),
      if (orderId != null) 'orderId': orderId?.toJson(),
      if (voucherId != null) 'voucherId': voucherId?.toJson(),
      if (voucher != null) 'voucher': voucher?.toJson(),
      if (staffEmail != null) 'staffEmail': staffEmail,
      if (reason != null) 'reason': reason,
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RewardPointEntry',
      if (id != null) 'id': id?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJsonForProtocol(),
      'points': points,
      'kind': kind.toJson(),
      if (ruleId != null) 'ruleId': ruleId?.toJson(),
      if (rule != null) 'rule': rule?.toJsonForProtocol(),
      if (orderId != null) 'orderId': orderId?.toJson(),
      if (voucherId != null) 'voucherId': voucherId?.toJson(),
      if (voucher != null) 'voucher': voucher?.toJsonForProtocol(),
      if (staffEmail != null) 'staffEmail': staffEmail,
      if (reason != null) 'reason': reason,
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RewardPointEntryImpl extends RewardPointEntry {
  _RewardPointEntryImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue userId,
    _iqzoui01.User? user,
    required int points,
    required _iobmm58r.RewardEntryKind kind,
    _isc.UuidValue? ruleId,
    _ix3vyrf7.RewardRule? rule,
    _isc.UuidValue? orderId,
    _isc.UuidValue? voucherId,
    _i41h216e.RewardVoucher? voucher,
    String? staffEmail,
    String? reason,
    String? idempotencyKey,
    DateTime? createdAt,
  }) : super._(
         id: id,
         userId: userId,
         user: user,
         points: points,
         kind: kind,
         ruleId: ruleId,
         rule: rule,
         orderId: orderId,
         voucherId: voucherId,
         voucher: voucher,
         staffEmail: staffEmail,
         reason: reason,
         idempotencyKey: idempotencyKey,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RewardPointEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RewardPointEntry copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? userId,
    Object? user = _Undefined,
    int? points,
    _iobmm58r.RewardEntryKind? kind,
    Object? ruleId = _Undefined,
    Object? rule = _Undefined,
    Object? orderId = _Undefined,
    Object? voucherId = _Undefined,
    Object? voucher = _Undefined,
    Object? staffEmail = _Undefined,
    Object? reason = _Undefined,
    Object? idempotencyKey = _Undefined,
    DateTime? createdAt,
  }) {
    return RewardPointEntry(
      id: id is _isc.UuidValue? ? id : this.id,
      userId: userId ?? this.userId,
      user: user is _iqzoui01.User? ? user : this.user?.copyWith(),
      points: points ?? this.points,
      kind: kind ?? this.kind,
      ruleId: ruleId is _isc.UuidValue? ? ruleId : this.ruleId,
      rule: rule is _ix3vyrf7.RewardRule? ? rule : this.rule?.copyWith(),
      orderId: orderId is _isc.UuidValue? ? orderId : this.orderId,
      voucherId: voucherId is _isc.UuidValue? ? voucherId : this.voucherId,
      voucher: voucher is _i41h216e.RewardVoucher?
          ? voucher
          : this.voucher?.copyWith(),
      staffEmail: staffEmail is String? ? staffEmail : this.staffEmail,
      reason: reason is String? ? reason : this.reason,
      idempotencyKey: idempotencyKey is String?
          ? idempotencyKey
          : this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

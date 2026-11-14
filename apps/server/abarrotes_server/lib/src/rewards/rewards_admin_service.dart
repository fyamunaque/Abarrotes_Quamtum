import 'package:serverpod/serverpod.dart';

import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/pagination.dart';
import '../common/store_time.dart';
import '../generated/protocol.dart' hide AuditLogRepository;
import '../staff/audit_log_repository.dart';
import 'reward_items_admin.dart';
import 'reward_ledger.dart';
import 'reward_vouchers_admin.dart';

/// Un cliente en el listado del panel, con su saldo (0 si ya venció).
typedef CustomerPoints = ({User user, int balance, DateTime? expiresAt});

/// Un cliente en el panel: su cuenta de puntos, sus últimos movimientos y
/// sus últimos vales.
typedef CustomerRewards = ({
  User user,
  RewardAccount account,
  DateTime? expiresAt,
  List<RewardEntryRow> entries,
  List<RewardVoucher> vouchers,
});

/// Un premio entre los más canjeados.
typedef TopItem = ({UuidValue id, String name, int redeemed});

/// Lo que se movió en el mes de la tienda (dado, canjeado, vencido, el neto
/// de los ajustes del personal y lo devuelto por vales anulados), los vales
/// disponibles hoy y los 5 premios más canjeados (sin los anulados).
typedef RewardSummary = ({
  int earned,
  int redeemed,
  int expired,
  int adjusted,
  int refunded,
  int availableVouchers,
  List<TopItem> topItems,
});

/// Las recompensas desde el panel: la configuración, las reglas, los clientes
/// con sus saldos, los ajustes del personal y el resumen del mes. El
/// catálogo ([items]) y los vales ([vouchers]) van en sus propias clases.
class RewardsAdminService {
  RewardsAdminService({
    required this._ledger,
    required this._audit,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final RewardLedger _ledger;
  final AuditLogRepository _audit;
  final DateTime Function() _now;

  /// El catálogo de premios.
  late final items = RewardItemsAdmin(audit: _audit, now: _now);

  /// Buscar, entregar y anular vales.
  late final vouchers = RewardVouchersAdmin(ledger: _ledger, audit: _audit);

  Future<RewardSettings> settings(Session session) => _ledger.settings(session);

  /// Guarda la configuración (la crea la primera vez): lo que no viene
  /// queda igual; con [clearInactivity], el saldo no vence nunca.
  Future<RewardSettings> saveSettings(
    Session session,
    User by, {
    bool? enabled,
    int? inactivityMonths,
    bool clearInactivity = false,
    int? vipMultiplierPercent,
    String? pointsName,
  }) => session.db.transaction((transaction) async {
    final current =
        await RewardSettings.db.findFirstRow(
          session,
          lockMode: LockMode.forUpdate,
          transaction: transaction,
        ) ??
        await RewardSettings.db.insertRow(
          session,
          defaultRewardSettings(),
          transaction: transaction,
        );
    final saved = await RewardSettings.db.updateRow(
      session,
      current.copyWith(
        enabled: enabled ?? current.enabled,
        inactivityMonths: clearInactivity
            ? null
            : inactivityMonths ?? current.inactivityMonths,
        vipMultiplierPercent:
            vipMultiplierPercent ?? current.vipMultiplierPercent,
        pointsName: pointsName ?? current.pointsName,
        updatedAt: _now().toUtc(),
        updatedByUserId: by.id,
      ),
      transaction: transaction,
    );
    await _audit.record(
      session,
      action: AuditAction.rewardSettingsUpdated,
      actorUserId: by.id,
      details: {
        'enabled': saved.enabled,
        'inactivityMonths': saved.inactivityMonths,
        'vipMultiplierPercent': saved.vipMultiplierPercent,
        'pointsName': saved.pointsName,
      },
      transaction: transaction,
    );
    return saved;
  });

  /// Las reglas, las más nuevas primero, con si ya dieron puntos.
  Future<List<(RewardRule, bool)>> rules(Session session) async {
    final rules = await RewardRule.db.find(
      session,
      orderByList: (rule) => [rule.createdAt.desc(), rule.id.desc()],
      include: RewardRule.include(
        product: Product.include(),
        category: Category.include(),
      ),
    );
    final used = await _usedRuleIds(session, {for (final r in rules) r.id!});
    return [for (final rule in rules) (rule, used.contains(rule.id))];
  }

  /// Guarda [rule], nueva o editada, si su producto o categoría existen.
  Future<(RewardRule, bool)> saveRule(
    Session session,
    User by,
    RewardRule rule,
  ) async {
    if (rule.productId case final id?
        when await Product.db.findById(session, id) == null) {
      throw const ApiException.badRequest('Ese producto no existe');
    }
    if (rule.categoryId case final id?
        when await Category.db.findById(session, id) == null) {
      throw const ApiException.badRequest('Esa categoría no existe');
    }
    final saved = rule.id == null
        ? await RewardRule.db.insertRow(
            session,
            rule.copyWith(createdAt: _now().toUtc()),
          )
        : await RewardRule.db.updateRow(session, rule);
    await _recordRule(
      session,
      by,
      saved,
      rule.id == null ? 'creada' : 'editada',
    );
    return ruleWithRelations(session, saved.id!);
  }

  /// La regla [id] (404 si no existe), con su producto o categoría y si ya
  /// dio puntos.
  Future<(RewardRule, bool)> ruleWithRelations(
    Session session,
    UuidValue id,
  ) async {
    final rule = await RewardRule.db.findById(
      session,
      id,
      include: RewardRule.include(
        product: Product.include(),
        category: Category.include(),
      ),
    );
    if (rule == null) throw const ApiException(404, 'Regla no encontrada');
    return (rule, (await _usedRuleIds(session, {id})).isNotEmpty);
  }

  /// Borra la regla [id] si nunca dio puntos; si ya dio, 409 (se apaga).
  Future<void> deleteRule(Session session, User by, UuidValue id) async {
    final (rule, used) = await ruleWithRelations(session, id);
    if (used) {
      throw const ApiException.conflict('La regla ya dio puntos: apágala');
    }
    await RewardRule.db.deleteRow(session, rule);
    await _recordRule(session, by, rule, 'borrada');
  }

  /// Los clientes por nombre, con su saldo; [search] busca en el nombre y
  /// el correo.
  Future<(List<CustomerPoints>, int)> customers(
    Session session,
    PageQuery page, {
    String? search,
  }) async {
    Expression where(UserTable user) {
      if (search == null) return Constant.bool(true);
      final pattern = '%${escapeLike(search)}%';
      return user.name.ilike(pattern) | user.email.ilike(pattern);
    }

    final users = await User.db.find(
      session,
      where: where,
      orderByList: (user) => [user.name.asc(), user.id.asc()],
      limit: page.limit,
      offset: page.offset,
    );
    final total = await User.db.count(session, where: where);
    final settings = await _ledger.settings(session);
    final accounts = {
      if (users.isNotEmpty)
        for (final account in await RewardAccount.db.find(
          session,
          where: (account) =>
              account.userId.inSet({for (final user in users) user.id!}),
        ))
          account.userId: account,
    };
    final now = _now().toUtc();
    return (
      [
        for (final user in users)
          if (accounts[user.id] case final account?)
            _pointsOf(user, account, settings, now)
          else
            (user: user, balance: 0, expiresAt: null),
      ],
      total,
    );
  }

  /// El cliente [userId] (404 si no existe) con su cuenta (con el
  /// vencimiento aplicado), sus últimos 20 movimientos y sus últimos 20
  /// vales.
  Future<CustomerRewards> customer(Session session, UuidValue userId) async {
    final user = await User.db.findById(session, userId);
    if (user == null) throw const ApiException(404, 'Cliente no encontrado');
    final account = await session.db.transaction(
      (transaction) =>
          _ledger.account(session, userId, transaction: transaction),
    );
    final settings = await _ledger.settings(session);
    final (entries, _) = await _ledger.entries(
      session,
      userId,
      const PageQuery(1, 20),
    );
    return (
      user: user,
      account: account,
      expiresAt: _ledger.expiresAt(account, settings),
      entries: entries,
      vouchers: await vouchers.ofCustomer(session, userId),
    );
  }

  /// Da (o quita, con [points] negativos) puntos a [userId] con [reason]:
  /// queda en el libro, con quién lo hizo, y en la bitácora. El saldo no
  /// puede quedar negativo.
  Future<CustomerRewards> adjust(
    Session session,
    User by,
    UuidValue userId, {
    required int points,
    required String reason,
  }) async {
    final user = await User.db.findById(session, userId);
    if (user == null) throw const ApiException(404, 'Cliente no encontrado');
    await session.db.transaction((transaction) async {
      final account = await _ledger.account(
        session,
        userId,
        transaction: transaction,
        lock: true,
      );
      if (account.balance + points < 0) {
        throw const ApiException.conflict('El saldo no puede quedar negativo');
      }
      await _ledger.credit(
        session,
        userId: userId,
        points: points,
        kind: RewardEntryKind.adjusted,
        staffEmail: by.email,
        reason: reason,
        transaction: transaction,
      );
      await _audit.record(
        session,
        action: AuditAction.rewardPointsAdjusted,
        actorUserId: by.id,
        targetEmail: user.email,
        details: {'points': points, 'reason': reason},
        transaction: transaction,
      );
    });
    return customer(session, userId);
  }

  /// Lo que se movió desde el primer día del mes de la tienda, los vales
  /// disponibles y los premios más canjeados.
  Future<RewardSummary> summary(Session session) async {
    final since = storeDayStart(startOfMonth(storeDay(_now())));
    final entries = await RewardPointEntry.db.find(
      session,
      where: (entry) => entry.createdAt >= since,
    );
    int sum(RewardEntryKind kind) => entries
        .where((entry) => entry.kind == kind)
        .fold(0, (total, entry) => total + entry.points);
    final now = _ledger.now();
    final available = await RewardVoucher.db.count(
      session,
      where: (voucher) =>
          voucher.status.equals(RewardVoucherStatus.available) &
          (voucher.expiresAt > now),
    );
    final counts = await redeemedCounts(session);
    final top =
        (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .take(5)
            .toList();
    final topIds = <UuidValue>{for (final entry in top) entry.key};
    final names = {
      if (topIds.isNotEmpty)
        for (final item in await RewardItem.db.find(
          session,
          where: (item) => item.id.inSet(topIds),
        ))
          item.id!: item.name,
    };
    return (
      earned: sum(RewardEntryKind.earned),
      redeemed: -sum(RewardEntryKind.redeemed),
      expired: -sum(RewardEntryKind.expired),
      adjusted: sum(RewardEntryKind.adjusted),
      refunded: sum(RewardEntryKind.refunded),
      availableVouchers: available,
      topItems: [
        for (final entry in top)
          (id: entry.key, name: names[entry.key] ?? '', redeemed: entry.value),
      ],
    );
  }

  CustomerPoints _pointsOf(
    User user,
    RewardAccount account,
    RewardSettings settings,
    DateTime now,
  ) {
    final expiresAt = _ledger.expiresAt(account, settings);
    // Vencido pero sin procesar todavía (se procesa al abrirlo): ya es 0.
    final expired = expiresAt != null && !now.isBefore(expiresAt);
    return (
      user: user,
      balance: expired ? 0 : account.balance,
      expiresAt: expired ? null : expiresAt,
    );
  }

  /// Cuáles de [ids] ya dieron puntos (algún movimiento las nombra: los
  /// hitos y los referidos; los puntos de un pedido no nombran regla).
  Future<Set<UuidValue>> _usedRuleIds(
    Session session,
    Set<UuidValue> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final rows = await session.db.unsafeQuery(
      'SELECT DISTINCT "ruleId" FROM "reward_point_entries" '
      'WHERE "ruleId" IS NOT NULL',
    );
    return {
      for (final row in rows)
        if (UuidValue.fromString(row.first.toString()) case final id
            when ids.contains(id))
          id,
    };
  }

  Future<void> _recordRule(
    Session session,
    User by,
    RewardRule rule,
    String what,
  ) => _audit.record(
    session,
    action: AuditAction.rewardRuleChanged,
    actorUserId: by.id,
    details: {'rule': rule.name, 'type': rule.type.name, 'what': what},
  );
}

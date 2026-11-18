import 'package:serverpod/serverpod.dart';

import '../common/http_json.dart';
import '../generated/protocol.dart';

/// Las direcciones guardadas de cada cliente: hasta [maxAddresses], con una
/// principal (la primera, o la que marque) mientras tenga alguna.
///
/// Cada alta, cambio de principal o borrado bloquea la fila del cliente en
/// su transacción: dos a la vez se ordenan, así nunca hay 11 ni dos
/// principales.
class AddressBookService {
  const AddressBookService({this._now});

  final DateTime Function()? _now;

  static const maxAddresses = 10;

  DateTime get _nowUtc => (_now ?? DateTime.now)().toUtc();

  /// Las direcciones de [user]: la principal primero, después las más
  /// nuevas. La primera vez sin ninguna, la dirección de su perfil
  /// (`User.address`) pasa a ser "Casa" y el perfil queda sin ella.
  Future<List<CustomerAddress>> list(Session session, User user) async {
    if (user.address != null && await _count(session, user) == 0) {
      await session.db.transaction((transaction) async {
        final locked = await _lock(session, user, transaction);
        final line = locked.address?.trim();
        if (line == null || await _count(session, user, transaction) > 0) {
          return;
        }
        if (line.isNotEmpty) {
          await CustomerAddress.db.insertRow(
            session,
            _stamped(
              CustomerAddress(
                userId: user.id!,
                kind: AddressKind.home,
                line: line.length > 120 ? line.substring(0, 120) : line,
                isDefault: true,
              ),
              created: true,
            ),
            transaction: transaction,
          );
        }
        await User.db.updateRow(
          session,
          locked.copyWith(address: null),
          columns: (u) => [u.address],
          transaction: transaction,
        );
      });
    }
    return CustomerAddress.db.find(
      session,
      where: (address) => address.userId.equals(user.id),
      orderByList: (address) => [
        address.isDefault.desc(),
        address.createdAt.desc(),
        address.id.desc(),
      ],
    );
  }

  /// Guarda [address] como una dirección nueva de [user]; la primera queda
  /// como principal. La 11.ª es 409.
  Future<CustomerAddress> create(
    Session session,
    User user,
    CustomerAddress address,
  ) => session.db.transaction((transaction) async {
    await _lock(session, user, transaction);
    final count = await _count(session, user, transaction);
    if (count >= maxAddresses) {
      throw const ApiException.conflict(
        'Ya tienes 10 direcciones: borra una para agregar otra',
      );
    }
    return CustomerAddress.db.insertRow(
      session,
      _stamped(
        address.copyWith(id: null, userId: user.id, isDefault: count == 0),
        created: true,
      ),
      transaction: transaction,
    );
  });

  /// Cambia la dirección [id] de [user] con [edit]. Si queda como
  /// principal, las demás dejan de serlo. 404 si no es suya.
  Future<CustomerAddress> update(
    Session session,
    User user,
    UuidValue id, {
    required CustomerAddress Function(CustomerAddress current) edit,
  }) => session.db.transaction((transaction) async {
    await _lock(session, user, transaction);
    final current = await _find(session, user, id, transaction);
    final edited = edit(current).copyWith(id: current.id, userId: user.id);
    if (edited.isDefault && !current.isDefault) {
      await _clearDefault(session, user, transaction);
    }
    return CustomerAddress.db.updateRow(
      session,
      _stamped(
        edited.copyWith(isDefault: current.isDefault || edited.isDefault),
      ),
      transaction: transaction,
    );
  });

  /// Borra la dirección [id] de [user]. Si era la principal, la marca pasa
  /// a la más nueva de las que quedan. 404 si no es suya.
  Future<void> delete(Session session, User user, UuidValue id) =>
      session.db.transaction((transaction) async {
        await _lock(session, user, transaction);
        final current = await _find(session, user, id, transaction);
        await CustomerAddress.db.deleteRow(
          session,
          current,
          transaction: transaction,
        );
        if (!current.isDefault) return;
        final newest = await CustomerAddress.db.findFirstRow(
          session,
          where: (address) => address.userId.equals(user.id),
          orderByList: (address) => [
            address.createdAt.desc(),
            address.id.desc(),
          ],
          transaction: transaction,
        );
        if (newest != null) {
          await CustomerAddress.db.updateRow(
            session,
            newest.copyWith(isDefault: true),
            columns: (address) => [address.isDefault],
            transaction: transaction,
          );
        }
      });

  CustomerAddress _stamped(CustomerAddress address, {bool created = false}) {
    final now = _nowUtc;
    return created
        ? address.copyWith(createdAt: now, updatedAt: now)
        : address.copyWith(updatedAt: now);
  }

  Future<User> _lock(
    Session session,
    User user,
    Transaction transaction,
  ) async => (await User.db.findById(
    session,
    user.id!,
    lockMode: LockMode.forUpdate,
    transaction: transaction,
  ))!;

  Future<int> _count(
    Session session,
    User user, [
    Transaction? transaction,
  ]) => CustomerAddress.db.count(
    session,
    where: (address) => address.userId.equals(user.id),
    transaction: transaction,
  );

  Future<CustomerAddress> _find(
    Session session,
    User user,
    UuidValue id,
    Transaction transaction,
  ) async =>
      await CustomerAddress.db.findFirstRow(
        session,
        where: (address) =>
            address.id.equals(id) & address.userId.equals(user.id),
        transaction: transaction,
      ) ??
      (throw const ApiException(404, 'Dirección no encontrada'));

  Future<void> _clearDefault(
    Session session,
    User user,
    Transaction transaction,
  ) => CustomerAddress.db.updateWhere(
    session,
    columnValues: (address) => [address.isDefault(false)],
    where: (address) =>
        address.userId.equals(user.id) & address.isDefault.equals(true),
    transaction: transaction,
    noReturn: true,
  );
}

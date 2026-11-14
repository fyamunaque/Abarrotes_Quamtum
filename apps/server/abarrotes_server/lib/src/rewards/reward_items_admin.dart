import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../common/http_json.dart';
import '../generated/protocol.dart' hide AuditLogRepository;
import '../staff/audit_log_repository.dart';
import 'reward_item_images.dart';

/// Un premio con cuántos vales se dieron de él (sin los anulados).
typedef ItemWithRedeemed = (RewardItem item, int redeemed);

/// El catálogo de premios desde el panel: listarlos, crearlos, editarlos y
/// su foto. No se borran (tienen vales que los nombran): se apagan.
class RewardItemsAdmin {
  RewardItemsAdmin({
    required this._audit,
    required this._now,
    RewardItemImages? images,
  }) : _images = images ?? RewardItemImages();

  final AuditLogRepository _audit;
  final DateTime Function() _now;
  final RewardItemImages _images;

  static final _include = RewardItem.include(product: Product.include());

  /// Los premios, los más nuevos primero.
  Future<List<ItemWithRedeemed>> items(Session session) async {
    final items = await RewardItem.db.find(
      session,
      orderByList: (item) => [item.createdAt.desc(), item.id.desc()],
      include: _include,
    );
    final counts = await redeemedCounts(session);
    return [for (final item in items) (item, counts[item.id] ?? 0)];
  }

  /// El premio [id] (404 si no existe), con su producto.
  Future<ItemWithRedeemed> item(Session session, UuidValue id) async {
    final item = await RewardItem.db.findById(session, id, include: _include);
    if (item == null) throw const ApiException(404, 'Premio no encontrado');
    return (item, (await redeemedCounts(session))[id] ?? 0);
  }

  /// Guarda [item], nuevo o editado, si su producto existe. Si deja una
  /// foto subida, se borra. Queda en la bitácora.
  Future<ItemWithRedeemed> save(
    Session session,
    User by,
    RewardItem item, {
    String? previousImageUrl,
  }) async {
    if (item.productId case final id?
        when await Product.db.findById(session, id) == null) {
      throw const ApiException.badRequest('Ese producto no existe');
    }
    final creating = item.id == null;
    final saved = creating
        ? await RewardItem.db.insertRow(
            session,
            item.copyWith(createdAt: _now().toUtc()),
          )
        : await RewardItem.db.updateRow(session, item.copyWith(product: null));
    if (!creating && previousImageUrl != saved.imageUrl) {
      await _images.delete(session, previousImageUrl);
    }
    await _record(session, by, saved, creating ? 'creado' : 'editado');
    return this.item(session, saved.id!);
  }

  /// Le pone al premio [id] la foto [jpeg], ya procesada con
  /// [processImage]; la que tenía se borra si era una subida.
  Future<ItemWithRedeemed> setImage(
    Session session,
    UuidValue id,
    Uint8List jpeg,
  ) async {
    final (current, _) = await item(session, id);
    final url = await _images.store(session, id, jpeg);
    try {
      await RewardItem.db.updateRow(
        session,
        current.copyWith(imageUrl: url, product: null),
      );
    } catch (_) {
      await _images.delete(session, url);
      rethrow;
    }
    await _images.delete(session, current.imageUrl);
    return item(session, id);
  }

  /// Le quita la foto al premio [id] y la borra si era una subida.
  Future<ItemWithRedeemed> removeImage(Session session, UuidValue id) async {
    final (current, _) = await item(session, id);
    if (current.imageUrl == null) return item(session, id);
    await RewardItem.db.updateRow(
      session,
      current.copyWith(imageUrl: null, product: null),
    );
    await _images.delete(session, current.imageUrl);
    return item(session, id);
  }

  /// La foto subida [file] del premio [itemId] (JPEG), o null si no existe.
  Future<Uint8List?> image(Session session, String itemId, String file) =>
      _images.read(session, itemId, file);

  /// La foto lista para guardar: JPEG de hasta 800 px.
  Uint8List processImage(Uint8List bytes) => RewardItemImages.process(bytes);

  Future<void> _record(
    Session session,
    User by,
    RewardItem item,
    String what,
  ) => _audit.record(
    session,
    action: AuditAction.rewardItemChanged,
    actorUserId: by.id,
    details: {'item': item.name, 'type': item.type.name, 'what': what},
  );
}

/// Cuántos vales se dieron de cada premio, sin los anulados.
Future<Map<UuidValue, int>> redeemedCounts(Session session) async {
  final rows = await session.db.unsafeQuery(
    'SELECT "itemId", COUNT(*) FROM "reward_vouchers" '
    "WHERE \"status\" <> 'cancelled' GROUP BY \"itemId\"",
  );
  return {
    for (final row in rows)
      UuidValue.fromString(row[0].toString()): (row[1] as num).toInt(),
  };
}

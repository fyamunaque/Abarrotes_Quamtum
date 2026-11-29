import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../common/http_json.dart';
import '../common/store_link.dart';
import '../generated/protocol.dart';
import 'banner_images.dart';
import 'banner_rules.dart';
import 'store_link_targets.dart';

/// Lo que llega para crear un banner: su nombre, dónde va, a dónde lleva,
/// sus días y las URL externas de sus imágenes (opcionales).
typedef BannerInput = ({
  String name,
  BannerPlacement placement,
  StoreLinkInput target,
  String? startDay,
  String? endDay,
  String? desktopImageUrl,
  String? phoneImageUrl,
});

/// Lo que cambia al editarlo: cada campo en null queda como estaba, salvo
/// las fechas, que se borran con [setsStart] / [setsEnd] y el día en null.
/// Una URL de imagen reemplaza a la que tenía (una subida se borra).
typedef BannerEdit = ({
  String? name,
  BannerPlacement? placement,
  StoreLinkInput? target,
  bool setsStart,
  String? startDay,
  bool setsEnd,
  String? endDay,
  bool? active,
  String? desktopImageUrl,
  String? phoneImageUrl,
});

/// Los banners de la portada: crearlos, editarlos, ordenarlos, subir sus
/// imágenes y borrarlos (con `promotions.manage`), y los vigentes para la
/// tienda. Un banner nace apagado y al final de su lugar; se prende recién
/// con su imagen de escritorio.
class BannersService {
  BannersService({
    this._targets = const NoStoreLinkTargets(),
    BannerImages? images,
    DateTime Function()? now,
  }) : _images = images ?? BannerImages(),
       _now = now ?? DateTime.now;

  final StoreLinkTargets _targets;
  final BannerImages _images;
  final DateTime Function() _now;

  DateTime get now => _now().toUtc();

  /// Todos, el carrusel primero y cada lugar en su orden.
  Future<List<StoreBanner>> list(Session session) => StoreBanner.db.find(
    session,
    orderByList: (banner) => [
      banner.placement.asc(),
      banner.position.asc(),
      banner.createdAt.asc(),
    ],
  );

  /// De [banners], los ids de los que llevan a una categoría o un producto
  /// que ya no existe.
  Future<Set<UuidValue>> missingTargets(
    Session session,
    List<StoreBanner> banners,
  ) async {
    final missing = <UuidValue>{};
    for (final type in const [StoreLinkType.category, StoreLinkType.product]) {
      final pointing = [
        for (final banner in banners)
          if (banner.targetType == type && banner.targetId != null) banner,
      ];
      if (pointing.isEmpty) continue;
      final existing = await _targets.existing(session, type, {
        for (final banner in pointing) banner.targetId!,
      });
      missing.addAll([
        for (final banner in pointing)
          if (!existing.contains(banner.targetId)) banner.id!,
      ]);
    }
    return missing;
  }

  Future<StoreBanner> create(
    Session session,
    BannerInput input, {
    required User by,
  }) async {
    await _checkTarget(session, input.target);
    final period = _period(input.startDay, input.endDay);
    return session.db.transaction((transaction) async {
      final now = this.now;
      return StoreBanner.db.insertRow(
        session,
        StoreBanner(
          name: input.name,
          placement: input.placement,
          targetType: input.target.type,
          targetId: input.target.id,
          targetSearch: input.target.search,
          startDate: period.startDate,
          endDate: period.endDate,
          desktopImageUrl: input.desktopImageUrl,
          phoneImageUrl: input.phoneImageUrl,
          active: false,
          position: await _nextPosition(session, input.placement, transaction),
          createdAt: now,
          updatedAt: now,
          updatedByUserId: by.id,
        ),
        transaction: transaction,
      );
    });
  }

  Future<StoreBanner> update(
    Session session,
    UuidValue id,
    BannerEdit edit, {
    required User by,
  }) async {
    if (edit.target case final target?) await _checkTarget(session, target);
    final (updated, replaced) = await session.db.transaction((
      transaction,
    ) async {
      final current = await _locked(session, id, transaction);
      final desktop = edit.desktopImageUrl ?? current.desktopImageUrl;
      final phone = edit.phoneImageUrl ?? current.phoneImageUrl;
      final period = _period(
        edit.setsStart ? edit.startDay : storedStartDay(current.startDate),
        edit.setsEnd ? edit.endDay : storedEndDay(current.endDate),
      );
      final active = edit.active ?? current.active;
      if (active && desktop == null) {
        throw const ApiException.badRequest('Sube la imagen de escritorio');
      }
      final placement = edit.placement ?? current.placement;
      final moves = placement != current.placement;
      final target = edit.target;
      final updated = await StoreBanner.db.updateRow(
        session,
        current.copyWith(
          name: edit.name ?? current.name,
          placement: placement,
          position: moves
              ? await _nextPosition(session, placement, transaction)
              : current.position,
          targetType: target?.type ?? current.targetType,
          targetId: target == null ? current.targetId : target.id,
          targetSearch: target == null ? current.targetSearch : target.search,
          startDate: period.startDate,
          endDate: period.endDate,
          desktopImageUrl: desktop,
          phoneImageUrl: phone,
          active: active,
          updatedAt: now,
          updatedByUserId: by.id,
        ),
        transaction: transaction,
      );
      // Las que una URL reemplazó: si eran subidas, se borran al final.
      final replaced = [
        if (desktop != current.desktopImageUrl) current.desktopImageUrl,
        if (phone != current.phoneImageUrl) current.phoneImageUrl,
      ];
      return (updated, replaced);
    });
    for (final old in replaced) {
      await _images.delete(session, old);
    }
    return updated;
  }

  /// Lo borra, con sus imágenes.
  Future<void> delete(Session session, UuidValue id) async {
    final banner = await session.db.transaction((transaction) async {
      final banner = await _locked(session, id, transaction);
      await StoreBanner.db.deleteRow(session, banner, transaction: transaction);
      return banner;
    });
    await _images.delete(session, banner.desktopImageUrl);
    await _images.delete(session, banner.phoneImageUrl);
  }

  /// Los que la tienda muestra hoy: prendidos, dentro de sus días, con
  /// imagen de escritorio y con un destino que existe; el carrusel primero y
  /// cada lugar en su orden.
  Future<List<StoreBanner>> active(Session session) async {
    final now = this.now;
    final live = await StoreBanner.db.find(
      session,
      where: (banner) =>
          banner.active.equals(true) &
          banner.desktopImageUrl.notEquals(null) &
          (banner.startDate.equals(null) | (banner.startDate <= now)) &
          (banner.endDate.equals(null) | (banner.endDate > now)),
      orderByList: (banner) => [
        banner.placement.asc(),
        banner.position.asc(),
        banner.createdAt.asc(),
      ],
    );
    final missing = await missingTargets(session, live);
    return [
      for (final banner in live)
        if (!missing.contains(banner.id)) banner,
    ];
  }

  /// La imagen lista para guardar, según su variante.
  Uint8List processImage(Uint8List bytes, BannerVariant variant) =>
      _images.process(bytes, variant);

  /// Le pone [jpeg] (ya procesada) como su imagen [variant], en lugar de la
  /// que tenía (que se borra). No lo prende.
  Future<StoreBanner> setImage(
    Session session,
    UuidValue id,
    BannerVariant variant,
    Uint8List jpeg, {
    required User by,
  }) async {
    final url = await _images.store(session, id, jpeg);
    try {
      final (updated, old) = await session.db.transaction((transaction) async {
        final current = await _locked(session, id, transaction);
        final old = _urlOf(current, variant);
        final updated = await StoreBanner.db.updateRow(
          session,
          _withUrl(current, variant, url).copyWith(
            updatedAt: now,
            updatedByUserId: by.id,
          ),
          transaction: transaction,
        );
        return (updated, old);
      });
      await _images.delete(session, old);
      return updated;
    } catch (_) {
      await _images.delete(session, url);
      rethrow;
    }
  }

  /// Le quita su imagen [variant] (y la borra). Sin la de escritorio, queda
  /// apagado.
  Future<StoreBanner> removeImage(
    Session session,
    UuidValue id,
    BannerVariant variant, {
    required User by,
  }) async {
    final (updated, old) = await session.db.transaction((transaction) async {
      final current = await _locked(session, id, transaction);
      final old = _urlOf(current, variant);
      final updated = await StoreBanner.db.updateRow(
        session,
        _withUrl(current, variant, null).copyWith(
          active: variant == BannerVariant.desktop ? false : current.active,
          updatedAt: now,
          updatedByUserId: by.id,
        ),
        transaction: transaction,
      );
      return (updated, old);
    });
    await _images.delete(session, old);
    return updated;
  }

  /// La imagen subida [file] del banner [bannerId] (JPEG), o null.
  Future<Uint8List?> image(Session session, String bannerId, String file) =>
      _images.read(session, bannerId, file);

  String? _urlOf(StoreBanner banner, BannerVariant variant) =>
      switch (variant) {
        BannerVariant.desktop => banner.desktopImageUrl,
        BannerVariant.phone => banner.phoneImageUrl,
      };

  StoreBanner _withUrl(
    StoreBanner banner,
    BannerVariant variant,
    String? url,
  ) => switch (variant) {
    BannerVariant.desktop => banner.copyWith(desktopImageUrl: url),
    BannerVariant.phone => banner.copyWith(phoneImageUrl: url),
  };

  /// Ordena los banners de [placement] como [ids], que tienen que ser
  /// exactamente los de ese lugar, cada uno una vez. Bloquea las filas de ese
  /// lugar: dos personas ordenando a la vez se ordenan ahí.
  Future<List<StoreBanner>> reorder(
    Session session,
    BannerPlacement placement,
    List<UuidValue> ids, {
    required User by,
  }) => session.db.transaction((transaction) async {
    final banners = await StoreBanner.db.find(
      session,
      where: (banner) => banner.placement.equals(placement),
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );
    final byId = {for (final banner in banners) banner.id!: banner};
    if (ids.length != banners.length ||
        ids.toSet().length != ids.length ||
        !ids.every(byId.containsKey)) {
      throw const ApiException.badRequest(
        'ids tiene que traer cada banner de ese lugar una vez',
      );
    }
    final now = this.now;
    return [
      for (final (position, id) in ids.indexed)
        await StoreBanner.db.updateRow(
          session,
          byId[id]!.copyWith(
            position: position,
            updatedAt: now,
            updatedByUserId: by.id,
          ),
          transaction: transaction,
        ),
    ];
  });

  Future<StoreBanner> _locked(
    Session session,
    UuidValue id,
    Transaction transaction,
  ) async =>
      await StoreBanner.db.findById(
        session,
        id,
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      ) ??
      (throw const ApiException(404, 'Banner no encontrado'));

  Future<int> _nextPosition(
    Session session,
    BannerPlacement placement,
    Transaction transaction,
  ) async {
    final last = await StoreBanner.db.findFirstRow(
      session,
      where: (banner) => banner.placement.equals(placement),
      orderByList: (banner) => [banner.position.desc()],
      transaction: transaction,
    );
    return last == null ? 0 : last.position + 1;
  }

  /// 400 si el destino (categoría o producto) ya no existe.
  Future<void> _checkTarget(Session session, StoreLinkInput target) async {
    final id = target.id;
    if (id == null) return;
    final existing = await _targets.existing(session, target.type, {id});
    if (!existing.contains(id)) {
      throw const ApiException.badRequest('Ese destino ya no existe');
    }
  }

  ({DateTime? startDate, DateTime? endDate}) _period(
    String? startDay,
    String? endDay,
  ) {
    if (startDay != null && endDay != null && endDay.compareTo(startDay) < 0) {
      throw const ApiException.badRequest(
        'endDate no puede ser antes de startDate',
      );
    }
    return toStoredBannerPeriod(startDay, endDay);
  }
}

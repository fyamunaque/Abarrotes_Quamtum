import 'package:serverpod/serverpod.dart';

import '../common/input_reader.dart';
import '../generated/protocol.dart';

/// Si los lugares a los que lleva un banner todavía existen: las categorías
/// que no se borraron y los productos activos. Lo implementa `products`
/// (`CatalogLinkTargets`) y llega a los banners por constructor, así este
/// dominio no importa la lógica del catálogo.
abstract interface class StoreLinkTargets {
  /// De [ids] (categorías o productos, según [type]), los que existen. Para
  /// los demás tipos (sin id), vacío.
  Future<Set<UuidValue>> existing(
    Session session,
    StoreLinkType type,
    Set<UuidValue> ids,
  );
}

/// Sin catálogo (los tests que no lo usan): todo existe.
class NoStoreLinkTargets implements StoreLinkTargets {
  const NoStoreLinkTargets();

  @override
  Future<Set<UuidValue>> existing(
    Session session,
    StoreLinkType type,
    Set<UuidValue> ids,
  ) async => switch (type) {
    StoreLinkType.category || StoreLinkType.product => ids,
    _ => const {},
  };
}

/// A dónde lleva algo, como llega en el body: el tipo y, según el tipo, el
/// id (categoría o producto) o el texto de la búsqueda.
typedef StoreLinkInput = ({StoreLinkType type, UuidValue? id, String? search});

/// Lee el destino [field] (`{type, id?, search?}`): `category` y `product`
/// piden `id`; `search`, un texto de 1 a 100; los demás, ni `id` ni
/// `search`. Los errores van al body.
StoreLinkInput? readStoreLink(
  InputReader body,
  String field, {
  bool required = true,
  bool nullable = false,
}) {
  final link = body.object(
    field,
    allowed: const {'type', 'id', 'search'},
    required: required,
    nullable: nullable,
  );
  if (link == null) return null;
  final type = link.oneOf('type', StoreLinkType.values);
  final id = link.uuid('id', required: false);
  final search = link.text('search', maxLength: 100, required: false);
  if (type == null) return null;
  final needsId =
      type == StoreLinkType.category || type == StoreLinkType.product;
  if (needsId && id == null) {
    body.reject('$field.id es obligatorio para ${type.name}');
  } else if (!needsId && link.has('id')) {
    body.reject('$field.id no va con ${type.name}');
  }
  if (type == StoreLinkType.search && search == null) {
    body.reject('$field.search es obligatorio para search');
  } else if (type != StoreLinkType.search && link.has('search')) {
    body.reject('$field.search no va con ${type.name}');
  }
  return (
    type: type,
    id: needsId ? id : null,
    search: type == StoreLinkType.search ? search : null,
  );
}

/// El destino como lo lee la app: `{type, id, search}`.
Map<String, Object?> storeLinkJson(
  StoreLinkType type,
  UuidValue? id,
  String? search,
) => {'type': type.name, 'id': id?.toString(), 'search': search};

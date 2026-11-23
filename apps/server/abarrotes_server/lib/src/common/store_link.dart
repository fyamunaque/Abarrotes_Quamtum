import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'input_reader.dart';

/// A dónde lleva algo (un banner, el aviso de la tienda), como llega en el
/// body: el tipo y, según el tipo, el id (categoría o producto) o el texto de
/// la búsqueda. Lo comparten los banners y la tienda.
typedef StoreLinkInput = ({StoreLinkType type, UuidValue? id, String? search});

/// Lee el destino [field] de [body] (`{type, id?, search?}`): `category` y
/// `product` piden `id`; `search`, un texto de 1 a 100; los demás, ni `id`
/// ni `search`. Los errores van al body, con [label] como nombre (por
/// defecto [field]; p. ej. `notice.target` dentro del aviso).
StoreLinkInput? readStoreLink(
  InputReader body,
  String field, {
  String? label,
  bool required = true,
  bool nullable = false,
}) {
  final name = label ?? field;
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
    body.reject('$name.id es obligatorio para ${type.name}');
  } else if (!needsId && link.has('id')) {
    body.reject('$name.id no va con ${type.name}');
  }
  if (type == StoreLinkType.search && search == null) {
    body.reject('$name.search es obligatorio para search');
  } else if (type != StoreLinkType.search && link.has('search')) {
    body.reject('$name.search no va con ${type.name}');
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

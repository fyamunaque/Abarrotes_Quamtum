import 'package:serverpod/serverpod.dart';

import '../auth/guards.dart';
import '../common/api_route.dart';
import '../common/http_json.dart';
import '../common/input_reader.dart';
import '../generated/protocol.dart';
import 'address_book_service.dart';

/// Las direcciones guardadas del cliente (con su cuenta).
List<RouteEntry> addressesRoutes(AddressBookService book, Guards guards) => [
  (
    '/users/me/addresses',
    // La principal primero, después las más nuevas.
    guards.signedIn(
      ApiRoute(Method.get, (session, request) async {
        InputReader.query(request, allowed: const {}).check();
        final addresses = await book.list(session, request.currentUser);
        return jsonResponse(200, [
          for (final address in addresses) customerAddressJson(address),
        ]);
      }),
    ),
  ),
  (
    '/users/me/addresses',
    // Una nueva; la primera queda como principal. La 11.ª es 409.
    guards.signedIn(
      ApiRoute(Method.post, (session, request) async {
        final user = request.currentUser;
        final address = readAddress(
          await readJsonBody(request),
          current: CustomerAddress(
            userId: user.id!,
            kind: AddressKind.home,
            line: '',
          ),
          creating: true,
        );
        final saved = await book.create(session, user, address);
        return jsonResponse(201, customerAddressJson(saved));
      }),
    ),
  ),
  (
    '/users/me/addresses/:id',
    // Lo que no viene queda igual; un opcional en null se borra. Con
    // isDefault: true, la marca como principal.
    guards.signedIn(
      ApiRoute(Method.patch, (session, request) async {
        final json = await readJsonBody(request);
        final saved = await book.update(
          session,
          request.currentUser,
          idParam(request),
          edit: (current) => readAddress(json, current: current),
        );
        return jsonResponse(200, customerAddressJson(saved));
      }),
    ),
  ),
  (
    '/users/me/addresses/:id',
    guards.signedIn(
      ApiRoute(Method.delete, (session, request) async {
        await book.delete(session, request.currentUser, idParam(request));
        return Response.noContent();
      }),
    ),
  ),
];

/// [current] con los cambios de [json]: lo que no viene queda igual y un
/// opcional en null se borra. Revisa los campos y la dirección completa
/// (Otra pide nombre y las demás no lo llevan; la ubicación va completa) y
/// junta los errores en un 400.
CustomerAddress readAddress(
  Object? json, {
  required CustomerAddress current,
  bool creating = false,
}) {
  final body = InputReader.body(
    json,
    allowed: {
      'kind',
      'name',
      'line',
      'details',
      'reference',
      'latitude',
      'longitude',
      if (!creating) 'isDefault',
    },
  );
  final map = json is Map<String, Object?> ? json : const <String, Object?>{};
  final kind = body.oneOf('kind', AddressKind.values, required: creating);
  final name = body.text('name', maxLength: 30, nullable: true);
  final line = body.text('line', maxLength: 120, required: creating);
  final details = body.text('details', maxLength: 60, nullable: true);
  final reference = body.text('reference', maxLength: 120, nullable: true);
  final latitude = body.decimal(
    'latitude',
    min: -90,
    max: 90,
    nullable: true,
  );
  final longitude = body.decimal(
    'longitude',
    min: -180,
    max: 180,
    nullable: true,
  );
  final isDefault = body.boolean('isDefault', required: false);
  if (isDefault == false) {
    body.reject('isDefault solo puede ser true: marca otra como principal');
  }
  body.check();

  T? pick<T>(String field, T? read, T? old) =>
      map.containsKey(field) ? read : old;
  final address = current.copyWith(
    kind: kind ?? current.kind,
    name: pick('name', name, current.name),
    line: line ?? current.line,
    details: pick('details', details, current.details),
    reference: pick('reference', reference, current.reference),
    latitude: pick('latitude', latitude, current.latitude),
    longitude: pick('longitude', longitude, current.longitude),
    isDefault: isDefault ?? current.isDefault,
  );
  final problems = [
    if (address.line.trim().isEmpty) 'line es obligatorio',
    if (address.kind == AddressKind.other && (address.name ?? '').isEmpty)
      'Una dirección "Otra" pide su nombre (name)',
    if (address.kind != AddressKind.other && address.name != null)
      'name va solo en una dirección "Otra"',
    if ((address.latitude == null) != (address.longitude == null))
      'latitude y longitude van juntas',
  ];
  if (problems.isNotEmpty) throw ApiException.badRequest(problems);
  return address;
}

/// Como la lee la app (`CustomerAddress.fromJson`).
Map<String, Object?> customerAddressJson(CustomerAddress address) => {
  'id': address.id.toString(),
  'kind': address.kind.name,
  'name': address.name,
  'line': address.line,
  'details': address.details,
  'reference': address.reference,
  'latitude': address.latitude,
  'longitude': address.longitude,
  'isDefault': address.isDefault,
};

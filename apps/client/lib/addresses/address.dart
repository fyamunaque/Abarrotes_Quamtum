/// Qué es una dirección guardada (`AddressKind` en apps/server).
enum AddressKind {
  home,
  work,
  other;

  /// La de [name]; una desconocida cuenta como Otra.
  static AddressKind fromName(Object? name) =>
      values.asNameMap()[name] ?? other;
}

/// Una dirección guardada del cliente (`/users/me/addresses`): su tipo, la
/// calle y el número, el detalle, la referencia, la ubicación (opcional) y si
/// es la principal.
class CustomerAddress {
  const CustomerAddress({
    this.id,
    required this.kind,
    required this.line,
    this.name,
    this.details,
    this.reference,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  /// Lanza [FormatException] si [json] no tiene esa forma.
  factory CustomerAddress.fromJson(Object? json) => switch (json) {
    {'id': final String id, 'line': final String line} &&
        final Map<String, Object?> map =>
      CustomerAddress(
        id: id,
        kind: AddressKind.fromName(map['kind']),
        line: line,
        name: map['name'] as String?,
        details: map['details'] as String?,
        reference: map['reference'] as String?,
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
        isDefault: map['isDefault'] == true,
      ),
    _ => throw FormatException('No es una dirección', json),
  };

  /// Null en una que todavía no se guardó.
  final String? id;
  final AddressKind kind;

  /// Solo en una Otra: su nombre ("Casa de mamá").
  final String? name;
  final String line;
  final String? details;
  final String? reference;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  /// "Casa", "Trabajo" o el nombre de una Otra.
  String get label => switch (kind) {
    AddressKind.home => 'Casa',
    AddressKind.work => 'Trabajo',
    AddressKind.other => name ?? 'Otra',
  };

  bool get hasLocation => latitude != null && longitude != null;

  /// La dirección en una línea: "Av. Arequipa 123, Dpto 402".
  String get summary => [line, ?details].join(', ');

  /// El body de `POST` y `PATCH` (sin `isDefault`, que va aparte).
  Map<String, Object?> toBody() => {
    'kind': kind.name,
    'name': kind == AddressKind.other ? name : null,
    'line': line,
    'details': details,
    'reference': reference,
    'latitude': latitude,
    'longitude': longitude,
  };
}

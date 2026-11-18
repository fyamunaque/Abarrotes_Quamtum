# Direcciones guardadas y envío acordado Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Que el cliente guarde sus direcciones y que el envío de cada pedido a domicilio lo ponga un trabajador (viendo la dirección en Google Maps), y el cliente lo acepte, lo negocie, cancele o recoja.

**Architecture:** Las direcciones son un modelo del dominio `users`; la ubicación y las tarifas de la tienda, campos de `StoreSettings` (`store`). En `orders`, el envío es un estado aparte del pedido (`deliveryFeeStatus`, sin tocar el enum de estados) con su historial (`DeliveryFeeOffer`) y su servicio; recibe las direcciones y las tarifas por dos interfaces (`DeliveryAddresses`, `DeliveryRates`) inyectadas en `server.dart`, como `VoucherBenefits`. En la app, el GPS y abrir Maps van detrás de repositorios (`geolocator`, `url_launcher`).

**Tech Stack:** Serverpod 4 (Dart), PostgreSQL, Flutter con Riverpod y go_router, `geolocator`, `url_launcher`.

**Spec:** `docs/superpowers/specs/2026-11-18-direcciones-y-envio-design.md`

## Global Constraints

- Dos PR encadenados sobre `feature/recompensas-canjes`: el PR 1 en `feature/direcciones` (Tasks 1–9), el PR 2 en `feature/envio-acordado` (Tasks 10–17), cortada de `feature/direcciones` al empezar la Task 10. Una migración por PR (`--tag direcciones`, `--tag envio-acordado`).
- Entidades y campos en inglés; el texto de la app y de los errores en español, con los textos exactos de la spec.
- Montos en céntimos enteros; en el JSON, los montos como texto (`"6.2"`); en los bodies, como número (`6.2`).
- `orders` no importa la lógica de `users` ni de `store`: solo las interfaces de `orders/`. El enum `OrderStatus` no cambia.
- Cada ruta nueva con su fila en `test/unit/auth/route_permissions_test.dart`.
- La app: el GPS, abrir enlaces, HTTP y el almacenamiento solo detrás de repositorios con providers; colores desde `context.palette`; rutas en `router/routes.dart`.
- Comandos: el servidor, desde `apps/server/abarrotes_server` con `export PATH=/c/Users/aligh/develop/flutter/bin:$PATH` (`dart test …`, `dart analyze --fatal-infos lib test`, `serverpod generate`, `serverpod create-migration --tag …`, `dart run bin/main.dart --role maintenance --apply-migrations`). La app, desde `apps/client` con `node <run-each2> . <tests>` (el runner que reintenta las caídas de flutter_tester) y `flutter analyze --no-pub lib test`.
- Commits en Conventional Commits, en español, con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. La versión 1.0.4+5 de `apps/client/pubspec.yaml` está sin commitear y no entra en estos commits: la Task 5 commitea solo las líneas de sus dependencias.

## Review Focus

1. **El cliente responde a un pedido que la tienda ya canceló o confirmó:** 409 "El pedido ya no espera tu respuesta", sin tocar el pedido (test en la Task 12).
2. **Pasar a recojo un pedido con vale y código de entrega:** queda con su código de recojo, sin código de entrega ni copia de la dirección, el vale sigue usado y el total sin envío (test en la Task 12).
3. **Cancelar por rechazo un pedido que usó un vale:** el vale vuelve a estar disponible y el stock vuelve (test en la Task 12).
4. **La tienda intenta cambiar un envío ya aceptado:** 409 "El envío ya está aceptado"; el total del cliente no cambia (test en la Task 12).
5. **Un pedido de recojo o de una app anterior (dirección en texto):** el envío es `notNeeded` y la tienda lo confirma como hoy (test en la Task 12).

---

# PR 1: Las direcciones (`feature/direcciones`)

### Task 1: Los modelos de las direcciones

**Files:**
- Create: `apps/server/abarrotes_server/lib/src/users/customer_address.spy.yaml`, `address_kind.spy.yaml`
- Modify: `lib/src/store/store_settings.spy.yaml`, `lib/src/orders/order.spy.yaml`
- Test: `test/integration/addresses_model_test.dart`

**Interfaces:**
- Produces:
  - `CustomerAddress` (`table: customer_addresses`): `user` (relación, `onDelete=Restrict`), `kind: AddressKind`, `name: String?`, `line: String`, `details: String?`, `reference: String?`, `latitude: double?`, `longitude: double?`, `isDefault: bool` (false), `createdAt`, `updatedAt` (now); índice por `userId`.
  - `AddressKind` (`serialized: byName`): `home`, `work`, `other`.
  - `StoreSettings`: `latitude: double?`, `longitude: double?`.
  - `Order`: `deliveryAddressLabel: String?`, `deliveryDetails: String?`, `deliveryReference: String?`, `deliveryLatitude: double?`, `deliveryLongitude: double?`.

- [ ] **Step 1: Write the failing tests:** `'una dirección se guarda con su ubicación'` y `'no se borra un usuario con direcciones'` (`DatabaseQueryException` con código `23001`).
- [ ] **Step 2: Run** `dart test test/integration/addresses_model_test.dart`. Expected: FAIL (no compila).
- [ ] **Step 3: Implement** los `.spy.yaml`, `serverpod generate`, `serverpod create-migration --tag direcciones` y aplicarla; revisar la tabla con `psql`.
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): los modelos de las direcciones`.

### Task 2: La libreta de direcciones

**Files:**
- Create: `lib/src/users/address_book_service.dart`, `lib/src/users/addresses_routes.dart`
- Modify: `lib/src/common/input_reader.dart`, `lib/src/users/users_routes.dart`, `test/unit/auth/route_permissions_test.dart`, `test/unit/common/input_reader_test.dart`, `apps/server/README.md`
- Test: `test/integration/addresses_routes_test.dart`

**Interfaces:**
- Produces:
  - `double? InputReader.decimal(String field, {required double min, required double max, bool required = true, bool nullable = false})`.
  - `AddressBookService` con `list(Session, User)`, `create(Session, User, CustomerAddress)`, `update(Session, User, UuidValue id, {required CustomerAddress Function(CustomerAddress) edit})`, `delete(Session, User, UuidValue id)` y `static const maxAddresses = 10`.
  - Rutas con cuenta: `GET`, `POST /users/me/addresses`; `PATCH`, `DELETE /users/me/addresses/:id` (204).
  - `Map<String, Object?> customerAddressJson(CustomerAddress)`: `{id, kind, name, line, details, reference, latitude, longitude, isDefault}`.
- Reglas: las de la spec ("Qué guarda cada una"). `PATCH` con `isDefault: true` la marca como principal (`false` es 400). Una ajena es 404 "Dirección no encontrada". Cada alta, cambio de principal o borrado bloquea la fila del `User` (`LockMode.forUpdate`) en la transacción. "Casa" desde `User.address` se crea en `list`, una vez.

- [ ] **Step 1: Write the failing tests:**
  - `'la primera es la principal y la lista la pone primero'`;
  - `'marcar otra como principal desmarca la anterior'`;
  - `'borrar la principal pasa la marca a la más nueva'`;
  - `'la 11.ª es 409'` y `'dos altas a la vez con 9: una pasa y la otra es 409'` (grupo con `RollbackDatabase.disabled`);
  - `'Otra pide nombre; Casa no lo acepta'` y `'la ubicación va completa y en rango'`;
  - `'la de otro cliente es 404'`;
  - `'la dirección del perfil pasa a Casa una sola vez'`;
  - `InputReader.decimal` fuera de rango y no numérico;
  - las filas de permisos (`'cuenta'`).
- [ ] **Step 2: Run** `dart test test/integration/addresses_routes_test.dart test/unit/common/input_reader_test.dart test/unit/auth/route_permissions_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y las rutas en `apps/server/README.md`.
- [ ] **Step 4: Run** el test y `dart analyze --fatal-infos lib test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): la libreta de direcciones`.

### Task 3: El pedido con la dirección guardada y la ubicación de la tienda

**Files:**
- Create: `lib/src/orders/delivery_addresses.dart`, `lib/src/users/address_book_delivery.dart`
- Modify: `lib/src/orders/orders_service.dart`, `orders_routes.dart`, `lib/src/store/store_routes.dart`, `lib/server.dart`, `apps/server/README.md`
- Test: `test/integration/orders_addresses_test.dart`, `test/integration/store_routes_test.dart` (se extiende)

**Interfaces:**
- Produces, en `orders/delivery_addresses.dart`:
  ```dart
  typedef DeliveryAddress = ({String line, String? details, String? reference, String label, double? latitude, double? longitude});
  abstract interface class DeliveryAddresses {
    /// [addressId] de [customerId] o, sin id, su principal; null si no tiene direcciones.
    /// Lanza 400 "Esa dirección ya no existe" si el id no existe o no es suyo.
    Future<DeliveryAddress?> find(Session session, {required UuidValue customerId, UuidValue? addressId, Transaction? transaction});
  }
  ```
  `NoDeliveryAddresses` (siempre null); `AddressBookDelivery implements DeliveryAddresses` (en `users/`). `label`: "Casa", "Trabajo" o el `name`.
- `POST /orders`, a domicilio: `addressId` (opcional: sin él, la principal) o `deliveryAddress` en texto (una app anterior). Sin ninguno y sin direcciones: 400 "Agrega una dirección de entrega". Copia `line` en `deliveryAddress` y el resto en sus campos. Con recojo, `addressId` se ignora.
- `orderJson` suma `deliveryAddressLabel`, `deliveryDetails`, `deliveryReference`; `adminOrderJson`, además, `deliveryLocation` (`{latitude, longitude}` o null).
- `PATCH /store` acepta `latitude` y `longitude` (con `decimal`, juntas o ninguna; null las quita); `storeSettingsJson` las devuelve.

- [ ] **Step 1: Write the failing tests:**
  - `'pedir con addressId copia la dirección'` y `'sin addressId usa la principal'`;
  - `'editar o borrar la dirección después no cambia el pedido'`;
  - `'una dirección borrada o de otro cliente es 400'`;
  - `'sin direcciones ni texto es 400'`;
  - `'una app anterior manda la dirección en texto'`;
  - `'con recojo, addressId no se copia'`;
  - `'la ubicación del pedido solo va al personal'`;
  - en `store_routes_test.dart`: `'la ubicación de la tienda va completa y en rango'`.
- [ ] **Step 2: Run** `dart test test/integration/orders_addresses_test.dart test/integration/store_routes_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** La dirección se busca dentro de la transacción del pedido.
- [ ] **Step 4: Run** el test, `orders_routes_test.dart` y `rewards_checkout_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el pedido con la dirección guardada`.

### Task 4: Direcciones y ubicación de ejemplo

**Files:**
- Modify: `lib/src/dev/dev_seed.dart`, `bin/seed_dev.dart`, `test/integration/dev_seed_test.dart`, `apps/server/README.md`

**Interfaces:**
- Produces:
  - `Future<int> seedDevAddresses(Session session)`: al cliente de ejemplo (`seed-cliente-demo`), si no tiene direcciones, "Casa" (Av. Arequipa 1234, Lince; dpto 402; frente al parque; `-12.0853, -77.0346`; principal) y "Trabajo" (Av. Javier Prado Este 2465, San Borja; piso 3; `-12.0889, -77.0018`). Devuelve cuántas agregó.
  - `Future<bool> seedDevStoreLocation(Session session)`: si la tienda no tiene ubicación, `-12.0870, -77.0390` (sobre los datos guardados o, sin fila, sobre `StoreSettingsService.defaults`).

- [ ] **Step 1: Write the failing tests:** `'el cliente de ejemplo tiene Casa y Trabajo, una vez'` y `'la tienda de ejemplo tiene su ubicación, sin pisar otra'`.
- [ ] **Step 2: Run** el test. Expected: FAIL.
- [ ] **Step 3: Implement**, llamarlas desde `bin/seed_dev.dart` (con su línea en la salida) y documentarlas.
- [ ] **Step 4: Run** el test y `dart run bin/seed_dev.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): direcciones y ubicación de ejemplo`.

### Task 5: Las direcciones, la ubicación y los enlaces en la app

**Files:**
- Create: `apps/client/lib/addresses/address.dart`, `address_repository.dart`, `address_providers.dart`; `lib/location/location_repository.dart`, `location_providers.dart`; `lib/common/external_links.dart`
- Modify: `apps/client/pubspec.yaml` (`flutter pub add geolocator url_launcher`), `android/app/src/main/AndroidManifest.xml` (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` y la consulta de `https` para abrir enlaces), `test/fakes.dart`
- Test: `test/addresses/address_repository_test.dart`, `test/location/location_repository_test.dart`, `test/common/external_links_test.dart`

**Interfaces:**
- Produces:
  - `enum AddressKind { home, work, other }`; `class CustomerAddress` (`id`, `kind`, `name`, `line`, `details`, `reference`, `latitude`, `longitude`, `isDefault`; `fromJson`, `toBody()`, `String get label`, `bool get hasLocation`).
  - `AddressRepository` (`list()`, `create`, `update`, `makeDefault(String id)`, `delete(String id)`), `HttpAddressRepository(AuthedApi)`, `addressRepositoryProvider`.
  - `myAddressesProvider` (`AsyncNotifierProvider.autoDispose<MyAddressesNotifier, List<CustomerAddress>>`; sin cuenta, `[]`) con `save`, `makeDefault`, `delete`.
  - `typedef GeoPoint = ({double latitude, double longitude})`; `LocationRepository.current() → Future<GeoPoint>`, que falla con `LocationUnavailable(String message)`; `GeolocatorLocationRepository`; `locationRepositoryProvider`.
  - `ExternalLinks.open(Uri) → Future<void>`; `UrlLauncherExternalLinks`; `externalLinksProvider`.
  - Fakes: `FakeAddressRepository` (las reglas de la Task 2), `FakeLocationRepository({GeoPoint? point})` (sin punto, `LocationUnavailable('No pudimos leer tu ubicación: revisa el permiso de ubicación')`) y `FakeExternalLinks` (guarda `opened`).

- [ ] **Step 1: Write the failing tests:** la dirección de ida y vuelta en JSON y su `label`; el repositorio HTTP (rutas, métodos y body); `LocationUnavailable` con el texto de la spec si el permiso se niega (con un `GeolocatorPlatform` falso).
- [ ] **Step 2: Run** `node <run-each2> . test/addresses test/location test/common/external_links_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** Las dependencias, con `flutter pub add geolocator url_launcher` (de pub.dev, aprobadas con la spec).
- [ ] **Step 4: Run** el test y `flutter analyze --no-pub lib test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): las direcciones, la ubicación y los enlaces` (del `pubspec.yaml`, solo las dependencias).

### Task 6: Mis direcciones

**Files:**
- Create: `lib/features/addresses/my_addresses_screen.dart`, `address_form.dart`, `address_tile.dart`
- Modify: `lib/router/routes.dart` (`myAddresses = '/mis-direcciones'`, en `needsAccount`), `lib/router/router.dart`, `lib/features/account/my_account_screen.dart`, `apps/client/README.md`
- Test: `test/features/my_addresses_test.dart`

**Interfaces:**
- Consumes: Task 5.
- Produces: `AddressForm({CustomerAddress? address, required ValueChanged<CustomerAddress> onSaved})` (reusable en el carrito) y `AddressTile(CustomerAddress, {Widget? trailing})`.
- Textos: "Mis direcciones", "Agregar dirección", "Editar", "Borrar", "Marcar como principal", "Principal", "Ubicación guardada", "Sin ubicación", "Usar mi ubicación actual"; los tipos "Casa", "Trabajo", "Otra" (con "Nombre"); "Dirección", "Departamento, piso o interior (opcional)", "Referencia (opcional)".

- [ ] **Step 1: Write the failing tests:**
  - `'lista las direcciones con la principal primero'`;
  - `'agrega una con la ubicación del GPS'`;
  - `'sin permiso de ubicación, lo dice y guarda igual'`;
  - `'edita, marca como principal y borra'` (borrar pide confirmar);
  - `'Otra pide nombre'`;
  - `'en oscuro, a 320 px y con el texto al 130 %'`.
- [ ] **Step 2: Run** `node <run-each2> . test/features/my_addresses_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y la fila de `/mis-direcciones` en el README de la app.
- [ ] **Step 4: Run** el test y `my_account_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): Mis direcciones`.

### Task 7: La dirección en el carrito y en Mis pedidos

**Files:**
- Create: `lib/features/cart/address_picker.dart`, `lib/cart/cart_address_provider.dart`
- Modify: `lib/features/cart/cart_screen.dart` (`_Checkout`), `lib/cart/checkout_provider.dart`, `lib/cart/cart_provider.dart` (`placeOrder(addressId:)`), `lib/orders/order_repository.dart`, `http_order_repository.dart` (`place(addressId:)`), `lib/orders/order.dart` (`deliveryAddressLabel`, `deliveryDetails`, `deliveryReference`, `deliveryLocation`), `lib/features/orders/my_orders_screen.dart`, `test/fakes.dart`
- Test: `test/features/cart_address_test.dart`

**Interfaces:**
- Consumes: Tasks 5 y 6.
- Produces: `cartAddressProvider` (`NotifierProvider<CartAddressNotifier, String?>`, como `cartVoucherProvider`: se olvida al cambiar de cuenta y al pedir). La tarjeta muestra la elegida o, si no, la principal, con "Cambiar" (la lista con "Agregar dirección"); sin direcciones, el `AddressForm` en el carrito. "Confirmar pedido" sin dirección: "Agrega una dirección de entrega". `placeOrder` manda `addressId`. Se van `validateDeliveryAddress` y el prefill de `session.user.address`.

- [ ] **Step 1: Write the failing tests:**
  - `'el carrito elige la principal y la muestra'`;
  - `'Cambiar elige otra'`;
  - `'sin direcciones, el formulario va en el carrito y el pedido la usa'`;
  - `'el pedido manda addressId'`;
  - `'Mis pedidos muestra la dirección con su detalle y su referencia'`;
  - `'en oscuro, a 320 px y con el texto al 130 %'`.
- [ ] **Step 2: Run** `node <run-each2> . test/features/cart_address_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test, `checkout_test.dart`, `cart_screen_test.dart`, `voucher_checkout_test.dart` y `my_orders_test.dart`. Expected: PASS (los que escribían la dirección usan una del fake).
- [ ] **Step 5: Commit** `feat(client): la dirección guardada en el carrito`.

### Task 8: La ubicación de la tienda y "Ver en Maps" en el panel

**Files:**
- Create: `lib/orders/maps_link.dart`, `lib/features/admin/store/store_location_section.dart`
- Modify: `lib/store/store_settings.dart` (`latitude`, `longitude`), `store_repository.dart`, `lib/features/admin/store/admin_store_screen.dart`, `lib/features/admin/orders/admin_orders_screen.dart`, `apps/client/README.md`
- Test: `test/orders/maps_link_test.dart`, `test/admin/admin_store_location_test.dart`, `test/admin/admin_orders_test.dart` (se extiende)

**Interfaces:**
- Produces: `Uri mapsLink({double? storeLatitude, double? storeLongitude, required String address, double? latitude, double? longitude})`: con la tienda, `https://www.google.com/maps/dir/?api=1&origin=<lat>,<lng>&destination=<lat>,<lng o la dirección>`; sin ella, `https://www.google.com/maps/search/?api=1&query=<lat>,<lng o la dirección>`.
- La sección "Ubicación de la tienda" en Tienda: "Usar la ubicación de este dispositivo" y "O pega las coordenadas" (`-12.0853, -77.0346`; mal escritas: "Pega las coordenadas como -12.0853, -77.0346").
- El detalle del pedido del panel: la dirección con su detalle y su referencia, y "Ver en Maps" (abre `mapsLink` con `externalLinksProvider`).

- [ ] **Step 1: Write the failing tests:** `mapsLink` con y sin tienda, con coordenadas y con texto (la dirección codificada); la sección de ubicación (pegar, GPS falso, mal escrita); `'el detalle abre la ruta en Maps'` (con `FakeExternalLinks`).
- [ ] **Step 2: Run** `node <run-each2> . test/orders/maps_link_test.dart test/admin/admin_store_location_test.dart test/admin/admin_orders_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test y `test/admin/admin_store_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): la ubicación de la tienda y Ver en Maps`.

### Task 9: Cierre del PR 1

- [ ] **Step 1: Run** las suites completas del servidor y de la app, con sus análisis. Expected: todo en verde.
- [ ] **Step 2: Capturas temporales** (`test_capturas/`, fuera de git), en claro y oscuro, en el teléfono y en escritorio: Mis direcciones, el formulario, el carrito con la dirección y el detalle del pedido en el panel. Revisarlas.
- [ ] **Step 3: Commit** `docs: las direcciones guardadas` (`docs/ARQUITECTURA_Y_ROADMAP.md`, `docs/DEMO.md`).

---

# PR 2: El envío acordado (`feature/envio-acordado`)

### Task 10: Los modelos del envío y las tarifas de la tienda

**Files:**
- Create: `lib/src/orders/delivery_fee_status.spy.yaml`, `delivery_fee_offer.spy.yaml`
- Modify: `lib/src/orders/order.spy.yaml`, `lib/src/store/store_settings.spy.yaml`, `lib/src/store/store_routes.dart`, `apps/server/README.md`
- Test: `test/integration/delivery_fee_model_test.dart`, `test/integration/store_routes_test.dart` (se extiende)

**Interfaces:**
- Produces:
  - `DeliveryFeeStatus` (`serialized: byName`): `notNeeded`, `toQuote`, `waitingCustomer`, `customerCountered`, `accepted`.
  - `DeliveryFeeOffer` (`table: delivery_fee_offers`): `order` (relación, `onDelete=Cascade`), `fromCustomer: bool`, `amountCents: int`, `comment: String?`, `staffUserId: UuidValue?`, `createdAt`; índice por `orderId, createdAt`.
  - `Order`: `deliveryFeeStatus` (`notNeeded`), `deliveryFeeCents: int` (0), `deliveryFeeEstimateCents: int?`, `deliveryDistanceMeters: int?`, `cancelReason: String?`.
  - `StoreSettings`: `deliveryBaseCents` (0), `deliveryPerKmCents` (0), `deliveryRoadFactorPercent` (130), `deliveryZoneMeters: int?`, `freeDeliveryFromCents: int?`.
  - `PATCH /store`: `deliveryBase` (0 a 100), `deliveryPerKm` (0 a 50), `deliveryRoadFactorPercent` (100 a 300), `deliveryZoneKm` (0.5 a 50, null la quita), `freeDeliveryFrom` (null lo quita). `storeSettingsJson` los devuelve.

- [ ] **Step 1: Write the failing tests:** `'un pedido nuevo no necesita envío'` (los defaults), `'las propuestas se guardan en orden'`; en `store_routes_test.dart`, guardar y leer las tarifas y sus rangos.
- [ ] **Step 2: Run** `dart test test/integration/delivery_fee_model_test.dart test/integration/store_routes_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** (crear la rama `feature/envio-acordado` antes; `generate`, `create-migration --tag envio-acordado`, aplicarla y revisarla).
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): los modelos del envío acordado`.

### Task 11: El estimado en la cotización y el pedido

**Files:**
- Create: `lib/src/orders/delivery_estimate.dart`, `lib/src/orders/delivery_rates.dart`, `lib/src/store/store_delivery_rates.dart`
- Modify: `lib/src/orders/orders_service.dart`, `orders_routes.dart`, `lib/src/rewards/rewards_order_events.dart`, `lib/server.dart`
- Test: `test/unit/orders/delivery_estimate_test.dart`, `test/integration/delivery_estimate_routes_test.dart`

**Interfaces:**
- Produces:
  ```dart
  typedef DeliveryRateCard = ({double? storeLatitude, double? storeLongitude, int baseCents, int perKmCents, int roadFactorPercent, int? zoneMeters, int? freeFromCents});
  typedef DeliveryEstimate = ({int? estimateCents, int? distanceMeters, bool outsideZone});
  DeliveryEstimate estimateDelivery(DeliveryRateCard rates, {double? latitude, double? longitude, required int productsCents});
  int haversineMeters(double lat1, double lon1, double lat2, double lon2);
  abstract interface class DeliveryRates { Future<DeliveryRateCard> current(Session session, {Transaction? transaction}); }
  ```
  `NoDeliveryRates` (sin tarifa ni ubicación) y `StoreDeliveryRates` (en `store/`).
- Reglas del estimado (spec, "El estimado"): distancia = haversine × `roadFactorPercent` / 100, en metros enteros; estimado = base + metros × perKm / 1000, redondeado hacia arriba a 10 céntimos; 0 si `productsCents >= freeFromCents`; `outsideZone` si pasa `zoneMeters`. Sin la ubicación de la tienda o de la dirección, o sin tarifa, `estimateCents` y `distanceMeters` en null.
- `POST /orders/quote` recibe `addressId` (opcional, con cuenta; sin él, la principal) y devuelve `delivery: {estimate, distanceKm, outsideZone}` (null lo que no se sabe; km con un decimal).
- `POST /orders` a domicilio con dirección guardada: `deliveryFeeStatus: toQuote`, `deliveryFeeEstimateCents` y `deliveryDistanceMeters`; con texto o recojo, `notNeeded`.
- `RewardsOrderEvents`: los puntos con `totalCents - deliveryFeeCents`.

- [ ] **Step 1: Write the failing tests:**
  - el estimado: `'base más km, redondeado hacia arriba a 10 céntimos'` (S/ 3.00 + S/ 1.00/km a 2 345 m en línea recta con 130 % → 3 049 m → `610`), `'el mismo punto es la base'`, `'gratis desde el monto exacto'`, `'fuera de la zona'`, `'sin ubicación o sin tarifa, null'`, `haversineMeters` entre dos puntos conocidos de Lima (±5 m);
  - las rutas: `'la cotización trae el estimado de la dirección'`, `'el pedido queda por calcular con su estimado'`, `'con recojo o texto, sin envío'`, `'los puntos no cuentan el envío'`.
- [ ] **Step 2: Run** `dart test test/unit/orders/delivery_estimate_test.dart test/integration/delivery_estimate_routes_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test, `orders_routes_test.dart`, `orders_addresses_test.dart` y `rewards_orders_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el estimado del envío`.

### Task 12: Proponer, aceptar, negociar, cancelar y recoger

**Files:**
- Create: `lib/src/orders/delivery_fee_service.dart`, `delivery_fee_routes.dart`, `delivery_fee_notifier.dart`, `push_delivery_fee_notifier.dart`
- Modify: `lib/src/orders/states/pending_confirmation_state.dart` (`exitProblem`), `orders_service.dart` (cancelar con `cancelReason`; pasar a recojo), `orders_routes.dart` (`cancelReason` en `PATCH /orders/:id/status`; el JSON), `lib/server.dart`, `test/unit/auth/route_permissions_test.dart`, `apps/server/README.md`
- Test: `test/integration/delivery_fee_test.dart`

**Interfaces:**
- Produces:
  - `DeliveryFeeService({required OrdersService orders, DeliveryFeeNotifier notifier, DateTime Function()? now})` con `propose(Session, User by, UuidValue orderId, int amountCents)`, `acceptCounter(Session, User by, UuidValue orderId, UuidValue offerId)`, `accept(Session, User customer, UuidValue orderId, UuidValue offerId)`, `counter(Session, User customer, UuidValue orderId, UuidValue offerId, {required int amountCents, String? comment})`, `reject(Session, User customer, UuidValue orderId, UuidValue offerId, {required RejectThen then})`; `enum RejectThen { cancel, pickup }`; `static const maxCounters = 3`. Todas bloquean la fila del pedido.
  - `DeliveryFeeNotifier` (`proposed(Order, DeliveryFeeOffer)`, `counterAccepted(Order, DeliveryFeeOffer)`), `NoDeliveryFeeNotifier`, `PushDeliveryFeeNotifier` con los textos de la spec.
  - Rutas: del personal (`orders.updateStatus`) `POST /orders/:id/delivery-fee` (`{amount}`, de 0 a 200) y `POST /orders/:id/delivery-fee/accept-counter` (`{offerId}`); del dueño del pedido (con cuenta) `.../accept` (`{offerId}`), `.../counter` (`{offerId, amount, comment}`, comentario hasta 140) y `.../reject` (`{offerId, then}`).
  - `PendingConfirmationState.exitProblem`: a `confirmed` con el envío `toQuote`, `waitingCustomer` o `customerCountered`, "El cliente todavía no aceptó el envío".
  - `PATCH /orders/:id/status` acepta `cancelReason` (de 5 a 200, opcional, solo al cancelar).
  - El JSON del pedido suma `deliveryFeeStatus`, `deliveryFee`, `deliveryFeeEstimate`, `deliveryFeeOffers` (`[{id, fromCustomer, amount, comment, createdAt}]`), `counterOffersLeft` y `cancelReason`; el del personal, `deliveryDistanceKm`.
- Reglas: las de la spec ("El recorrido" y "Errores y casos límite"):
  - Aceptar suma el envío a `totalCents` y deja `deliveryFeeCents`.
  - La contrapropuesta tiene que ser menor: 400 "Propón un monto menor a S/ 6.20".
  - Responder una propuesta que no es la última: 409 "La tienda cambió el costo: revísalo", o "Ya respondiste esta propuesta" si la última es del cliente.
  - En un pedido que no está pendiente: 409 "El pedido ya no espera tu respuesta".
  - Proponer con el envío aceptado: 409 "El envío ya está aceptado"; en un pedido de recojo o `notNeeded`: 409 "Este pedido no lleva envío".
  - Cancelar por rechazo usa la cancelación de `OrdersService` con el motivo "No aceptaste el envío" (devuelve el stock, el vale y los usos de los códigos, y avisa por push).
  - Recoger pasa el pedido a `pickup`, con su código de recojo libre, sin código de entrega ni copia de la dirección y con el envío `notNeeded`.

- [ ] **Step 1: Write the failing tests:**
  - `'proponer pasa a esperar al cliente y avisa por push'`;
  - `'aceptar suma el envío al total'` y `'no se confirma sin el envío aceptado'`;
  - `'negociar: tres veces y después no'`, `'la contrapropuesta tiene que ser menor'`;
  - `'la tienda acepta la contrapropuesta y avisa'`;
  - `'una nueva propuesta reemplaza a la anterior: responder la vieja es 409'`;
  - `'cancelar por rechazo devuelve el stock y el vale'` (Review Focus 3);
  - `'recoger genera el código de recojo y quita el envío'` (Review Focus 2);
  - `'responder un pedido que la tienda ya canceló es 409'` (Review Focus 1);
  - `'un envío aceptado no se cambia'` (Review Focus 4);
  - `'los pedidos de recojo y de texto se confirman como hoy'` (Review Focus 5);
  - `'solo el dueño responde; solo el personal propone'`;
  - `'cancelar con motivo'`;
  - las filas de permisos.
- [ ] **Step 2: Run** `dart test test/integration/delivery_fee_test.dart test/unit/auth/route_permissions_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y las rutas y el recorrido en `apps/server/README.md`.
- [ ] **Step 4: Run** el test, `orders_routes_test.dart`, `rewards_checkout_test.dart`, `order_status_notifier_test.dart` y `dart analyze --fatal-infos lib test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el envío acordado con el cliente`.

### Task 13: La tarifa de ejemplo

**Files:**
- Modify: `lib/src/dev/dev_seed.dart`, `bin/seed_dev.dart`, `test/integration/dev_seed_test.dart`, `apps/server/README.md`

**Interfaces:**
- Produces: `seedDevStoreLocation` (Task 4) suma la tarifa si la tienda no tiene una: S/ 3.00 + S/ 1.00 por km, 130 %, zona de 7 km, gratis desde S/ 100.

- [ ] **Step 1: Write the failing test:** `'la tienda de ejemplo trae su tarifa, sin pisar una que ya está'`.
- [ ] **Step 2: Run** el test. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test y `dart run bin/seed_dev.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): la tarifa de delivery de ejemplo`.

### Task 14: La tarifa en la Tienda del panel

**Files:**
- Create: `lib/features/admin/store/delivery_rates_section.dart`, `lib/store/delivery_estimate.dart`
- Modify: `lib/store/store_settings.dart`, `store_repository.dart`, `lib/features/admin/store/admin_store_screen.dart`, `test/fakes.dart`, `apps/client/README.md`
- Test: `test/admin/admin_store_rates_test.dart`, `test/store/delivery_estimate_test.dart`

**Interfaces:**
- Produces: `StoreSettings` con `deliveryBaseCents`, `deliveryPerKmCents`, `deliveryRoadFactorPercent`, `deliveryZoneKm` (`double?`), `freeDeliveryFromCents`; `int previewDeliveryCents(StoreSettings, double km)` (base + km × por km, redondeado hacia arriba a 10 céntimos).
- La sección "Delivery": "Tarifa base (S/)", "Por km (S/)", "Ajuste por calles (%)", "Zona habitual (km, opcional)", "Gratis desde (S/, opcional)" y la vista previa "A 3 km: S/ 6.90".

- [ ] **Step 1: Write the failing tests:** guardar la sección; los rangos; la vista previa con los valores del formulario; `previewDeliveryCents` con los casos de la Task 11.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_store_rates_test.dart test/store/delivery_estimate_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test, `test/admin/admin_store_test.dart` y `admin_store_location_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): la tarifa de delivery en la Tienda`.

### Task 15: El envío para el cliente: el ticket y Mis pedidos

**Files:**
- Create: `lib/features/orders/delivery_fee_panel.dart` (las acciones del cliente), `lib/features/orders/delivery_fee_history.dart` (el historial, que usa también el panel)
- Modify: `lib/orders/quote.dart` (`delivery`), `order.dart` (`deliveryFeeStatus`, `deliveryFeeCents`, `deliveryFeeEstimateCents`, `deliveryFeeOffers`, `counterOffersLeft`, `cancelReason`, `deliveryDistanceKm`), `order_repository.dart` y `http_order_repository.dart` (`quote(addressId:)`, `acceptDeliveryFee`, `counterDeliveryFee`, `rejectDeliveryFee`), `lib/orders/orders_providers.dart` (las acciones en `MyOrdersNotifier`), `lib/cart/cart_quote_provider.dart`, `lib/features/cart/cart_ticket.dart`, `cart_screen.dart`, `lib/features/orders/my_orders_screen.dart`, `test/fakes.dart`
- Test: `test/features/delivery_fee_customer_test.dart`

**Interfaces:**
- Consumes: Tasks 7, 11 y 12.
- Produces:
  - El ticket, a domicilio: "Envío estimado: S/ 6.20 · lo confirma la tienda" (y el total lo suma como "Total estimado"), "Envío: lo calcula la tienda al recibir tu pedido", y fuera de la zona "Estás fuera de nuestra zona habitual: la tienda te dirá si llega y cuánto cuesta".
  - Mis pedidos, según `deliveryFeeStatus`: "La tienda está calculando tu envío"; "Envío: S/ 6.20 — responde para seguir" con **Aceptar**, **Negociar** (monto y comentario; "Te quedan 2 propuestas"), **Cancelar pedido** y **Recoger en tienda** (estos dos piden confirmar); "Esperando a la tienda" (con Cancelar y Recoger); "Envío: S/ 5.00". El total, mientras no esté aceptado: "S/ 64.56 + envío por confirmar". El motivo de un pedido cancelado.
  - `DeliveryFeeHistory(List<DeliveryFeeOffer>, {required bool forCustomer})`: "Tienda: S/ 6.20 · Tú: S/ 5.00, 'vivo a 5 cuadras'" (en el panel, "Cliente").

- [ ] **Step 1: Write the failing tests:**
  - `'el ticket muestra el estimado; sin ubicación, lo calcula la tienda; fuera de la zona, el aviso'`;
  - `'aceptar el envío'`, `'negociar con monto y comentario'`, `'después de 3, solo aceptar, cancelar o recoger'`;
  - `'cancelar y recoger piden confirmar'`;
  - `'el total dice + envío por confirmar'` y `'el historial con las propuestas'`;
  - `'en oscuro, a 320 px y con el texto al 130 %'`.
- [ ] **Step 2: Run** `node <run-each2> . test/features/delivery_fee_customer_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y el recorrido en el README de la app.
- [ ] **Step 4: Run** el test, `my_orders_test.dart`, `cart_screen_test.dart`, `cart_address_test.dart`, `checkout_test.dart` y `cart_ticket_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el envío para el cliente`.

### Task 16: El envío para el personal

**Files:**
- Modify: `lib/admin/orders/admin_orders_repository.dart` (`proposeDeliveryFee`, `acceptCounter`, `changeStatus(cancelReason:)`), `admin_orders_providers.dart`, `lib/features/admin/orders/admin_orders_screen.dart`, `test/fakes.dart`, `apps/client/README.md`
- Test: `test/admin/admin_delivery_fee_test.dart`

**Interfaces:**
- Consumes: Tasks 8, 12 y 15 (`DeliveryFeeHistory`).
- Produces:
  - En la lista: la etiqueta del envío ("Envío por calcular", "Esperando al cliente hace 25 min", "El cliente propone S/ 5.00", "Envío S/ 6.20").
  - En el detalle: "A 3.2 km · sugerido S/ 6.20" si hay estimado; el campo "Costo del envío (S/)" con "Enviar al cliente"; ante una contrapropuesta, "Aceptar S/ 5.00" y el campo para otra propuesta; el historial; "Confirmar" desactivado con "Falta que el cliente acepte el envío"; "Cancelar" con un "Motivo (opcional)".
  - Sin `orders.updateStatus`, todo para leer.

- [ ] **Step 1: Write the failing tests:**
  - `'propone el envío con la sugerencia'`;
  - `'acepta la contrapropuesta'`;
  - `'la lista muestra en qué va el envío'` (con la hora de la propuesta);
  - `'Confirmar espera al envío aceptado'`;
  - `'cancela con motivo'`;
  - `'sin orders.updateStatus, solo lo ve'`;
  - `'en oscuro y a 320 px'`.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_delivery_fee_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test, `test/admin/admin_orders_test.dart` y `test/admin/admin_pickup_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el envío para el personal`.

### Task 17: Cierre del PR 2

- [ ] **Step 1: Run** las suites completas del servidor y de la app, con sus análisis. Expected: todo en verde.
- [ ] **Step 2: Capturas temporales**, en claro y oscuro, en el teléfono y en escritorio: el ticket con estimado, Mis pedidos esperando la respuesta, el detalle del panel con la sugerencia y la Tienda con la tarifa. Revisarlas.
- [ ] **Step 3: Commit** `docs: el envío acordado` (`docs/ARQUITECTURA_Y_ROADMAP.md`, `docs/DEMO.md`).

# Direcciones guardadas y costo del delivery Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Que el cliente guarde sus direcciones (con su ubicación GPS) y que la tienda cobre el delivery según la distancia, con una fórmula que el administrador edita en el panel.

**Architecture:** Las direcciones son un modelo nuevo del dominio `users`; la configuración del delivery, campos nuevos de `StoreSettings` (dominio `store`). `orders` cobra el envío con una función pura y recibe las direcciones y las tarifas por dos interfaces (`DeliveryAddresses`, `DeliveryRates`) que implementan los otros dominios y se inyectan en `server.dart`, como `VoucherBenefits`. En la app, la ubicación va detrás de un `LocationRepository` (paquete `geolocator`).

**Tech Stack:** Serverpod 4 (Dart), PostgreSQL, Flutter con Riverpod y go_router, `geolocator`.

**Spec:** `docs/superpowers/specs/2026-11-15-direcciones-y-delivery-design.md`

## Global Constraints

- Dos PR encadenados sobre `feature/recompensas-canjes`: el PR 1 en `feature/direcciones` (Tasks 1–8), el PR 2 en `feature/costo-delivery` (Tasks 9–15), cortada de `feature/direcciones`. Una migración por PR (`--tag direcciones`, `--tag costo-delivery`).
- Entidades y campos en inglés; el texto de la app y de los errores en español, con los textos exactos de la spec.
- Montos en céntimos enteros; en el JSON, los montos como texto (`"6.2"`) y en los bodies como número (`6.2`), como el resto de la API.
- Cada dominio de Serverpod en su carpeta; `orders` no importa la lógica de `users` ni de `store`: solo las interfaces de `orders/`.
- Cada ruta nueva con su fila en `test/unit/auth/route_permissions_test.dart`.
- La app: Firebase, HTTP, el GPS y el almacenamiento solo detrás de repositorios con providers; colores desde `context.palette`; rutas en `router/routes.dart`.
- Comandos: el servidor, desde `apps/server/abarrotes_server` con `export PATH=/c/Users/aligh/develop/flutter/bin:$PATH` (`dart test …`, `dart analyze --fatal-infos lib test`, `serverpod generate`, `serverpod create-migration --tag …`, `dart run bin/main.dart --role maintenance --apply-migrations`). La app, desde `apps/client` con `node <run-each2> . <tests>` (el runner que reintenta las caídas de flutter_tester) y `flutter analyze --no-pub lib test`.
- Commits en Conventional Commits, en español, con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. `apps/client/pubspec.yaml` trae la versión 1.0.4+5 sin commitear: no entra en estos commits (salvo la dependencia de la Task 5, que se agrega con `flutter pub add` y se commitea sola, sin la versión).

## Review Focus

1. **La dirección elegida se borra o se edita entre la cotización y el pedido:** el pedido usa la dirección como está al pedir; si ya no existe, 400 "Esa dirección ya no existe" (test en la Task 3).
2. **Dos altas a la vez con 9 direcciones, o dos "marcar principal" a la vez:** nunca 11 ni dos principales. El servicio bloquea la fila del usuario antes de contar o de mover la marca (test de carrera en la Task 2).
3. **Distancias en los bordes:** la tienda y el cliente en el mismo punto (0 km: la tarifa base), justo en el límite (se entrega), un metro más (no), y "gratis desde" con el monto exacto (gratis) (tests en la Task 10).
4. **Un pedido de recojo que trae `addressId`:** no cobra envío ni copia la dirección (test en la Task 11).
5. **Una app anterior que manda `deliveryAddress` en texto:** sigue pidiendo; en el PR 2 se le cobra la tarifa máxima, estimada (tests en las Tasks 3 y 11).

---

# PR 1: Mis direcciones (`feature/direcciones`)

### Task 1: Los modelos de las direcciones

**Files:**
- Create: `apps/server/abarrotes_server/lib/src/users/customer_address.spy.yaml`, `address_kind.spy.yaml`
- Modify: `lib/src/orders/order.spy.yaml`
- Test: `test/integration/addresses_model_test.dart`

**Interfaces:**
- Produces:
  - `CustomerAddress` (`table: customer_addresses`): `user` (relation, `onDelete=Restrict`), `kind: AddressKind`, `name: String?`, `line: String`, `details: String?`, `reference: String?`, `latitude: double?`, `longitude: double?`, `isDefault: bool` (default false), `createdAt`, `updatedAt` (default now); índice por `userId`.
  - `AddressKind` (`serialized: byName`): `home`, `work`, `other`.
  - `Order`: `deliveryAddressLabel: String?`, `deliveryDetails: String?`, `deliveryReference: String?`, `deliveryLatitude: double?`, `deliveryLongitude: double?`.

- [ ] **Step 1: Write the failing tests:** `'una dirección se guarda con su ubicación'` (inserta una `home` con latitud y longitud y la lee igual) y `'no se borra un usuario con direcciones'` (`DatabaseQueryException` con código `23001`).
- [ ] **Step 2: Run** `dart test test/integration/addresses_model_test.dart`. Expected: FAIL (no compila: `CustomerAddress` no existe).
- [ ] **Step 3: Implement** los `.spy.yaml`, `serverpod generate`, `serverpod create-migration --tag direcciones` y aplicarla; revisar con `psql` la tabla y sus índices.
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): los modelos de las direcciones`.

### Task 2: La libreta de direcciones

**Files:**
- Create: `lib/src/users/address_book_service.dart`, `lib/src/users/addresses_routes.dart`
- Modify: `lib/src/common/input_reader.dart` (`decimal`), `lib/src/users/users_routes.dart` (registrar las rutas), `test/unit/auth/route_permissions_test.dart`, `apps/server/README.md`
- Test: `test/integration/addresses_routes_test.dart`, `test/unit/common/input_reader_test.dart` (se extiende)

**Interfaces:**
- Produces:
  - `double? InputReader.decimal(String field, {required double min, required double max, bool required = true, bool nullable = false})`.
  - `AddressBookService({DateTime Function()? now})` con `list(Session, User)`, `create(Session, User, CustomerAddress)`, `update(Session, User, UuidValue id, CustomerAddress Function(CustomerAddress current) edit)`, `delete(Session, User, UuidValue id)`; el máximo `AddressBookService.maxAddresses = 10`.
  - Rutas (con cuenta): `GET /users/me/addresses`, `POST /users/me/addresses`, `PATCH /users/me/addresses/:id`, `DELETE /users/me/addresses/:id` (204).
  - `Map<String, Object?> customerAddressJson(CustomerAddress)`: `{id, kind, name, line, details, reference, latitude, longitude, isDefault}`.
- Reglas (spec, "Qué guarda cada una"): `name` solo en `other` y obligatorio ahí (hasta 30); `line` hasta 120; `details` hasta 60; `reference` hasta 120; latitud de −90 a 90 y longitud de −180 a 180, las dos juntas o ninguna; `isDefault: true` en un PATCH la marca como principal (`false` es 400); la primera queda principal; borrar la principal pasa la marca a la más nueva; la 11.ª es 409 "Ya tienes 10 direcciones: borra una para agregar otra"; una de otro cliente es 404 "Dirección no encontrada". Cada alta, cambio de principal o borrado bloquea la fila del `User` (`lockMode: forUpdate`) dentro de la transacción.
- La de antes: en `list`, sin direcciones y con `User.address`, crea "Casa" (`home`, principal, sin ubicación) con ese texto y deja `User.address` en null.

- [ ] **Step 1: Write the failing tests:**
  - `'la primera es la principal y la lista la pone primero'`;
  - `'marcar otra como principal desmarca la anterior'`;
  - `'borrar la principal pasa la marca a la más nueva'`;
  - `'la 11.ª es 409'`;
  - `'Otra pide nombre; Casa no lo acepta'` y `'la ubicación va completa y en rango'` (400);
  - `'la de otro cliente es 404'`;
  - `'la dirección del perfil pasa a Casa una sola vez'`;
  - `'dos altas a la vez con 9: una pasa y la otra es 409'` (Review Focus 2; grupo con `RollbackDatabase.disabled` y dos sesiones);
  - `InputReader.decimal`: fuera de rango y no numérico son 400;
  - las filas nuevas en `route_permissions_test.dart` (`'cuenta'`).
- [ ] **Step 2: Run** `dart test test/integration/addresses_routes_test.dart test/unit/common/input_reader_test.dart test/unit/auth/route_permissions_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y documentar las rutas en `apps/server/README.md`.
- [ ] **Step 4: Run** el test y `dart analyze --fatal-infos lib test`. Expected: PASS, sin problemas.
- [ ] **Step 5: Commit** `feat(server): la libreta de direcciones`.

### Task 3: El pedido con la dirección guardada

**Files:**
- Create: `lib/src/orders/delivery_addresses.dart`, `lib/src/users/address_book_delivery.dart`
- Modify: `lib/src/orders/orders_service.dart` (`create` recibe `addressId`), `lib/src/orders/orders_routes.dart`, `lib/server.dart`
- Test: `test/integration/orders_addresses_test.dart`

**Interfaces:**
- Produces, en `orders/delivery_addresses.dart`:
  ```dart
  typedef DeliveryAddress = ({String line, String? details, String? reference, String label, double? latitude, double? longitude});
  abstract interface class DeliveryAddresses {
    /// La dirección [addressId] de [customerId] o, sin id, su principal. Null si no tiene ninguna.
    /// 404 si el id no es suyo o no existe.
    Future<DeliveryAddress?> find(Session session, {required UuidValue customerId, UuidValue? addressId, Transaction? transaction});
  }
  ```
  `NoDeliveryAddresses` (siempre null). `label`: "Casa", "Trabajo" o el `name` de una Otra.
- `AddressBookDelivery implements DeliveryAddresses` en `users/`.
- `POST /orders`: a domicilio, `addressId` (opcional) o, de una app anterior, `deliveryAddress` en texto. Sin ninguno y sin direcciones: 400 "Agrega una dirección de entrega". Un `addressId` que no existe o no es suyo: 400 "Esa dirección ya no existe" (la spec trata la ajena "como no encontrada": el mismo texto, sin decir que existe). El pedido copia `line` en `deliveryAddress`, y `label`, `details`, `reference`, `latitude`, `longitude` en sus campos. Con recojo, `addressId` se ignora.
- `orderJson` suma `deliveryAddressLabel`, `deliveryDetails`, `deliveryReference`.

- [ ] **Step 1: Write the failing tests:**
  - `'pedir con addressId copia la dirección'`;
  - `'sin addressId usa la principal'`;
  - `'editar o borrar la dirección después no cambia el pedido'`;
  - `'una dirección borrada o de otro cliente es 400'` (Review Focus 1);
  - `'sin direcciones ni texto es 400'`;
  - `'una app anterior manda la dirección en texto'` (Review Focus 5);
  - `'con recojo, addressId no se copia'`.
- [ ] **Step 2: Run** `dart test test/integration/orders_addresses_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** La dirección se busca dentro de la transacción del pedido.
- [ ] **Step 4: Run** el test, `orders_routes_test.dart` y `rewards_checkout_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el pedido con la dirección guardada`.

### Task 4: Direcciones de ejemplo

**Files:**
- Modify: `lib/src/dev/dev_seed.dart`, `bin/seed_dev.dart`, `test/integration/dev_seed_test.dart`, `apps/server/README.md`
- Test: `test/integration/dev_seed_test.dart`

**Interfaces:**
- Produces: `Future<int> seedDevAddresses(Session session)` — al cliente de ejemplo (`seed-cliente-demo`), "Casa" (Av. Arequipa 1234, Lince; dpto 402; frente al parque; `-12.0853, -77.0346`; principal) y "Trabajo" (Av. Javier Prado Este 2465, San Borja; piso 3; `-12.0889, -77.0018`), si no tiene direcciones. Devuelve cuántas agregó.

- [ ] **Step 1: Write the failing test:** `'el cliente de ejemplo tiene Casa y Trabajo, una vez'`.
- [ ] **Step 2: Run** el test. Expected: FAIL.
- [ ] **Step 3: Implement**, llamarla desde `bin/seed_dev.dart` (con su línea en la salida) y documentarla en el README.
- [ ] **Step 4: Run** el test y `dart run bin/seed_dev.dart`. Expected: PASS y "Direcciones: …".
- [ ] **Step 5: Commit** `feat(server): direcciones de ejemplo en el seed`.

### Task 5: Las direcciones y la ubicación en la app

**Files:**
- Create: `apps/client/lib/addresses/address.dart`, `address_repository.dart`, `address_providers.dart`; `lib/location/location_repository.dart`, `location_providers.dart`
- Modify: `apps/client/pubspec.yaml` (`flutter pub add geolocator`), `android/app/src/main/AndroidManifest.xml` (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`), `test/fakes.dart`
- Test: `test/addresses/address_repository_test.dart`, `test/location/location_repository_test.dart`

**Interfaces:**
- Produces:
  - `enum AddressKind { home, work, other }` y `class CustomerAddress` (`id`, `kind`, `name`, `line`, `details`, `reference`, `latitude`, `longitude`, `isDefault`; `fromJson`, `toBody()`, `String get label` — "Casa", "Trabajo" o el nombre; `bool get hasLocation`).
  - `AddressRepository` (`list()`, `create(CustomerAddress)`, `update(CustomerAddress)`, `makeDefault(String id)`, `delete(String id)`) y `HttpAddressRepository(AuthedApi)`.
  - `myAddressesProvider` (`AsyncNotifierProvider.autoDispose<MyAddressesNotifier, List<CustomerAddress>>`; sin cuenta, `[]`) con `save`, `makeDefault`, `delete`.
  - `typedef GeoPoint = ({double latitude, double longitude})`; `LocationRepository` con `Future<GeoPoint> current()`, que falla con `LocationUnavailable(String message)`; `GeolocatorLocationRepository`; `locationRepositoryProvider`.
  - Fakes: `FakeAddressRepository` (guarda en memoria con las reglas de la Task 2) y `FakeLocationRepository({GeoPoint? point})` (sin punto, `LocationUnavailable('No pudimos leer tu ubicación: revisa el permiso de ubicación')`).

- [ ] **Step 1: Write the failing tests:** el JSON de ida y vuelta de una dirección; el repositorio HTTP (rutas, métodos y body); `LocationUnavailable` con el texto de la spec cuando el permiso se niega (con un `GeolocatorPlatform` falso).
- [ ] **Step 2: Run** `node <run-each2> . test/addresses test/location`. Expected: FAIL.
- [ ] **Step 3: Implement.** Agregar la dependencia con `flutter pub add geolocator` (descarga de pub.dev, aprobada con la spec).
- [ ] **Step 4: Run** el test y `flutter analyze --no-pub lib test`. Expected: PASS, sin problemas.
- [ ] **Step 5: Commit** `feat(client): las direcciones y la ubicación` (solo la línea de `geolocator` del `pubspec.yaml`, no la versión).

### Task 6: Mis direcciones

**Files:**
- Create: `lib/features/addresses/my_addresses_screen.dart`, `address_form.dart`, `address_tile.dart`
- Modify: `lib/router/routes.dart` (`myAddresses = '/mis-direcciones'`, en `needsAccount`), `lib/router/router.dart`, `lib/features/account/my_account_screen.dart` (la entrada "Mis direcciones"), `apps/client/README.md`
- Test: `test/features/my_addresses_test.dart`

**Interfaces:**
- Consumes: Task 5.
- Produces: `AddressForm({CustomerAddress? address, required ValueChanged<CustomerAddress> onSaved})`, reusable en el carrito; `AddressTile(CustomerAddress, {Widget? trailing})`.
- Textos: "Mis direcciones", "Agregar dirección", "Editar", "Borrar", "Marcar como principal", "Principal", "Ubicación guardada", "Sin ubicación: se cobra la tarifa máxima", "Usar mi ubicación actual"; los tipos "Casa", "Trabajo", "Otra" (con el campo "Nombre"); los campos "Dirección", "Departamento, piso o interior (opcional)", "Referencia (opcional)".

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

### Task 7: La dirección en el carrito y en el pedido

**Files:**
- Create: `lib/features/cart/address_picker.dart`, `lib/cart/cart_address_provider.dart`
- Modify: `lib/features/cart/cart_screen.dart` (`_Checkout`: la tarjeta en lugar del campo), `lib/cart/checkout_provider.dart`, `lib/cart/cart_provider.dart` (`placeOrder(addressId:)`), `lib/orders/order_repository.dart`, `http_order_repository.dart` (`place(addressId:)`), `lib/orders/order.dart` (`deliveryAddressLabel`, `deliveryDetails`, `deliveryReference`), `lib/features/orders/` (el detalle en Mis pedidos), `lib/features/admin/orders/admin_orders_screen.dart` (el detalle para el personal), `test/fakes.dart`
- Test: `test/features/cart_address_test.dart`

**Interfaces:**
- Consumes: Tasks 5 y 6.
- Produces:
  - `cartAddressProvider` (`NotifierProvider<CartAddressNotifier, String?>`, como `cartVoucherProvider`: se olvida al cambiar de cuenta); la tarjeta muestra la elegida o, si no, la principal.
  - En el carrito, con "Entrega a domicilio": la tarjeta ("Casa · Av. Arequipa 123, dpto 402") con "Cambiar", que abre la lista con "Agregar dirección" (el `AddressForm`); sin direcciones, el formulario en el carrito mismo. "Confirmar pedido" sin dirección: "Agrega una dirección de entrega".
  - `placeOrder` manda `addressId` (no `deliveryAddress`).
- Quita `validateDeliveryAddress` y el prefill de `session.user.address`.

- [ ] **Step 1: Write the failing tests:**
  - `'el carrito elige la principal y la muestra'`;
  - `'Cambiar elige otra'`;
  - `'sin direcciones, el formulario va en el carrito y el pedido la usa'`;
  - `'el pedido manda addressId'`;
  - `'el detalle del pedido muestra la dirección con su detalle y su referencia'` (Mis pedidos y el panel);
  - `'en oscuro, a 320 px y con el texto al 130 %'`.
- [ ] **Step 2: Run** `node <run-each2> . test/features/cart_address_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test, `checkout_test.dart`, `cart_screen_test.dart`, `voucher_checkout_test.dart`, `my_orders_test.dart` y `test/admin/admin_orders_test.dart`. Expected: PASS (los tests que escribían la dirección usan ahora una dirección del fake).
- [ ] **Step 5: Commit** `feat(client): la dirección guardada en el carrito y el pedido`.

### Task 8: Cierre del PR 1

- [ ] **Step 1: Run** las suites completas del servidor y de la app, con sus análisis. Expected: todo en verde.
- [ ] **Step 2: Capturas temporales** (`test_capturas/`, fuera de git), en claro y oscuro, en el teléfono y en escritorio: Mis direcciones, el formulario y el carrito con la dirección. Revisarlas.
- [ ] **Step 3: Commit** `docs: las direcciones guardadas` (`docs/ARQUITECTURA_Y_ROADMAP.md`, `docs/DEMO.md`).

---

# PR 2: El costo del delivery (`feature/costo-delivery`)

### Task 9: La configuración del delivery

**Files:**
- Modify: `lib/src/store/store_settings.spy.yaml`, `lib/src/orders/order.spy.yaml`, `lib/src/store/store_routes.dart`, `apps/server/README.md`
- Test: `test/integration/store_delivery_test.dart`

**Interfaces:**
- Produces:
  - `StoreSettings`: `latitude: double?`, `longitude: double?`, `deliveryBaseCents: int` (0), `deliveryPerKmCents: int` (0), `deliveryMaxMeters: int?`, `deliveryRoadFactorPercent: int` (130), `freeDeliveryFromCents: int?`.
  - `Order`: `deliveryFeeCents: int` (0), `deliveryDistanceMeters: int?`.
  - `PATCH /store` acepta `latitude`, `longitude` (juntas), `deliveryBase` (de 0 a 100), `deliveryPerKm` (de 0 a 50), `deliveryMaxKm` (de 0.5 a 50, un decimal; se guarda en metros), `deliveryRoadFactorPercent` (de 100 a 300), `freeDeliveryFrom` (null lo quita); precio por km sin km máximos es 400 "Pon hasta cuántos km llevan". `storeSettingsJson` los devuelve (montos en texto).
- Migración `--tag costo-delivery` (la rama `feature/costo-delivery` se corta aquí de `feature/direcciones`).

- [ ] **Step 1: Write the failing tests:** guardar y leer la configuración; los rangos; latitud sin longitud; precio por km sin máximo; `null` quita "gratis desde".
- [ ] **Step 2: Run** `dart test test/integration/store_delivery_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** (con `generate`, la migración aplicada y revisada).
- [ ] **Step 4: Run** el test y `store_routes_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): la configuración del delivery`.

### Task 10: El cálculo del envío

**Files:**
- Create: `lib/src/orders/delivery_fee.dart`
- Test: `test/unit/orders/delivery_fee_test.dart`

**Interfaces:**
- Produces:
  ```dart
  typedef DeliveryRateCard = ({double? storeLatitude, double? storeLongitude, int baseCents, int perKmCents, int? maxMeters, int roadFactorPercent, int? freeFromCents});
  typedef DeliveryQuote = ({int feeCents, int? distanceMeters, bool estimated, bool free, bool outOfRange, int? missingForFreeCents});
  DeliveryQuote deliveryFee(DeliveryRateCard rates, {double? latitude, double? longitude, required int productsCents});
  int haversineMeters(double lat1, double lon1, double lat2, double lon2);
  ```
- Reglas (spec, "El cálculo"): distancia = haversine × `roadFactorPercent` / 100, en metros enteros; tarifa = base + metros × perKm / 1000, redondeada hacia arriba a 10 céntimos; sin ubicación del cliente, la del límite (`estimated: true`); sin ubicación de la tienda, solo la base y sin límite; sin base ni por km, 0 y sin límite; `outOfRange` si la distancia pasa el límite; gratis si `productsCents >= freeFromCents`; `missingForFreeCents` si hay "gratis desde" y no llega.

- [ ] **Step 1: Write the failing tests:**
  - `'base más km, redondeado hacia arriba a 10 céntimos'` (S/ 3.00 + S/ 1.00/km a 2 345 m de línea recta con 130 % → 3 049 m → S/ 6.049 → `610`);
  - `'el mismo punto cobra la base'`, `'justo en el límite se entrega; un metro más, no'` (Review Focus 3);
  - `'sin ubicación, la del límite, estimada'`;
  - `'sin la ubicación de la tienda, solo la base'`, `'sin configurar, 0'`;
  - `'gratis desde el monto exacto'` y `'cuánto falta'`;
  - `haversineMeters` entre dos puntos conocidos de Lima (±5 m).
- [ ] **Step 2: Run** `dart test test/unit/orders/delivery_fee_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el cálculo del envío`.

### Task 11: El envío en la cotización y en el pedido

**Files:**
- Create: `lib/src/orders/delivery_rates.dart`, `lib/src/store/store_delivery_rates.dart`
- Modify: `lib/src/orders/orders_service.dart`, `orders_routes.dart`, `lib/src/rewards/rewards_order_events.dart` (los puntos sin el envío), `lib/server.dart`, `test/integration/orders_routes_test.dart` (la forma exacta del JSON), `apps/server/README.md`
- Test: `test/integration/delivery_checkout_test.dart`

**Interfaces:**
- Consumes: Tasks 3, 9 y 10.
- Produces:
  - `abstract interface class DeliveryRates { Future<DeliveryRateCard> current(Session session, {Transaction? transaction}); }`, `NoDeliveryRates` (sin configurar), `StoreDeliveryRates` en `store/`.
  - `POST /orders/quote` recibe `fulfillmentType` y `addressId`; a domicilio, `total` suma el envío y la respuesta trae `delivery: {fee, distanceKm, estimated, free, missingForFree, outOfRange, maxKm}` (montos en texto; km con un decimal). Sin cuenta o sin dirección, el envío es el del límite, estimado.
  - `POST /orders` recibe `shownDeliveryFee`; a domicilio guarda `deliveryFeeCents` (en `totalCents`) y `deliveryDistanceMeters`; fuera de zona, 400 "Quedas a 9.2 km: llevamos hasta 7 km. Puedes recoger en tienda." (con los km de verdad); si el envío no coincide con `shownDeliveryFee`, el aviso "El envío cambió: se cobró S/ 6.10 (mostraba S/ 5.60).". Con recojo, sin envío.
  - "Gratis desde" se mide sobre el total de los productos después de promociones y vale.
  - `RewardsOrderEvents` calcula los puntos con `totalCents - deliveryFeeCents` (y la cotización estima igual).
  - `orderJson` suma `deliveryFee`; `adminOrderJson`, además, `deliveryLocation` (`{latitude, longitude}` o null) y `deliveryDistanceKm`.

- [ ] **Step 1: Write the failing tests:**
  - `'la cotización a domicilio suma el envío'` y `'con recojo, sin envío'`;
  - `'el pedido guarda el envío y la distancia'`;
  - `'gratis desde, con el vale ya restado'`;
  - `'fuera de zona es 400'`;
  - `'si el envío cambió, el pedido lo avisa'`;
  - `'una app anterior paga la tarifa máxima'` (Review Focus 5);
  - `'un pedido de recojo con addressId no cobra envío'` (Review Focus 4);
  - `'los puntos no cuentan el envío'`;
  - `'sin configurar, todo como antes'`.
- [ ] **Step 2: Run** `dart test test/integration/delivery_checkout_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** Las tarifas se leen dentro de la transacción del pedido.
- [ ] **Step 4: Run** el test, `orders_routes_test.dart`, `rewards_checkout_test.dart`, `rewards_orders_test.dart` y `promo_codes_pricing_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el envío en la cotización y el pedido`.

### Task 12: La tarifa de ejemplo

**Files:**
- Modify: `lib/src/dev/dev_seed.dart`, `bin/seed_dev.dart`, `test/integration/dev_seed_test.dart`, `apps/server/README.md`

**Interfaces:**
- Produces: `Future<bool> seedDevDeliveryRates(Session session)` (nueva: hoy ninguna función siembra la tienda) — si la tienda no tiene ubicación, guarda `-12.0870, -77.0390`, S/ 3.00 + S/ 1.00 por km, hasta 7 km, 130 % y gratis desde S/ 100 (sobre los datos guardados o, sin fila, sobre `StoreSettingsService.defaults`). Devuelve si la guardó.

- [ ] **Step 1: Write the failing test:** `'la tienda de ejemplo trae su tarifa de delivery, sin pisar una que ya está'`.
- [ ] **Step 2: Run** el test. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test y `dart run bin/seed_dev.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): la tarifa de delivery de ejemplo`.

### Task 13: El delivery en la Tienda del panel

**Files:**
- Create: `lib/features/admin/store/delivery_settings_section.dart`, `lib/store/delivery_fee_preview.dart`
- Modify: `lib/store/store_settings.dart`, `store_repository.dart`, `lib/features/admin/store/admin_store_screen.dart`, `test/fakes.dart`, `apps/client/README.md`
- Test: `test/admin/admin_store_delivery_test.dart`, `test/store/delivery_fee_preview_test.dart`

**Interfaces:**
- Consumes: `locationRepositoryProvider` (Task 5).
- Produces: `StoreSettings` con `latitude`, `longitude`, `deliveryBaseCents`, `deliveryPerKmCents`, `deliveryMaxKm` (`double?`), `deliveryRoadFactorPercent`, `freeDeliveryFromCents`; `int previewDeliveryFeeCents(StoreSettings, double km)` (la fórmula de la Task 10 sin la distancia: base + km × por km, redondeada hacia arriba a 10 céntimos).
- La sección "Delivery": "Ubicación de la tienda" con "Usar la ubicación de este dispositivo" y el campo "O pega las coordenadas" (`-12.0853, -77.0346`); "Tarifa base (S/)", "Por km (S/)", "Hasta cuántos km llevan", "Ajuste por calles (%)", "Gratis desde (S/, opcional)"; la vista previa "A 3 km: S/ 6.90 · en el límite (7 km): S/ 12.10".

- [ ] **Step 1: Write the failing tests:** guardar la sección; pegar coordenadas (y unas mal escritas: "Pega las coordenadas como -12.0853, -77.0346"); la ubicación del dispositivo con el GPS falso; la vista previa con los valores del formulario; precio por km sin km máximos; `previewDeliveryFeeCents` con los mismos casos de la Task 10.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_store_delivery_test.dart test/store/delivery_fee_preview_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test y `test/admin/admin_store_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el delivery en la Tienda del panel`.

### Task 14: El envío en el carrito y en el pedido

**Files:**
- Modify: `lib/orders/quote.dart` (`delivery`), `order.dart` (`deliveryFeeCents`, `deliveryDistanceKm`, `deliveryLocation`), `order_repository.dart`, `http_order_repository.dart` (`quote(fulfillmentType:, addressId:)`, `place(shownDeliveryFeeCents:)`), `lib/cart/cart_quote_provider.dart`, `checkout_provider.dart`, `lib/features/cart/cart_ticket.dart`, `cart_screen.dart`, `lib/features/orders/` (Mis pedidos), `lib/features/admin/orders/admin_orders_screen.dart`, `test/fakes.dart`, `apps/client/README.md`
- Test: `test/features/delivery_fee_test.dart`

**Interfaces:**
- Consumes: Tasks 7 y 11.
- Produces:
  - La cotización del carrito pide siempre `fulfillmentType: delivery` con la dirección de la tarjeta (`cartAddressProvider` o, si no hay, la principal, que elige el servidor); el ticket suma el envío solo con "Entrega a domicilio" elegida. Así la cotización no depende del estado del checkout.
  - El ticket: "Envío: S/ 6.20", "Envío gratis", o "Envío: S/ 12.10" con la nota "Es la tarifa máxima: guarda la ubicación de tu dirección para pagar según la distancia"; "Te faltan S/ 12.40 para el envío gratis".
  - Fuera de zona: el aviso de la cotización y "Confirmar pedido" desactivado a domicilio, con "Puedes recoger en tienda".
  - El pedido manda `shownDeliveryFee` (lo que mostraba el ticket).
  - Mis pedidos: "Envío S/ 6.20" en el detalle. El panel: el envío y "A 3.2 km · -12.0853, -77.0346" (seleccionable).

- [ ] **Step 1: Write the failing tests:**
  - `'a domicilio, el ticket suma el envío; con recojo, no'`;
  - `'envío gratis y cuánto falta'`;
  - `'sin ubicación, la tarifa máxima con su nota'`;
  - `'fuera de zona no deja pedir a domicilio'`;
  - `'el pedido manda shownDeliveryFee'`;
  - `'el envío en Mis pedidos y en el panel, con la ubicación para el repartidor'`;
  - `'en oscuro, a 320 px y con el texto al 130 %'`.
- [ ] **Step 2: Run** `node <run-each2> . test/features/delivery_fee_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test, `cart_screen_test.dart`, `checkout_test.dart`, `cart_ticket_test.dart`, `voucher_checkout_test.dart`, `cart_address_test.dart` y `test/admin/admin_orders_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el envío en el carrito y el pedido`.

### Task 15: Cierre del PR 2

- [ ] **Step 1: Run** las suites completas del servidor y de la app, con sus análisis. Expected: todo en verde.
- [ ] **Step 2: Capturas temporales**, en claro y oscuro, en el teléfono y en escritorio: el carrito con envío (normal, gratis, estimado y fuera de zona) y la Tienda del panel con su vista previa. Revisarlas.
- [ ] **Step 3: Commit** `docs: el costo del delivery` (`docs/ARQUITECTURA_Y_ROADMAP.md`, `docs/DEMO.md`).

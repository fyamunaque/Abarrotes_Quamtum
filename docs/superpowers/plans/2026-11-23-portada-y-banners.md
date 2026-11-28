# La portada nueva y los banners — plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Banners con imagen que se suben desde el panel y una portada con el formato de Makro (carrusel arriba, categorías en círculos y estantes automáticos) con nuestra marca.

**Architecture:** Un dominio nuevo `banners` en Serverpod (modelo, imágenes con `common/photos.dart`, rutas del panel con `promotions.manage` y una pública), un aviso opcional en `StoreSettings`, y en Flutter la pestaña Banners del panel y una portada nueva que arma sus estantes con las rutas del catálogo que ya existen. Dos PRs: los banners primero, la portada después.

**Tech Stack:** Serverpod 4 (Dart), PostgreSQL, Flutter con Riverpod y go_router.

**Spec:** `docs/superpowers/specs/2026-11-23-portada-y-banners-design.md`

## Global Constraints

- Ramas: PR 1 en `feature/portada-banners` (ya creada, sale de `feature/envio-acordado`); PR 2 en `feature/portada-nueva`, cortada de la anterior al empezar la Task 10. Sin push ni PR hasta que la persona lo pida.
- Commits: Conventional Commits en español, terminados en `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Servidor: un dominio por carpeta; ningún dominio importa la lógica de otro (`common`, `auth` y `push` son compartidos). Cada ruta con `guards.require(Permission.x, …)` y su fila en `test/unit/auth/route_permissions_test.dart`. Montos en céntimos; días de la tienda (`AAAA-MM-DD`, hora de Lima) como en las promociones: se guardan como instantes, `startDate` = 00:00 del primer día y `endDate` = 00:00 del día siguiente al último (límite exclusivo).
- Los banners los maneja `promotions.manage`; el aviso, `store.manage` (Tienda). No hay permiso nuevo.
- Imágenes: escritorio en marco **4:1**, recomendado **1920 × 480 px**, se guarda hasta 1920 px; teléfono en marco **4:3**, recomendado **1080 × 810 px**, se guarda hasta 1080 px. Se muestran completas (`BoxFit.contain`) sobre el color de fondo; sin imagen de teléfono, el teléfono usa la de escritorio en 4:1.
- Destinos (`StoreLinkType`): `category`, `product`, `promotions`, `search`, `catalog`. En la app, siempre por `Routes` (`catalogOf`, `product`, `promotions`, `catalog`); las pantallas no arman rutas a mano.
- Textos de la UI en español; colores y tipografía solo desde `lib/theme/` (la barra roja de los estantes usa `brandFill`, el texto `onBrand`; el aviso usa `ink` de fondo).
- El carrusel avanza solo cada **6 s**; se detiene con el puntero encima o el dedo tocándolo; con "reducir el movimiento" no avanza solo; con un solo banner, sin flechas ni puntitos.
- Cada estante muestra hasta **12** productos; vacío o con error, no ocupa lugar.
- Comandos: servidor desde `apps/server/abarrotes_server` con `export PATH=/c/Users/aligh/develop/flutter/bin:$PATH`; app desde `apps/client` con `<run-each2>` (el runner del scratchpad que reintenta las caídas de flutter_tester) y `flutter analyze --no-pub lib test`.

## Review Focus

1. **Un banner que apunta a un producto que se dio de baja** (o a una categoría borrada): no sale en `GET /banners/active` y el panel lo marca "Su destino ya no existe" (test en la Task 3).
2. **Quitar la imagen de escritorio de un banner activo:** queda apagado y deja de salir en la tienda; volver a subirla no lo prende solo (test en la Task 3).
3. **El día "Hasta" es incluido:** un banner hasta el 30 de noviembre sale el 30 a las 23:59 de Lima y no el 1 de diciembre a las 00:00 (test en la Task 2).
4. **Una imagen que no carga en la tienda:** el marco queda con el color de fondo y el carrusel sigue avanzando y respondiendo a las flechas (test en la Task 10).
5. **Reordenar con ids de otro lugar, repetidos o incompletos:** 400 y las posiciones no cambian (test en la Task 2).

---

# PR 1: Los banners y el aviso (`feature/portada-banners`)

### Task 1: Los modelos

**Files:**
- Create: `apps/server/abarrotes_server/lib/src/common/store_link_type.spy.yaml`, `lib/src/banners/banner_placement.spy.yaml`, `lib/src/banners/store_banner.spy.yaml`
- Modify: `lib/src/store/store_settings.spy.yaml`
- Test: `test/integration/banners_model_test.dart`

**Interfaces:**
- Produces:
  - `enum StoreLinkType` (`serialized: byName`): `category`, `product`, `promotions`, `search`, `catalog`.
  - `enum BannerPlacement` (`serialized: byName`): `carousel`, `middle`.
  - `StoreBanner` (`table: banners`): `name: String`, `placement: BannerPlacement`, `desktopImageUrl: String?`, `phoneImageUrl: String?`, `targetType: StoreLinkType`, `targetId: UuidValue?`, `targetSearch: String?`, `startDate: DateTime?`, `endDate: DateTime?`, `active: bool` (default `false`), `position: int` (default `0`), `createdAt`, `updatedAt` (default now), `updatedByUserId: UuidValue?`; índice `banners_placement_position_idx` (`placement, position`).
  - `StoreSettings` suma `noticeText: String?`, `noticeTargetType: StoreLinkType?`, `noticeTargetId: UuidValue?`, `noticeTargetSearch: String?`.

- [ ] **Step 1: Write the failing test** `banners_model_test.dart`:
  - `'un banner nuevo está apagado y primero en su lugar'`: `insertRow` con `name`, `placement: carousel`, `targetType: promotions` → leído: `active == false`, `position == 0`, imágenes y fechas null.
  - `'la tienda arranca sin aviso'`: `StoreSettings(name: 'Tienda', address: 'Av. 1')` → los cuatro campos del aviso null.
- [ ] **Step 2: Run** `dart test test/integration/banners_model_test.dart`. Expected: FAIL (no compila: `StoreBanner` no existe).
- [ ] **Step 3: Implement** los `.spy.yaml`, `serverpod generate`, `serverpod create-migration --tag portada-banners`, aplicarla en development (`dart run bin/main.dart --role maintenance --apply-migrations`) y revisar el SQL (aditivo; los pedidos y la tienda no cambian).
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): los modelos de los banners y el aviso`.

### Task 2: Los banners en el panel (crear, editar, ordenar, borrar)

**Files:**
- Create: `lib/src/banners/banner_rules.dart`, `lib/src/banners/store_link_targets.dart`, `lib/src/banners/banners_service.dart`, `lib/src/banners/banners_routes.dart`
- Modify: `lib/server.dart`, `test/unit/auth/route_permissions_test.dart`, `apps/server/README.md`
- Test: `test/integration/banners_routes_test.dart`, `test/unit/banners/banner_rules_test.dart`

**Interfaces:**
- Consumes: Task 1.
- Produces:
  - `enum BannerStatus { scheduled, active, expired, disabled }` y `BannerStatus bannerStatus(StoreBanner banner, DateTime now)` (en `banner_rules.dart`; apagado gana; sin fechas, siempre vigente).
  - `abstract interface class StoreLinkTargets { Future<Set<UuidValue>> existing(Session session, StoreLinkType type, Set<UuidValue> ids); }` — los ids que existen (categorías) o están activos (productos); para otros tipos, vacío. `class NoStoreLinkTargets` (todo existe).
  - `typedef StoreLinkInput = ({StoreLinkType type, UuidValue? id, String? search});` y `StoreLinkInput? readStoreLink(InputReader body, String field, {bool required})` (en `store_link_targets.dart`): `category` y `product` piden `id`; `search`, un texto de 1 a 100; los demás, ni `id` ni `search`. Errores: `"<field>.id es obligatorio para category"`, `"<field>.search es obligatorio para search"`, `"<field>.id no va con promotions"`.
  - `Map<String, Object?> storeLinkJson(StoreLinkType type, UuidValue? id, String? search)` → `{type, id, search}`.
  - `BannersService({StoreLinkTargets targets = const NoStoreLinkTargets(), BannerImages? images, DateTime Function()? now})` con `list`, `create`, `update`, `delete`, `reorder` (las imágenes son de la Task 3).
  - `List<RouteEntry> bannersRoutes(BannersService banners, Guards guards)`; `Map<String, Object?> bannerJson(StoreBanner banner, {required DateTime now, required bool targetMissing})` → `{id, name, placement, desktopImage, phoneImage, target, startDate, endDate, active, position, status, targetMissing}` (`startDate`/`endDate` como días `AAAA-MM-DD` o null).
- Rutas (todas con `promotions.manage`):
  - `GET /banners` → `{data: [...]}`, por `placement` (`carousel` primero) y `position`.
  - `POST /banners` `{name (1–60), placement, target, startDate?, endDate?}` → 201, apagado, al final de su lugar. 400 "Ese destino ya no existe" si el id no existe.
  - `PATCH /banners/:id` `{name?, placement?, target?, startDate?, endDate?, active?}` (null borra una fecha). Cambiar de lugar lo pone al final del nuevo. `active: true` sin imagen de escritorio → 400 "Sube la imagen de escritorio". `endDate` antes de `startDate` → 400 "endDate no puede ser antes de startDate".
  - `DELETE /banners/:id` → 204 (borra sus imágenes con `BannerImages`, Task 3; hasta entonces, sin imágenes que borrar).
  - `POST /banners/reorder` `{placement, ids}` → 200 `{data}` de ese lugar. Los `ids` tienen que ser exactamente los banners de ese lugar, sin repetir; si no, 400 "ids tiene que traer cada banner de ese lugar una vez" y nada cambia. Bloquea las filas de ese lugar (FOR UPDATE).
  - 404 "Banner no encontrado" en los de `:id`.

- [ ] **Step 1: Write the failing tests**
  - `banner_rules_test.dart`: `'apagado gana'`, `'programado antes de su primer día'`, `'el día hasta es incluido'` (`endDate` de un banner "hasta 2026-11-30" → `active` en `2026-12-01T04:59:59Z`, `expired` en `2026-12-01T05:00:00Z`), `'sin fechas, siempre vigente'`.
  - `banners_routes_test.dart`: `'crear un banner: apagado y al final de su lugar'`; `'el destino se valida'` (los tres mensajes de `readStoreLink` y "Ese destino ya no existe" con un `StoreLinkTargets` falso); `'editar: nombre, lugar, destino y fechas'` (cambiar a `middle` lo deja último); `'no se prende sin imagen de escritorio'`; `'las fechas al revés son 400'`; `'ordenar'` (`[c, a, b]` → posiciones 0, 1, 2); `'ordenar con ids de otro lugar, repetidos o incompletos es 400 y no cambia nada'`; `'borrar'` (204, y 404 después); `'el estado de cada uno'` (`scheduled`, `active`, `expired`, `disabled` con el reloj de la prueba); `'solo con promotions.manage'` (401 sin token, 403 la Cajera).
  - `route_permissions_test.dart`: las filas `GET /banners`, `POST /banners`, `PATCH /banners/:id`, `DELETE /banners/:id`, `POST /banners/reorder` → `promotions.manage`.
- [ ] **Step 2: Run** `dart test test/unit/banners/banner_rules_test.dart test/integration/banners_routes_test.dart test/unit/auth/route_permissions_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, registrar `bannersRoutes` en `server.dart` (con `CatalogLinkTargets` de la Task 3 cuando exista; por ahora `NoStoreLinkTargets`) y las rutas en `apps/server/README.md`.
- [ ] **Step 4: Run** el test y `dart analyze --fatal-infos lib test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): los banners en el panel`.

### Task 3: Las imágenes, los destinos y la ruta pública

**Files:**
- Create: `lib/src/banners/banner_images.dart`, `lib/src/products/catalog_link_targets.dart`
- Modify: `lib/src/banners/banners_service.dart`, `banners_routes.dart`, `lib/server.dart`, `test/unit/auth/route_permissions_test.dart`, `apps/server/README.md`
- Test: `test/integration/banners_images_test.dart`, `test/integration/banners_public_test.dart`

**Interfaces:**
- Consumes: Task 2.
- Produces:
  - `enum BannerVariant { desktop, phone }`; `class BannerImages` sobre `Photos(folder: 'banners', …)` con `static const urlPrefix = '/images/banners/'`, `static const maxSideOf = {desktop: 1920, phone: 1080}`, `Uint8List process(Uint8List bytes, BannerVariant variant)`, `store`, `read`, `delete` (como `CategoryImages`).
  - `class CatalogLinkTargets implements StoreLinkTargets` (en `products/`): categorías que existen y productos activos.
  - `BannersService.setImage(Session, UuidValue id, BannerVariant, Uint8List jpeg, {required User by})`, `removeImage(…)` (quitar `desktop` también lo apaga), `active(Session) → List<StoreBanner>` (apagados fuera, fuera de fechas fuera, sin imagen de escritorio fuera, con destino que no existe fuera), y `delete` ahora borra sus imágenes.
  - `bannerJson` recibe `targetMissing` de `StoreLinkTargets` (el panel lo muestra).
- Rutas:
  - `PUT /banners/:id/image/:variant` (cuerpo: la foto, JPEG/PNG/WebP, con `readPhotoBody`) y `DELETE /banners/:id/image/:variant`, con `promotions.manage` → el banner. Variante desconocida → 400 "variant es desktop o phone".
  - `GET /banners/active` (pública) → `{data: [{id, name, placement, desktopImage, phoneImage, target}]}`, por lugar y orden.
  - `GET /images/banners/:bannerId/:file` (pública), como las fotos de categorías (`Cache-Control: public, max-age=31536000, immutable`).

- [ ] **Step 1: Write the failing tests**
  - `banners_images_test.dart`: `'subir la imagen de escritorio y la de teléfono'` (una PNG de 3000 × 750 queda de 1920 de ancho; la de teléfono de 2160 × 1620, de 1080); `'reemplazar borra la anterior'`; `'quitar la de escritorio apaga el banner y volver a subirla no lo prende'` (Review Focus 2); `'un archivo que no es imagen es 400'`; `'la imagen se sirve pública y en caché'`; `'borrar el banner borra sus imágenes'`.
  - `banners_public_test.dart`: `'solo los vigentes, con imagen y en orden'`; `'un banner cuyo producto se dio de baja no sale y el panel lo marca'` (Review Focus 1: `targetMissing: true` en `GET /banners`); `'la categoría borrada, igual'`; `'sin cuenta'` (200 sin token).
  - `route_permissions_test.dart`: `PUT`/`DELETE /banners/:id/image/:variant` → `promotions.manage`; `GET /banners/active` y `GET /images/banners/:bannerId/:file` → `pública`.
- [ ] **Step 2: Run** `dart test test/integration/banners_images_test.dart test/integration/banners_public_test.dart test/unit/auth/route_permissions_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**; en `server.dart`, `BannersService(targets: const CatalogLinkTargets(), images: BannerImages())`; README.
- [ ] **Step 4: Run** el test, `banners_routes_test.dart` y `dart analyze --fatal-infos lib test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): las imágenes de los banners y su ruta pública`.

### Task 4: El aviso en la tienda (servidor)

**Files:**
- Modify: `lib/src/store/store_routes.dart`, `apps/server/README.md`
- Test: `test/integration/store_routes_test.dart` (se extiende)

**Interfaces:**
- Consumes: `readStoreLink`, `storeLinkJson` (Task 2), `StoreLinkTargets` no (el aviso no se filtra: lo escribe quien maneja la tienda).
- Produces: `GET /store` suma `notice: {text, target}` o `null` sin texto; `PATCH /store` acepta `notice` (`{text (1–120), target?}`; `null` lo quita).

- [ ] **Step 1: Write the failing tests:** `'el aviso se guarda y se lee'` (`{text: 'Usa el código VERANO-10…', target: {type: 'promotions'}}` → `notice.target == {type: 'promotions', id: null, search: null}`); `'el aviso sin destino'`; `'null quita el aviso'`; `'el texto va de 1 a 120'`; y los mapas exactos de `GET /store` con `notice: null`.
- [ ] **Step 2: Run** `dart test test/integration/store_routes_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** y README.
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el aviso de arriba de la tienda`.

### Task 5: Los banners en la app (modelo y repositorios)

**Files:**
- Create: `apps/client/lib/banners/store_link.dart`, `lib/banners/store_banner.dart`, `lib/banners/banner_repository.dart`, `lib/banners/banner_providers.dart`, `lib/admin/banners/admin_banner_repository.dart`, `lib/admin/banners/admin_banner_providers.dart`
- Modify: `test/fakes.dart`
- Test: `test/banners/store_link_test.dart`, `test/banners/banner_repository_test.dart`, `test/admin/admin_banner_repository_test.dart`

**Interfaces:**
- Produces:
  - `enum StoreLinkType { category, product, promotions, search, catalog }`; `class StoreLink { type, id, search; fromJson; toJson(); String get route; }` — `category` → `Routes.catalogOf(id)`, `product` → `Routes.product(id)`, `promotions` → `Routes.promotions`, `search` → `Routes.catalogOf(null, search: search)`, `catalog` → `Routes.catalog`.
  - `enum BannerPlacement { carousel, middle }`; `enum BannerStatus { scheduled, active, expired, disabled }`; `enum BannerVariant { desktop, phone }` (el nombre va tal cual en la ruta de la imagen).
  - `class StoreBanner { id, name, placement, desktopImageUrl, phoneImageUrl, target, startDay, endDay, active, position, status, targetMissing; fromJson }` (las URL relativas se completan con la base de la API, como las fotos de productos).
  - `BannerRepository { Future<List<StoreBanner>> active(); }` (`GET /banners/active`); `activeBannersProvider` (`FutureProvider<List<StoreBanner>>`; si falla, lista vacía y sin reintentar).
  - `AdminBannerRepository { list, create, update, delete, reorder(BannerPlacement, List<String> ids), uploadImage(String id, BannerVariant, List<int> bytes, {required String contentType}), removeImage(String id, BannerVariant) }`; `adminBannersProvider` (`AsyncNotifierProvider.autoDispose`) con esos métodos que vuelven a pedir la lista.
  - Fakes: `FakeBannerRepository([List<StoreBanner>])`, `FakeAdminBannerRepository` (en memoria, como el servidor: apagado al crear, al final de su lugar, "Sube la imagen de escritorio").

- [ ] **Step 1: Write the failing tests:** `'cada destino lleva a su ruta'` (los cinco); `'un banner de ida y vuelta'` (JSON del servidor → modelo, con `status` y `targetMissing`); las rutas, métodos y cuerpos de `AdminBannerRepository` (`PUT /banners/b-1/image/desktop` con el `content-type` de la foto); `'si GET /banners/active falla, ninguno'`.
- [ ] **Step 2: Run** `node <run-each2> . test/banners/store_link_test.dart test/banners/banner_repository_test.dart test/admin/admin_banner_repository_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test y `flutter analyze --no-pub lib test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): los banners y sus repositorios`.

### Task 6: La pestaña Banners: la lista

**Files:**
- Create: `lib/features/admin/promotions/admin_banners_screen.dart`, `lib/features/admin/promotions/banner_thumbnail.dart`
- Modify: `lib/features/admin/promotions/promotions_tabs.dart` (tercera pestaña "Banners", `Icons.view_carousel_outlined`), `lib/router/routes.dart` (`adminBanners = '/admin/promociones/banners'`), `lib/router/router.dart`, `apps/client/README.md`
- Test: `test/admin/admin_banners_test.dart`

**Interfaces:**
- Consumes: Task 5.
- Produces: `AdminBannersScreen`; `BannerThumbnail(StoreBanner, {BannerVariant variant})` (la imagen en su marco, o el marco vacío con "Sin imagen").
- La lista: dos grupos, "Carrusel" e "Intermedio" (un grupo vacío dice "Todavía no hay banners aquí."); cada fila con su miniatura, nombre, destino en palabras ("Categoría: Embutidos", "Producto: Jamonada…", "Las promociones", "Búsqueda: queso", "El catálogo"), fechas ("23 – 30 nov", "Desde el 1 dic", "Sin fechas"), estado ("Activo", "Programado", "Terminado", "Apagado"), y "Su destino ya no existe" en rojo si `targetMissing`. Acciones con tooltip: "Subir <nombre>", "Bajar <nombre>", "Editar <nombre>", "Borrar <nombre>" (confirma "¿Borrar <nombre>?" con "Borrar"). "Nuevo banner" abre el formulario (Task 7).

- [ ] **Step 1: Write the failing test** `admin_banners_test.dart`: `'la pestaña Banners en Promociones'`; `'los dos grupos con su estado y su destino'`; `'su destino ya no existe'`; `'subir y bajar cambian el orden'` (`reorder(carousel, [b, a])`); `'borrar pide confirmación'`; `'sin promotions.manage, sin acceso'`; `'en el teléfono, con el texto al 130 %'`.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_banners_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** y el README.
- [ ] **Step 4: Run** el test y `test/admin/admin_promotions_test.dart`, `test/admin/admin_promo_codes_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): la pestaña Banners del panel`.

### Task 7: El formulario de un banner

**Files:**
- Create: `lib/features/admin/promotions/banner_form.dart`, `lib/features/admin/promotions/store_link_field.dart`
- Modify: `admin_banners_screen.dart`
- Test: `test/admin/admin_banner_form_test.dart`

**Interfaces:**
- Consumes: Tasks 5 y 6, `PhotoPicker` (`photoPickerProvider`), `categoriesProvider` y la búsqueda de productos del panel.
- Produces: `showBannerForm(BuildContext, {StoreBanner? banner})`; `StoreLinkField({StoreLink? value, ValueChanged<StoreLink?> onChanged})` (también lo usa el aviso, Task 8): un selector "A dónde lleva" con "Una categoría" (lista), "Un producto" (buscador por nombre o código), "Las promociones", "Una búsqueda" (texto) y "El catálogo".
- El formulario: "Nombre" (obligatorio, hasta 60), "Dónde va" (Carrusel / Intermedio), "A dónde lleva", "Desde" y "Hasta" (opcionales, selector de fecha), "Activo" (desactivado con la nota "Sube la imagen de escritorio para activarlo" mientras no la tiene). Las imágenes: "Imagen de escritorio" y "Imagen de teléfono (opcional)", cada una con su vista previa en su marco (4:1 y 4:3), el tamaño recomendado ("Recomendado: 1920 × 480 px"), "Subir", "Tomar foto" (si `canUseCamera`) y "Quitar". Sin imagen de teléfono, la nota "En el teléfono se verá la de escritorio, más chica". Un banner nuevo se guarda primero y después se suben sus imágenes.

- [ ] **Step 1: Write the failing test** `admin_banner_form_test.dart`: `'crear con destino categoría y subir la imagen de escritorio'` (lo que llegó al fake); `'cada tipo de destino'`; `'no se activa sin imagen de escritorio'`; `'hasta antes de desde es un error'` ("La fecha Hasta no puede ser antes de Desde."); `'quitar la imagen de teléfono'`; `'el nombre es obligatorio'`; `'en el teléfono, con el texto al 130 %'`.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_banner_form_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test y `test/admin/admin_banners_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el formulario de los banners`.

### Task 8: El aviso de arriba en la app

**Files:**
- Create: `lib/features/shared/notice_strip.dart`, `lib/features/admin/store/store_notice_section.dart`
- Modify: `lib/store/store_settings.dart` (`notice`), `lib/store/store_repository.dart`, `lib/features/admin/store/admin_store_screen.dart`, `lib/features/shared/brand.dart` (`PublicScaffold`), `test/fakes.dart`, `apps/client/README.md`
- Test: `test/features/notice_strip_test.dart`, `test/admin/admin_store_notice_test.dart`, `test/store/http_store_repository_test.dart` (se extiende)

**Interfaces:**
- Consumes: `StoreLink` y `StoreLinkField` (Tasks 5 y 7).
- Produces: `StoreSettings.notice` (`({String text, StoreLink? target})?`); `NoticeStrip` (franja de `NoticeStrip.height = 32` px, fondo `ink`, texto blanco centrado en una línea con puntos suspensivos; con destino, toda la franja lleva a su ruta). `PublicScaffold` la pone **arriba de la barra** en la tienda (no en el panel ni en las pantallas sin barra) cuando `storeSettingsProvider` trae aviso.
- En Tienda, la sección "Aviso de arriba": "Texto del aviso (opcional)" (hasta 120) y "A dónde lleva (opcional)"; se guarda con "Guardar cambios"; vacío lo quita.

- [ ] **Step 1: Write the failing tests:** `'el aviso aparece arriba de la barra y lleva a su destino'`; `'sin aviso, no ocupa lugar'`; `'en el panel no aparece'`; `'en Tienda: guardar, sin destino, quitar'`; el cuerpo de `PATCH /store` con `notice`; `'a 320 px, una línea'`.
- [ ] **Step 2: Run** `node <run-each2> . test/features/notice_strip_test.dart test/admin/admin_store_notice_test.dart test/store/http_store_repository_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** y el README.
- [ ] **Step 4: Run** el test, `test/admin/admin_store_test.dart`, `admin_store_location_test.dart`, `admin_store_rates_test.dart` y `test/features/home_screen_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el aviso de arriba`.

### Task 9: Cierre del PR 1

- [ ] **Step 1: Run** las suites completas del servidor y de la app, con sus análisis. Expected: todo en verde.
- [ ] **Step 2: Capturas temporales** (`test_capturas/`, fuera de git), claro y oscuro, teléfono y escritorio: la pestaña Banners con banners de los dos lugares y uno con "Su destino ya no existe", el formulario con las dos imágenes, la sección del aviso en Tienda y la tienda con el aviso. Revisarlas.
- [ ] **Step 3: Commit** `docs: los banners y el aviso` (`docs/ARQUITECTURA_Y_ROADMAP.md`: el dominio `banners` y el aviso; `docs/DEMO.md`: cómo subir un banner).

---

# PR 2: La portada nueva (`feature/portada-nueva`)

### Task 10: El carrusel de banners

**Files:**
- Create: `lib/features/home/banner_carousel.dart`, `lib/features/home/brand_banner.dart`
- Test: `test/features/banner_carousel_test.dart`

**Interfaces:**
- Consumes: `StoreBanner`, `StoreLink.route` (Task 5).
- Produces:
  - `BannerCarousel({required List<StoreBanner> banners, required Widget fallback, bool compact = false})`: marco 4:1 en escritorio; en el teléfono (`compact`) 4:3 con la imagen de teléfono o 4:1 con la de escritorio si no tiene. Avanza cada `BannerCarousel.interval = Duration(seconds: 6)`; se detiene con el puntero encima o mientras el dedo lo toca; con `MediaQuery.disableAnimations` no avanza solo. Escritorio: flechas (tooltips "Banner anterior" / "Banner siguiente") y puntitos; teléfono: se desliza y puntitos. Cada banner es un botón con su nombre (`Semantics(label: name)`) que lleva a `target.route`. Sin banners, muestra `fallback`; con uno, sin flechas, puntitos ni avance. Una imagen que no carga deja el marco con el color de fondo.
  - `BrandBanner()`: el banner de la marca en el mismo marco, con el titular, el horario de `storeSettingsProvider` y "Ver catálogo" (lo que hoy hace `BrandHero` en la portada).
- Rama: antes del Step 1, `git checkout -b feature/portada-nueva` desde `feature/portada-banners`.

- [ ] **Step 1: Write the failing test** `banner_carousel_test.dart`: `'avanza solo cada 6 segundos'`; `'se detiene con el puntero encima'`; `'no avanza con reducir el movimiento'`; `'flechas y puntitos en escritorio'`; `'se desliza en el teléfono'`; `'el teléfono usa su imagen o la de escritorio'`; `'tocar un banner lleva a su destino'`; `'uno solo, sin flechas ni avance'`; `'sin banners, el de la marca'`; `'una imagen que no carga no lo rompe'` (Review Focus 4: la imagen falla, el marco queda y la flecha sigue llevando al siguiente).
- [ ] **Step 2: Run** `node <run-each2> . test/features/banner_carousel_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el carrusel de banners`.

### Task 11: Los estantes y el descuento en la tarjeta

**Files:**
- Create: `lib/features/home/product_shelf.dart`, `lib/features/shared/lazy_reveal.dart`
- Modify: `lib/features/catalog/product_card.dart` (el porcentaje)
- Test: `test/features/product_shelf_test.dart`, `test/features/lazy_reveal_test.dart`, `test/features/product_card_test.dart` (se extiende o se crea)

**Interfaces:**
- Produces:
  - `ProductShelf({required String title, required AsyncValue<List<Product>> products, required String seeAllRoute, String seeAllLabel = 'Ver todo'})`: la barra (`brandFill`, borde redondeado de 8, título en Poppins blanco y "Ver todo ›" en blanco), y debajo hasta 12 `ProductCard` en una fila que se desliza; en escritorio con flechas ("Anteriores" / "Siguientes") y puntitos de página, en el teléfono con el dedo y la siguiente tarjeta asomando. Cargando: 4 tarjetas grises. Vacío o con error: `SizedBox.shrink()`. Tarjeta de 168 px como mínimo.
  - `LazyReveal({required WidgetBuilder builder, double margin = 600, double placeholderHeight = 320})`: muestra un espacio vacío de `placeholderHeight` hasta que su borde de arriba queda a `margin` px o menos de la parte de abajo de la pantalla (escuchando el `Scrollable` más cercano); desde ahí construye `builder` y no vuelve atrás.
  - `ProductCard` suma la etiqueta "-N%" (arriba a la izquierda, sobre la foto) cuando `promoPriceCents < priceCents`, con `N = ((priceCents - promoPriceCents) * 100 / priceCents).round()` y `N >= 1`.

- [ ] **Step 1: Write the failing tests:** `'el estante: título, ver todo y sus tarjetas'`; `'hasta 12'`; `'vacío o con error no ocupa lugar'`; `'cargando, tarjetas grises'`; `'las flechas pasan de página'`; `'en el teléfono se desliza'`; `'LazyReveal construye al acercarse y no antes'`; `'-16% en la tarjeta'` (`priceCents: 263, promoPriceCents: 220`); `'sin promoción, sin porcentaje'`; dark, 320 px y 130 %.
- [ ] **Step 2: Run** `node <run-each2> . test/features/product_shelf_test.dart test/features/lazy_reveal_test.dart test/features/product_card_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test y `test/features/catalog_screen_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): los estantes de productos y el descuento en la tarjeta`.

### Task 12: Las categorías en círculos y sus estantes

**Files:**
- Create: `lib/features/home/category_circles.dart`, `lib/catalog/category_shelf_provider.dart`
- Test: `test/features/category_circles_test.dart`, `test/catalog/category_shelf_provider_test.dart`

**Interfaces:**
- Consumes: `categoriesProvider`, `catalogRepositoryProvider.products(categoryId:)`.
- Produces:
  - `CategoryCircles()`: "Compra por categorías" con "Ver todas ›" (al catálogo) y un círculo por categoría (foto en `imageUrl` recortada en círculo de 88 px en escritorio y 64 en el teléfono; sin foto, su color de `placeholderPairs` con la inicial), con el nombre debajo (dos líneas como máximo); tocar uno lleva a `Routes.catalogOf(id)`. En escritorio una fila con flechas si no entran; en el teléfono, una fila que se desliza. Mientras cargan o si fallan, no ocupan lugar.
  - `categoryShelfProvider` (`FutureProvider.autoDispose.family<List<Product>, String>`): la primera página de esa categoría, los primeros 12; cambia con el precio VIP (`isVipProvider`).

- [ ] **Step 1: Write the failing tests:** `'un círculo por categoría y lleva a su catálogo'`; `'sin foto, la inicial'`; `'en el teléfono se desliza'`; `'el estante de una categoría trae sus primeros 12'`; `'vuelve a pedir si cambia el VIP'`.
- [ ] **Step 2: Run** `node <run-each2> . test/features/category_circles_test.dart test/catalog/category_shelf_provider_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): las categorías en círculos y sus estantes`.

### Task 13: La portada nueva

**Files:**
- Modify: `lib/features/home/home_screen.dart`, `lib/features/shared/brand.dart` (`PublicScaffold.top`), `apps/client/README.md`
- Delete: `lib/features/home/product_tabs.dart`, `lib/features/home/campaign_band.dart` y sus tests (`test/features/product_tabs_test.dart`, `test/features/campaign_band_test.dart`)
- Test: `test/features/home_screen_test.dart` (se reescribe)

**Interfaces:**
- Consumes: Tasks 10, 11 y 12; `activeBannersProvider` (Task 5); `frequentProductsProvider`, `onSaleProductsProvider`, `suggestedProductsProvider`; `ExclusiveOffers`, `StoreFooter`, `StoreSearchField`.
- Produces: `PublicScaffold({Widget? top})`: `top` va de borde a borde arriba del contenido, por fuera del relleno y del ancho máximo, y se desliza con la página.
- La portada, en este orden: el carrusel (`top`, con `BrandBanner` de `fallback`); en el teléfono, el buscador arriba del carrusel (el saludo "Buenas tardes, Ana" se va); "Compra por categorías"; "Tu reposición habitual" (solo con cuenta; "Ver todo" → catálogo); "Promociones de la semana" ("Ver todas" → `Routes.promotions`); el banner intermedio (los de `middle` en un `BannerCarousel` en el ancho del contenido, con `fallback: SizedBox.shrink()`: sin ninguno, nada); "Lo más pedido" ("Ver catálogo" → `Routes.catalog`); un estante por categoría dentro de `LazyReveal` ("Ver todo" → `Routes.catalogOf(id)`); `ExclusiveOffers`; `StoreFooter`. Deslizar hacia abajo invalida banners, categorías, estantes y ofertas.

- [ ] **Step 1: Write the failing test** `home_screen_test.dart` (reescrito): `'escritorio: carrusel, categorías y estantes en orden'`; `'sin banners, el de la marca'`; `'con cuenta, tu reposición habitual primero'`; `'el banner intermedio entre promociones y lo más pedido'`; `'los estantes de categoría se piden al bajar'` (con el fake del catálogo contando los pedidos); `'teléfono: buscador, carrusel y estantes que se deslizan'`; `'VIP: sus ofertas exclusivas'`; `'deslizar hacia abajo vuelve a pedir'`; dark, 320 px y 130 %.
- [ ] **Step 2: Run** `node <run-each2> . test/features/home_screen_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, borrar lo que se va y el README (la fila de `/`).
- [ ] **Step 4: Run** el test y las suites que montan la portada: `test/features/page_title_test.dart`, `test/theme/dark_screens_test.dart`, `test/router/route_guard_test.dart`, `test/router/router_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): la portada nueva`.

### Task 14: Cierre del PR 2

- [ ] **Step 1: Run** las suites completas del servidor y de la app, con sus análisis. Expected: todo en verde.
- [ ] **Step 2: Capturas temporales**, claro y oscuro, teléfono y escritorio: la portada sin cuenta y con cuenta, con banners (de carrusel e intermedio) y sin banners. Revisarlas contra la maqueta A elegida.
- [ ] **Step 3: Commit** `docs: la portada nueva` (`docs/ARQUITECTURA_Y_ROADMAP.md`: la portada; `docs/DEMO.md`: el recorrido de la portada).

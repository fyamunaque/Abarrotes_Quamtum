# Imágenes de los banners con una URL — plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Que cada imagen de un banner (escritorio y teléfono) también se pueda poner pegando una URL externa, para que el servidor no la guarde ni la sirva.

**Architecture:** `POST /banners` y `PATCH /banners/:id` aceptan `desktopImage` y `phoneImage` opcionales (URL `http(s)`), como `imageUrl` en categorías; subir (`PUT`) y quitar (`DELETE /banners/:id/image/:variant`) no cambian. La app manda las URL con crear y guardar (`imageUrls`), y el formulario suma un campo de URL debajo de cada imagen. La tienda no cambia.

**Tech Stack:** Serverpod 4 (Dart) con PostgreSQL; Flutter con Riverpod.

**Spec:** `docs/superpowers/specs/2026-11-29-banners-con-url-design.md`

## Global Constraints

- Sin migración: `desktopImageUrl` y `phoneImageUrl` ya son `String?`. En `store_banner.spy.yaml` solo cambia el comentario, y después `serverpod generate`.
- URL: `http(s)` con host, hasta 2000 caracteres, sin espacios alrededor; `null` en el body es 400 (quitar sigue siendo `DELETE`).
- Errores del servidor con el texto de `InputReader`: `desktopImage debe ser una URL http(s)`.
- Etiquetas: "O pega la URL de la imagen de escritorio (opcional)" y "O pega la URL de la imagen de teléfono (opcional)". Aviso del interruptor: "Sube la imagen de escritorio o pega su URL para activarlo". Marco que no carga: "No se pudo cargar la imagen".
- Montos y JSON del servidor como siempre; texto de UI en español; colores solo desde `lib/theme/`.
- Commits en español (Conventional Commits), cada uno termina con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Comandos: servidor desde `apps/server/abarrotes_server` con `export PATH=/c/Users/aligh/develop/flutter/bin:$PATH`; app desde `apps/client` con el runner `node /c/Users/aligh/AppData/Local/Temp/claude/b7502ebd88b9922a/1e17fdf1-c78b-4060-8912-0b8d7268eaa3/scratchpad/run-each2.js . <archivos>` (si se cae flutter_tester, correr la prueba sola con el archivo primero y después `--name`).

## Review Focus

1. Una URL pegada con espacios alrededor se guarda sin ellos (Task 3: 'crear con la URL de la imagen de escritorio y activarlo').
2. Editar solo el nombre de un banner con imagen subida no toca su imagen (Task 1: 'una URL en lugar de la imagen subida la borra').
3. Quitar una imagen que es una URL no falla, y sin la de escritorio el banner queda apagado (Task 1: 'una URL de escritorio deja prenderlo en el mismo PATCH').
4. Vaciar la URL de escritorio de un banner activo lo deja apagado (Task 3: 'un banner con URL las muestra y vaciarlas las quita').
5. Un enlace que no es una imagen se nota en el marco: "No se pudo cargar la imagen" (Task 3: 'un enlace que no carga lo dice en el marco').

---

### Task 1: El servidor acepta las URL de las imágenes

**Files:**
- Modify: `apps/server/abarrotes_server/lib/src/common/input_reader.dart` (`url`)
- Modify: `apps/server/abarrotes_server/lib/src/banners/banners_routes.dart` (POST y PATCH `/banners`)
- Modify: `apps/server/abarrotes_server/lib/src/banners/banners_service.dart` (`BannerInput`, `BannerEdit`, `create`, `update`)
- Modify: `apps/server/abarrotes_server/lib/src/banners/store_banner.spy.yaml` (solo el comentario de las imágenes) y lo generado
- Modify: `apps/server/README.md` (filas de `POST` y `PATCH /banners`)
- Test: `apps/server/abarrotes_server/test/unit/common/input_reader_test.dart`, `apps/server/abarrotes_server/test/integration/banners_images_test.dart`

**Interfaces:**
- Produces: `InputReader.url(String field, {required int maxLength, bool required = true, bool nullable = false, String? orPathUnder})`.
- Produces: `BannerInput` y `BannerEdit` suman `String? desktopImageUrl` y `String? phoneImageUrl` (en `BannerEdit`, null = queda como está).
- Produces (HTTP): `POST /banners` y `PATCH /banners/:id` aceptan `desktopImage?` y `phoneImage?` (URL `http(s)`); la respuesta es la de siempre.

- [ ] **Step 1: Write the failing tests**

En `input_reader_test.dart`:

```dart
test('url opcional', () {
  final absent = InputReader.body(<String, Object?>{}, allowed: const {'url'});
  expect(absent.url('url', maxLength: 20, required: false), isNull);
  expect(absent.errors, isEmpty);

  final nulled = InputReader.body({'url': null}, allowed: const {'url'});
  nulled.url('url', maxLength: 20, required: false);
  expect(nulled.errors, ['url no puede ser null']);
});
```

(Usar el accesor de errores que ya usan las otras pruebas del archivo.)

En `banners_images_test.dart`, dentro del grupo, con `const cdn = 'https://cdn.pe/embutidos.jpg';`:

```dart
test('crear con las URL de las imágenes', () async {
  final (status, body) = await client.post('/banners', {
    'name': 'Semana del embutido',
    'placement': 'carousel',
    'target': {'type': 'promotions'},
    'desktopImage': cdn,
    'phoneImage': ' https://cdn.pe/telefono.jpg ',
  }, as: 'uid-admin');
  expect(status, 201);
  expect((body['desktopImage'], body['phoneImage'], body['active']),
      (cdn, 'https://cdn.pe/telefono.jpg', false));
});

test('una URL de escritorio deja prenderlo en el mismo PATCH', () async {
  final id = await create();
  final (status, body) = await client.patch('/banners/$id', {
    'desktopImage': cdn, 'active': true,
  }, as: 'uid-admin');
  expect((status, body['active'], body['status']), (200, true, 'active'));
  final (_, live) = await client.get('/banners/active');
  expect((live['data'] as List).single['desktopImage'], cdn);

  // Quitar una URL: no hay archivo que borrar, y sin escritorio se apaga.
  final (removed, off) = await client.delete('/banners/$id/image/desktop', as: 'uid-admin');
  expect((removed, off['desktopImage'], off['active']), (200, null, false));
});

test('una URL en lugar de la imagen subida la borra', () async {
  final id = await create();
  final (_, uploaded) = await upload(id, 'desktop', desktop);
  final stored = uploaded['desktopImage'] as String;

  // Sin las URL en el body, las imágenes quedan como estaban.
  final (_, renamed) = await client.patch('/banners/$id', {'name': 'Otro'}, as: 'uid-admin');
  expect(renamed['desktopImage'], stored);

  final (status, body) = await client.patch('/banners/$id', {'desktopImage': cdn}, as: 'uid-admin');
  expect((status, body['desktopImage']), (200, cdn));
  expect((await client.getRaw(stored)).statusCode, 404);
});

test('las URL inválidas son 400 y no cambian nada', () async {
  final id = await create();
  Future<Object?> rejected(Map<String, Object?> body) async {
    final (status, json) = await client.patch('/banners/$id', body, as: 'uid-admin');
    expect(status, 400);
    return json['message'];
  }
  expect(await rejected({'desktopImage': 'ftp://cdn.pe/a.jpg'}),
      ['desktopImage debe ser una URL http(s)']);
  expect(await rejected({'desktopImage': '/images/banners/$id/a.jpg'}),
      ['desktopImage debe ser una URL http(s)']);
  expect(await rejected({'phoneImage': 'https://cdn.pe/${'a' * 2000}'}),
      ['phoneImage admite como máximo 2000 caracteres']);
  expect(await rejected({'phoneImage': null}), ['phoneImage no puede ser null']);
  final (_, created) = await client.post('/banners', {
    'name': 'X', 'placement': 'carousel', 'target': {'type': 'promotions'},
    'desktopImage': 'cdn.pe/a.jpg',
  }, as: 'uid-admin');
  expect(created['message'], ['desktopImage debe ser una URL http(s)']);
  final (_, list) = await client.get('/banners', as: 'uid-admin');
  expect([for (final b in list['data'] as List) b['desktopImage']], [null]);
});
```

(Ajustar los helpers a los que ya existen en el archivo y en `TestClient`: `client.get`, `client.delete`; si `delete` no devuelve body, leer el banner con `GET /banners`.)

- [ ] **Step 2: Run to verify they fail**

Run: `dart test test/unit/common/input_reader_test.dart test/integration/banners_images_test.dart`
Expected: FAIL — `url` no tiene `required`; POST y PATCH rechazan `desktopImage` ("no se permite" o similar de `allowed`).

- [ ] **Step 3: Implement**

- `InputReader.url`: el parámetro `required` (por defecto `true`) va a `_read`, como en `text`.
- `banners_routes.dart`: `allowed` de POST y PATCH suma `'desktopImage', 'phoneImage'`; cada uno con `body.url(field, maxLength: 2000, required: false)`, y pasan a `BannerInput`/`BannerEdit`.
- `BannersService.create`: guarda las URL que vienen.
- `BannersService.update`: dentro de la transacción, la URL nueva de cada variante (si viene) reemplaza a la actual; el chequeo de `active` mira la de escritorio ya actualizada. Después del commit, `_images.delete(session, vieja)` por cada variante cuya URL cambió (no hace nada si la vieja era externa).
- `store_banner.spy.yaml`: el comentario dice que cada imagen es una subida (`/images/banners/…`) o una URL externa `http(s)`. Correr `"$LOCALAPPDATA/Pub/Cache/bin/serverpod.bat" generate` y comprobar con `git diff --stat` que lo generado solo cambia comentarios.
- `apps/server/README.md`: en `POST /banners` y `PATCH /banners/:id`, `desktopImage?` y `phoneImage?` (URL `http(s)` hasta 2000; reemplazar una subida la borra; quitar es `DELETE …/image/:variant`).

- [ ] **Step 4: Run to verify they pass, then the whole server**

Run: `dart test test/unit/common/input_reader_test.dart test/integration/banners_images_test.dart`, then `dart test` and `dart analyze --fatal-infos lib test`
Expected: PASS; suite completa en verde; `No issues found!`

- [ ] **Step 5: Commit**

```bash
git add apps/server/README.md apps/server/abarrotes_server/lib apps/server/abarrotes_server/test
git commit -F <mensaje>   # feat(server): las imágenes de un banner también con una URL
```

---

### Task 2: El repositorio de banners de la app manda las URL

**Files:**
- Modify: `apps/client/lib/admin/banners/admin_banner_repository.dart`
- Modify: `apps/client/lib/admin/banners/admin_banner_providers.dart`
- Modify: `apps/client/test/fakes.dart` (`FakeAdminBannerRepository`)
- Test: `apps/client/test/admin/admin_banner_repository_test.dart`

**Interfaces:**
- Consumes: Task 1 HTTP (`desktopImage`, `phoneImage`).
- Produces: `AdminBannerRepository.create(BannerDraft draft, {Map<BannerVariant, String> imageUrls = const {}})` y `update(String id, {required BannerDraft draft, required bool active, Map<BannerVariant, String> imageUrls = const {}})`; el JSON suma `'${variant.name}Image': url` por cada entrada.
- Produces: `AdminBannersNotifier.create(BannerDraft draft, {Map<BannerVariant, String> imageUrls = const {}})` y `save(String id, {required BannerDraft draft, required bool active, Map<BannerVariant, String> imageUrls = const {}})`.
- Produces: `FakeAdminBannerRepository` pone esas URL en `desktopImageUrl`/`phoneImageUrl`, y en `update` el chequeo de `active` mira la de escritorio nueva.

- [ ] **Step 1: Write the failing test**

En `admin_banner_repository_test.dart`:

```dart
test('las URL de las imágenes van en crear y en guardar', () async {
  final repo = repository();
  const draft = (
    name: 'Semana del embutido',
    placement: BannerPlacement.carousel,
    target: StoreLink(StoreLinkType.promotions),
    startDay: null,
    endDay: null,
  );

  await repo.create(draft, imageUrls: {BannerVariant.desktop: 'https://cdn.pe/a.jpg'});
  await repo.update('b-1', draft: draft, active: true,
      imageUrls: {BannerVariant.phone: 'https://cdn.pe/b.jpg'});

  final created = jsonDecode(sent[0].body) as Map;
  expect(created['desktopImage'], 'https://cdn.pe/a.jpg');
  expect(created.containsKey('phoneImage'), isFalse);
  final saved = jsonDecode(sent[1].body) as Map;
  expect(saved['phoneImage'], 'https://cdn.pe/b.jpg');
  expect(saved.containsKey('desktopImage'), isFalse);
});
```

(La prueba que ya existe, 'las rutas, los métodos y los cuerpos', sigue igual: sin `imageUrls` no van las claves.)

- [ ] **Step 2: Run to verify it fails**

Run: `node <runner> . test/admin/admin_banner_repository_test.dart`
Expected: FAIL (no compila: `imageUrls` no existe).

- [ ] **Step 3: Implement** el parámetro en la interfaz, `HttpAdminBannerRepository`, el notifier y el fake.

- [ ] **Step 4: Run to verify it passes**

Run: `node <runner> . test/admin/admin_banner_repository_test.dart test/admin/admin_banners_test.dart test/admin/admin_banner_form_test.dart`
Expected: TOTAL N/N

- [ ] **Step 5: Commit** — `feat(client): el repositorio de banners manda las URL de las imágenes`

---

### Task 3: Pegar la URL en el formulario del banner

**Files:**
- Modify: `apps/client/lib/features/admin/promotions/banner_form.dart` (`_BannerFormState`, `_ImageSlot`)
- Modify: `apps/client/README.md` (fila Banners), `docs/ARQUITECTURA_Y_ROADMAP.md` (panel → banners, línea 92), `docs/DEMO.md` (paso de Banners, si nombra solo subir)
- Test: `apps/client/test/admin/admin_banner_form_test.dart`

**Interfaces:**
- Consumes: Task 2 (`create(draft, imageUrls:)`, `save(id, draft:, active:, imageUrls:)`), `validateImageUrl` (`features/admin/shared/image_url.dart`).

Comportamiento (de la spec): un `TextEditingController` por variante, con la URL guardada si es externa (no empieza con `/images/`), vacío si es una subida. Escribir una URL no vacía quita la imagen elegida de esa variante; elegir una imagen vacía su campo; "Quitar" quita la elegida, vacía el campo y marca la guardada para quitar. La vista previa: la elegida, si no la URL escrita válida, si no la guardada subida (si no se quitó). Hay imagen de escritorio (deja activar) si hay una elegida, una URL válida escrita o la subida guardada sin quitar. Al guardar, por variante: elegida → `uploadImage`; URL escrita distinta de la guardada → va en `imageUrls`; sin imagen y con una guardada → `removeImage`. El `errorBuilder` del marco muestra "No se pudo cargar la imagen" (centrado, con el estilo `muted`).

- [ ] **Step 1: Write the failing tests**

Con `Finder url(String which) => field('O pega la URL de la imagen de $which (opcional)');` y `const cdn = 'https://cdn.pe/embutidos.jpg';`:

```dart
testWidgets('crear con la URL de la imagen de escritorio y activarlo', (tester) async {
  await pumpBanners(tester);
  await openNew(tester);
  await choose(tester, 'A dónde lleva', 'Las promociones');
  await tester.enterText(url('escritorio'), '  $cdn ');
  await tester.pump();
  expect(find.byWidgetPredicate((w) =>
      w is Image && w.image is NetworkImage && (w.image as NetworkImage).url == cdn),
      findsOneWidget);
  await tapAndSettle(tester, find.widgetWithText(SwitchListTile, 'Activo'));
  await save(tester);

  final created = banners.saved.single;
  expect((created.desktopImageUrl, created.active), (cdn, true));
  expect(banners.uploads, isEmpty);
});

testWidgets('pegar una URL reemplaza la imagen elegida y elegir una vacía la URL', (tester) async {
  await pumpBanners(tester);
  await openNew(tester);
  await choose(tester, 'A dónde lleva', 'Las promociones');
  await tapAndSettle(tester, find.byTooltip('Subir la imagen de teléfono'));
  await tester.enterText(url('teléfono'), cdn);
  await tapAndSettle(tester, find.byTooltip('Subir la imagen de escritorio'));
  await tester.enterText(url('escritorio'), cdn);
  await tapAndSettle(tester, find.byTooltip('Subir la imagen de escritorio'));
  expect(tester.widget<TextFormField>(url('escritorio')).controller!.text, isEmpty);
  await save(tester);

  final created = banners.saved.single;
  expect(created.phoneImageUrl, cdn);
  expect(banners.uploads.single, (created.id, BannerVariant.desktop, 'image/png'));
});

testWidgets('un banner con URL las muestra y vaciarlas las quita', (tester) async {
  banners.saved.add(const StoreBanner(
    id: 'b-1', name: 'Con URL', placement: BannerPlacement.carousel,
    target: StoreLink(StoreLinkType.catalog),
    desktopImageUrl: 'https://cdn.pe/a.jpg', phoneImageUrl: 'https://cdn.pe/b.jpg',
    active: true, status: BannerStatus.active,
  ));
  await pumpBanners(tester);
  await tapAndSettle(tester, find.byTooltip('Editar Con URL'));
  expect(tester.widget<TextFormField>(url('escritorio')).controller!.text, 'https://cdn.pe/a.jpg');
  expect(tester.widget<TextFormField>(url('teléfono')).controller!.text, 'https://cdn.pe/b.jpg');

  await tester.enterText(url('escritorio'), '');
  await tester.enterText(url('teléfono'), '');
  await tester.pump();
  expect(find.text('Sube la imagen de escritorio o pega su URL para activarlo'), findsOneWidget);
  await save(tester);

  final saved = banners.saved.single;
  expect((saved.desktopImageUrl, saved.phoneImageUrl, saved.active), (null, null, false));
});

testWidgets('una URL en lugar de la imagen subida', (tester) async {
  banners.saved.add(const StoreBanner(
    id: 'b-1', name: 'Subida', placement: BannerPlacement.carousel,
    target: StoreLink(StoreLinkType.catalog),
    desktopImageUrl: '/images/banners/b-1/a.jpg',
  ));
  await pumpBanners(tester);
  await tapAndSettle(tester, find.byTooltip('Editar Subida'));
  expect(tester.widget<TextFormField>(url('escritorio')).controller!.text, isEmpty);
  await tester.enterText(url('escritorio'), cdn);
  await save(tester);

  expect(banners.saved.single.desktopImageUrl, cdn);
  expect(banners.uploads, isEmpty);
});

testWidgets('una URL sin https no deja guardar y Quitar la borra', (tester) async {
  await pumpBanners(tester);
  await openNew(tester);
  await choose(tester, 'A dónde lleva', 'Las promociones');
  await tester.enterText(url('escritorio'), 'cdn.pe/a.jpg');
  await save(tester);
  expect(find.text('Escribe una dirección que empiece con https://'), findsOneWidget);
  expect(banners.saved, isEmpty);

  await tapAndSettle(tester, find.byTooltip('Quitar la imagen de escritorio'));
  expect(tester.widget<TextFormField>(url('escritorio')).controller!.text, isEmpty);
  await save(tester);
  expect(banners.saved.single.desktopImageUrl, isNull);
});

testWidgets('un enlace que no carga lo dice en el marco', (tester) async {
  await pumpBanners(tester);
  await openNew(tester);
  await tester.enterText(url('escritorio'), 'https://cdn.pe/no-es-imagen');
  // La carga falla fuera del reloj falso de la prueba.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pumpAndSettle();
  expect(find.text('No se pudo cargar la imagen'), findsOneWidget);
});
```

Y en 'no se activa sin imagen de escritorio', el aviso pasa a 'Sube la imagen de escritorio o pega su URL para activarlo'.

Si "Quitar" no se muestra sin imagen (botón desactivado), el último paso de 'una URL sin https…' se cumple igual: con la URL escrita el botón está activo.

- [ ] **Step 2: Run to verify they fail**

Run: `node <runner> . test/admin/admin_banner_form_test.dart`
Expected: FAIL — no existen los campos de URL.

- [ ] **Step 3: Implement** el comportamiento de arriba en `banner_form.dart`: el campo va dentro de `_ImageSlot` (recibe su controller, `onUrlChanged` y si hay URL válida para la vista previa), debajo de los botones, con `validator: validateImageUrl`, `keyboardType: TextInputType.url` y la etiqueta de su variante. La fila Banners del README de la app, la línea 92 de `docs/ARQUITECTURA_Y_ROADMAP.md` y el paso de Banners de `docs/DEMO.md` dicen "subir o pegar su URL".

- [ ] **Step 4: Run to verify they pass, then the panel's banner files, analyze and the full app suite**

Run: `node <runner> . test/admin/admin_banner_form_test.dart test/admin/admin_banners_test.dart test/admin/admin_banner_repository_test.dart`, then `flutter.bat analyze --no-pub lib test tool`, then `node <runner> . test`
Expected: TOTAL N/N en cada uno; `No issues found!`

- [ ] **Step 5: Commit** — `feat(client): pegar la URL de la imagen de un banner` (con los docs)

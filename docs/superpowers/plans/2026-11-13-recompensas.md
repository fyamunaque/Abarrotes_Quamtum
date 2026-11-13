# Módulo de recompensas Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Puntos por compras, hitos, referidos y ajustes del personal, canjeables por vales (descuento,
producto gratis o premio en tienda), configurables desde el panel.

**Architecture:** Un dominio nuevo `rewards` en Serverpod (`lib/src/rewards/`), con su libro de
movimientos y su saldo. Se conecta con pedidos (`OrderEvents`, `VoucherBenefits`), usuarios
(`AccountEvents`) y VIP (`VipStatus`) solo por interfaces que llegan por constructor desde
`server.dart`. En la app: `lib/rewards/` (modelos, repositorio, providers), "Mis recompensas" en la
tienda y la sección "Recompensas" del panel.

**Tech Stack:** Serverpod 4 (Dart), PostgreSQL, Flutter con Riverpod 3 y go_router 18.

**Spec:** `docs/superpowers/specs/2026-11-13-recompensas-design.md`

## Global Constraints

- **Ramas:** PR 1, `feature/recompensas-puntos` (ya creada, sobre `feature/ajustes-carrito-y-categorias`).
  PR 2, `feature/recompensas-canjes`, sobre `feature/recompensas-puntos`; se crea en la Task 13. Sin push
  ni PR hasta que se pidan. `AGENTS.md`, en la raíz, no se toca ni se comitea.
- **Un dominio por carpeta:** `lib/src/rewards/` con sus `.spy.yaml`, su servicio y sus rutas. Ningún
  dominio importa la lógica de otro. Una interfaz vive en el dominio que la usa (`orders/`, `users/`,
  `rewards/`) y la implementa el otro, como `CodeBenefits` hoy.
- **`lib/src/generated/` y `abarrotes_client`** solo los escribe `serverpod generate` (con
  `CI=true` o Flutter en el PATH). Después de editar un `.spy.yaml`: `serverpod generate`,
  `serverpod create-migration --tag <tag>` y
  `dart run bin/main.dart --role maintenance --apply-migrations` contra la base de desarrollo.
- **Rutas:** `List<RouteEntry>` con `ApiRoute`, validadas con `InputReader`; cada una protegida con
  `guards.require(Permission.x, ruta)` o `RequireAccount`. Cada ruta nueva tiene su fila en
  `test/unit/auth/route_permissions_test.dart`. Se registran con `addRoutes` en `lib/server.dart`.
- **Permisos nuevos:** `rewardsView` (`rewards.view`), `rewardsDeliver` (`rewards.deliver`) y
  `rewardsManage` (`rewards.manage`). El rol Administrador los recibe solo.
- **Puntos:** enteros. Montos en céntimos (`…Cents`), y en el JSON como texto en soles ("4.5"), como el
  resto de la API. Los puntos se redondean hacia abajo.
- **Días de la tienda:** las fechas de las reglas, premios y campañas son días de la tienda
  (`common/store_time.dart`), como las promociones.
- **Flutter:** una carpeta por sección en `lib/features/<sección>/`. Estado con Riverpod; rutas en
  `router/routes.dart` y su protección en `router/route_guard.dart`. HTTP solo detrás de repositorios
  (interfaz + implementación), con versiones en memoria en `test/fakes.dart`. Colores y tipografía solo
  desde `lib/theme/` (`context.palette`).
- **Textos de UI:** en español y en tono de frase.
- **Cada pieza nueva de la app,** en claro y oscuro, a 320 y 390 px y con el texto al 130 %, sin
  desbordes. Áreas táctiles de 48 dp. Todo movimiento respeta `NeilsMotion.reduced(context)`.
- **Commits:** Conventional Commits en español, terminados en
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Un commit por cambio lógico. La
  documentación (`docs/ARQUITECTURA_Y_ROADMAP.md`, los README del servidor y de la app, `docs/DEMO.md`)
  va en el commit del cambio que la deja desactualizada.
- **Comandos de prueba:**
  - servidor, desde `apps/server/abarrotes_server`: `dart test <archivos>` (los de integración usan
    PostgreSQL) y `dart analyze --fatal-infos lib test`;
  - app, desde `apps/client`: `node <run-each2> . <archivos>`, donde `<run-each2>` es
    `/c/Users/aligh/AppData/Local/Temp/claude/b7502ebd88b9922a/1e17fdf1-c78b-4060-8912-0b8d7268eaa3/scratchpad/run-each2.js`
    (reintenta las caídas de `flutter_tester`), y `flutter analyze lib test tool`.
- **Credenciales:** la contraseña de la base solo se lee de `config/passwords.yaml` dentro del comando
  y nunca se imprime.

## Review Focus

1. **Acreditar dos veces el mismo pedido** (un reintento o dos cambios de estado que se pisan): el cliente
   tendría puntos de más. Lo cubre `idempotencyKey` único; test en la Task 4.
2. **Dos canjes a la vez** con saldo o stock para uno solo: gastarían los mismos puntos o el último premio
   dos veces. Test en la Task 14.
3. **Un saldo vencido que se gasta:** el vencimiento tiene que aplicarse dentro de la misma transacción
   que canjea o ajusta. Tests en las Tasks 3 y 14.
4. **El vale de un pedido cancelado:** vuelve disponible; si ya venció, devuelve los puntos. Test en la
   Task 15.
5. **El módulo apagado:** no acredita, no deja canjear y la tienda no muestra nada, pero los vales ya
   dados siguen sirviendo. Tests en las Tasks 4, 10, 14 y 15.

---

# PR 1: Recompensas — puntos (`feature/recompensas-puntos`)

### Task 1: Modelos de puntos, permisos y migración

**Files:**
- Create: `apps/server/abarrotes_server/lib/src/rewards/reward_settings.spy.yaml`,
  `reward_rule.spy.yaml`, `reward_rule_type.spy.yaml`, `reward_milestone.spy.yaml`,
  `reward_account.spy.yaml`, `reward_point_entry.spy.yaml`, `reward_entry_kind.spy.yaml`
- Modify: `lib/src/staff/permission.spy.yaml` (los 3 permisos), `lib/src/staff/audit_action.spy.yaml`
  (`rewardPointsAdjusted`, `rewardSettingsUpdated`, `rewardRuleChanged`),
  `lib/src/orders/order.spy.yaml` (`pointsEarned: int?`), `lib/src/staff/permissions.dart` (las claves)
- Generated: `lib/src/generated/`, `abarrotes_client`, `migrations/<fecha>-recompensas-puntos/`
- Test: `apps/server/abarrotes_server/test/integration/rewards_model_test.dart`

**Interfaces:**
- Produces (modelos, como en la spec):
  - `RewardSettings` (`table: reward_settings`):
    - `enabled: bool` (`default=false`);
    - `inactivityMonths: int?` (`default=12`);
    - `vipMultiplierPercent: int` (`default=100`);
    - `pointsName: String` (`default='puntos'`);
    - `updatedAt: DateTime`, `updatedBy: User?`.
  - `RewardRule` (`table: reward_rules`):
    - `name`, `type: RewardRuleType`, `active: bool`, `startDate: DateTime?`, `endDate: DateTime?`;
    - `pointsPerStep: int?`, `stepCents: int?`, `minPurchaseCents: int?`;
    - `product: Product?`, `category: Category?`, `pointsPerUnit: int?`;
    - `multiplierPercent: int?`, `milestone: RewardMilestone?`, `points: int?`;
    - `inviterPoints: int?`, `inviteePoints: int?`;
    - `createdAt`.
  - `RewardRuleType`: `purchase`, `productBonus`, `categoryBonus`, `campaign`, `milestone`,
    `referral`.
  - `RewardMilestone`: `signup`, `profileComplete`, `firstOrder`.
  - `RewardAccount` (`table: reward_accounts`):
    - `user: User?` (índice único);
    - `balance: int` (`default=0`);
    - `lastActivityAt: DateTime`;
    - `referralCode: String` (índice único);
    - `referredBy: User?`;
    - `createdAt`.
  - `RewardPointEntry` (`table: reward_point_entries`):
    - `user: User?`, `points: int`, `kind: RewardEntryKind`;
    - `rule: RewardRule?`, `orderId: UuidValue?`;
    - `staffEmail: String?`, `reason: String?`;
    - `idempotencyKey: String?` (índice único);
    - `createdAt`;
    - un índice por `userId, createdAt`.
  - `RewardEntryKind`: `earned`, `redeemed`, `expired`, `adjusted`, `refunded`.
  - Las relaciones a `User`, `Product`, `Category` y `RewardRule` van con `onDelete=Restrict`.

- [ ] **Step 1: Write the failing test** `rewards_model_test.dart`, con `withServerpod`:
  - `'la cuenta es una por cliente y su código, único'`: insertar dos `RewardAccount` del mismo usuario,
    o dos con el mismo `referralCode`, lanza `DatabaseUniqueViolationException`.
  - `'un movimiento con la misma idempotencyKey no se repite'`: el segundo insert con
    `idempotencyKey: 'order:x'` lanza `DatabaseUniqueViolationException`; con `null`, dos inserts pasan.
  - `'no se borra un usuario con movimientos'`: borrar el `User` lanza
    `DatabaseForeignKeyViolationException`.
- [ ] **Step 2: Run** `dart test test/integration/rewards_model_test.dart`. Expected: FAIL al compilar
  (no existen `RewardAccount`, `RewardPointEntry`).
- [ ] **Step 3: Write the `.spy.yaml`** de arriba, con un comentario `###` por campo como los demás
  modelos, y los permisos, las acciones y `Order.pointsEarned`. Correr `serverpod generate`,
  `serverpod create-migration --tag recompensas-puntos` y aplicar la migración en la base de desarrollo.
  Revisar con `psql` que existan las 4 tablas y la columna `orders."pointsEarned"`.
- [ ] **Step 4: Run** el test del Step 2. Expected: PASS. Correr también
  `dart test test/unit/auth/route_permissions_test.dart test/integration/permissions_test.dart`.
  Expected: PASS (el Administrador tiene todos los permisos, también los nuevos).
- [ ] **Step 5: Commit** `feat(server): los modelos de las recompensas`.

### Task 2: El cálculo de puntos de un pedido

**Files:**
- Create: `lib/src/orders/order_events.dart`, por ahora solo con el typedef `PointsLine` (la Task 4 le
  suma la interfaz); `lib/src/rewards/points_calculator.dart`
- Test: `test/unit/rewards/points_calculator_test.dart`

**Interfaces:**
- Produces:
  - `typedef PointsLine = ({UuidValue productId, UuidValue categoryId, int quantity, int lineTotalCents, bool isGift});`
    en `orders/order_events.dart`.
  - `int pointsForOrder({required List<RewardRule> rules, required List<PointsLine> lines, required int totalCents, required DateTime storeDay, required int vipMultiplierPercent, required bool isVip})`
    en `rewards/points_calculator.dart`.
  - `bool ruleAppliesOn(RewardRule rule, DateTime storeDay)`: activa y entre `startDate` y `endDate`
    (inclusive, días de la tienda).

- [ ] **Step 1: Write the failing tests**, con reglas armadas a mano:
  - `'10 puntos por cada S/ 100: S/ 245 da 20'`: `pointsForOrder(...totalCents: 24500)` es `20`.
  - `'bajo la compra mínima no da nada'`: con `minPurchaseCents: 5000` y total 4999, `0`.
  - `'dos reglas de compra se suman'`.
  - `'el extra por unidad cuenta solo las líneas del producto, sin regalos'`: 3 unidades más un regalo,
    con `pointsPerUnit: 5`, da `15` de extra.
  - `'el extra por categoría con pointsPerStep sobre esas líneas'`.
  - `'de dos campañas vale la de multiplicador más alto'`: con 150 y 200, ×2.
  - `'la campaña fuera de sus fechas no cuenta'`.
  - `'el VIP multiplica al final y se redondea hacia abajo'`: 45 puntos con ×1,5 da `67`.
  - `'una regla apagada no cuenta'`.
  - `'los hitos y referidos no cuentan en el cálculo de compra'`.
- [ ] **Step 2: Run** `dart test test/unit/rewards/points_calculator_test.dart`. Expected: FAIL (no
  existe `pointsForOrder`).
- [ ] **Step 3: Implement** `pointsForOrder` y `ruleAppliesOn`, en el orden de la spec ("El cálculo de
  un pedido"): compra, extras, campaña más alta, VIP y `floor` al final. Se calcula en enteros; los
  porcentajes se aplican como `points * percent ~/ 100`.
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el cálculo de puntos de un pedido`.

### Task 3: La cuenta, el libro de movimientos y el vencimiento

**Files:**
- Create: `lib/src/rewards/reward_ledger.dart`, `lib/src/rewards/referral_code.dart`
- Test: `test/integration/rewards_ledger_test.dart`

**Interfaces:**
- Consumes: los modelos de la Task 1.
- Produces:
  - `class RewardLedger { RewardLedger({DateTime Function()? now, String Function()? newCode}); }`
  - `Future<RewardSettings> settings(Session session, {Transaction? transaction})`: la fila, creada con
    los valores por defecto si no existe.
  - `Future<RewardAccount> account(Session session, UuidValue userId, {Transaction? transaction, bool lock = false})`:
    la crea si falta (con un `referralCode` libre) y le aplica el vencimiento antes de devolverla.
  - `Future<int> credit(Session session, {required UuidValue userId, required int points, required RewardEntryKind kind, required Transaction transaction, String? idempotencyKey, UuidValue? ruleId, UuidValue? orderId, String? staffEmail, String? reason})`:
    escribe el movimiento y mueve el saldo y `lastActivityAt`. Devuelve los puntos escritos; 0 si la
    `idempotencyKey` ya existía, sin tocar nada.
  - `DateTime? expiresAt(RewardAccount account, RewardSettings settings)`.
  - `String randomReferralCode()` en `referral_code.dart`: 8 caracteres con el alfabeto de
    `orders/pickup_code.dart`. Se copia la constante del alfabeto, no se importa la lógica de `orders`.

- [ ] **Step 1: Write the failing tests:**
  - `'la cuenta se crea la primera vez, con su código'`: `account()` dos veces devuelve la misma fila,
    con un `referralCode` de 8 caracteres.
  - `'acreditar mueve el saldo y la actividad'`.
  - `'la misma idempotencyKey acredita una sola vez'`: dos `credit(... idempotencyKey: 'order:1')` dejan
    el saldo en `points` y un solo movimiento.
  - `'pasados N meses sin actividad, vence todo el saldo'`: con el reloj fijado, `account()` escribe un
    `expired` por todo el saldo y deja `balance == 0`; el vencimiento no actualiza `lastActivityAt`.
  - `'sin inactivityMonths no vence nunca'`.
  - `'expiresAt es lastActivityAt más N meses'`.
- [ ] **Step 2: Run** `dart test test/integration/rewards_ledger_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** `RewardLedger`:
  - **Bloqueos:** con `lock`, `RewardAccount.db.findFirstRow(..., lockMode: LockMode.forUpdate)`.
  - **El vencimiento** escribe su movimiento sin `idempotencyKey`.
  - **Una clave repetida** se detecta con `DatabaseUniqueViolationException` dentro de un savepoint
    (`transaction.createSavepoint()`), para no abortar la transacción de afuera.
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): la cuenta de puntos y su vencimiento`.

### Task 4: Ganar puntos con los pedidos

**Files:**
- Modify: `lib/src/orders/order_events.dart` (la interfaz y `NoOrderEvents`),
  `lib/src/orders/orders_service.dart` (`OrderEvents` por constructor; `delivered` dentro de
  `_changeStatus`; `estimatePoints` en `quote`), `lib/src/orders/orders_routes.dart` (`pointsEstimate`
  en la cotización, `pointsEarned` en el JSON del pedido)
- Create: `lib/src/rewards/rewards_order_events.dart`, `lib/src/rewards/vip_status.dart`,
  `lib/src/rewards/rewards_push.dart`
- Modify: `lib/src/vip/vip_service.dart` (`implements VipStatus`), `lib/server.dart` (la conexión)
- Test: `test/integration/rewards_orders_test.dart`

**Interfaces:**
- Consumes: `pointsForOrder` y `PointsLine` (Task 2); `RewardLedger` (Task 3).
- Produces:
  - En `orders/order_events.dart`:
    ```dart
    abstract interface class OrderEvents {
      Future<int> estimatePoints(Session session, {required UuidValue? customerId, required List<PointsLine> lines, required int totalCents, required DateTime placedAt});
      Future<int> delivered(Session session, Order order, List<PointsLine> lines, Transaction transaction);
      Future<void> cancelled(Session session, Order order, Transaction transaction);
      void announce(Order order);
    }
    ```
    `NoOrderEvents` devuelve 0 y no hace nada.
  - `abstract interface class VipStatus { Future<bool> isActiveVip(Session session, String email); }`
    en `rewards/vip_status.dart`.
  - `class RewardsOrderEvents implements OrderEvents`, con
    `RewardsOrderEvents({required RewardLedger ledger, required VipStatus vips, required RewardsPush push, DateTime Function()? now})`.
- **Qué hace cada método:**
  - **`delivered`:**
    - con el módulo apagado devuelve 0;
    - si no, calcula los puntos con las reglas de compra y la fecha del pedido, y acredita con
      `idempotencyKey: 'order:<id>'`;
    - `OrdersService` guarda lo devuelto en `pointsEarned` (en la misma transacción) y, ya guardado,
      llama a `announce`.
  - **`announce`:** si `pointsEarned > 0`, manda el push "Ganaste N <pointsName> con tu pedido N.º X"
    con `pushToDevices`, fuera de la transacción, como `PushOrderStatusNotifier`.

- [ ] **Step 1: Write the failing tests:**
  - `'al entregarse, acredita los puntos y el pedido los guarda'`: con la regla de 10 por S/ 100 y un
    pedido de S/ 245 llevado a `delivered`:
    - `pointsEarned == 20`;
    - el saldo es 20;
    - `GET /orders/mine` trae `"pointsEarned": 20`.
  - `'el mismo pedido no acredita dos veces'` (Review Focus 1): llamar dos veces a
    `RewardsOrderEvents.delivered` con el mismo pedido deja un solo movimiento `earned`.
  - `'un pedido cancelado no da puntos'`.
  - `'con el módulo apagado no acredita nada'` (Review Focus 5): `pointsEarned == 0` y ningún
    movimiento.
  - `'un VIP activo gana con su multiplicador'`.
  - `'la cotización estima los puntos'`: `POST /orders/quote` con cuenta devuelve `"pointsEstimate"`;
    sin cuenta, `0`.
  - `'el aviso dice cuántos puntos ganó'`: con `FakePush` (test/support/fake_push.dart), el mensaje
    contiene "Ganaste 20 puntos con tu pedido N.º".
- [ ] **Step 2: Run** `dart test test/integration/rewards_orders_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement:**
  - **La interfaz** y `NoOrderEvents`.
  - **`OrdersService`:**
    - `OrderEvents` llega por constructor (por defecto `NoOrderEvents()`);
    - en `_changeStatus`, al pasar a `delivered`, arma los `PointsLine` desde los `OrderItem`, con la
      categoría de su producto;
    - al pasar a `cancelled`, llama a `cancelled`;
    - después del commit, `announce`.
  - **`quote`** devuelve `pointsEstimate`.
  - **`VipService implements VipStatus`**, que ya tiene `isActiveVip`.
  - **`server.dart`:** un solo `RewardLedger` compartido.
- [ ] **Step 4: Run** el test y `dart test test/integration/orders_routes_test.dart test/integration/my_orders_routes_test.dart test/integration/order_status_notifier_test.dart`.
  Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): los pedidos entregados dan puntos`.

### Task 5: Hitos y referidos

**Files:**
- Create: `lib/src/users/account_events.dart`, `lib/src/rewards/rewards_account_events.dart`
- Modify: `lib/src/users/users_service.dart` (`AccountEvents` por constructor; `created` al insertar en
  `findOrCreate`; `profileUpdated` en `updateProfile`), `lib/src/users/users_routes.dart` (recibe el
  `UsersService`), `lib/src/rewards/rewards_order_events.dart` (el hito `firstOrder` y el referido en
  `delivered`), `lib/server.dart`
- Test: `test/integration/rewards_milestones_test.dart`

**Interfaces:**
- Produces:
  - En `users/account_events.dart`:
    ```dart
    abstract interface class AccountEvents {
      Future<void> created(Session session, User user);
      Future<void> profileUpdated(Session session, User user);
    }
    ```
    `NoAccountEvents` no hace nada.
  - `RewardsAccountEvents implements AccountEvents`, con `RewardsAccountEvents({required RewardLedger ledger})`.
  - `Future<void> grantMilestone(Session session, UuidValue userId, RewardMilestone milestone, Transaction transaction)`
    en `RewardLedger`. La clave es `milestone:<hito>:<userId>`.
- **Cuándo se da cada uno:**
  - **`profileComplete`:** con celular y DNI.
  - **`firstOrder`:** en el primer `delivered` del cliente.
  - **El referido:** en el primer `delivered` del invitado, si tiene `referredBy`. A los dos, con las
    claves `referral:<invitado>:inviter` y `referral:<invitado>:invitee`.

- [ ] **Step 1: Write the failing tests:**
  - `'crear la cuenta da el hito de registro una sola vez'`: `GET /users/me` con un uid nuevo acredita
    el hito; un segundo `GET` no.
  - `'completar celular y DNI da el hito'`: `PATCH /users/me` con los dos.
  - `'el primer pedido entregado da su hito; el segundo no'`.
  - `'el referido da puntos a los dos al entregarse el primer pedido del invitado'`.
  - `'un hito con la regla apagada no da nada'`.
- [ ] **Step 2: Run** el test. Expected: FAIL.
- [ ] **Step 3: Implement** como en la spec ("Hitos" y "Referidos"). Si falla, un hito no corta la
  creación ni la edición de la cuenta: va dentro de un `try`, con `session.log` de nivel `warning`.
- [ ] **Step 4: Run** el test y `dart test test/integration/users_routes_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): hitos de la cuenta y referidos`.

### Task 6: Las rutas del cliente

**Files:**
- Create: `lib/src/rewards/rewards_service.dart`, `lib/src/rewards/rewards_routes.dart`
- Modify: `lib/server.dart`, `test/unit/auth/route_permissions_test.dart`
- Test: `test/integration/rewards_me_routes_test.dart`

**Interfaces:**
- Produces:
  - `List<RouteEntry> rewardsRoutes(RewardsService rewards, Guards guards)`.
  - `GET /rewards/me` → `{enabled, pointsName, balance, expiresAt, referralCode, canSetReferrer, vipMultiplier}`.
    Al abrirse, revisa el hito `profileComplete` (spec).
  - `GET /rewards/me/entries?page=` → `{items: [{id, points, kind, reason, orderNumber, createdAt}], total}`,
    de a 20, el más nuevo primero.
  - `POST /rewards/me/referrer` (`{code}`) → la misma respuesta que `GET /rewards/me`.
  - Las tres con `RequireAccount`.
- **Errores** de `POST /rewards/me/referrer`:
  - 400 "Ese código no existe";
  - 400 "No puedes usar tu propio código";
  - 409 "Ya tienes quien te invitó";
  - 409 "El código solo se puede usar antes de tu primer pedido".

- [ ] **Step 1: Write the failing tests:**
  - `'GET /rewards/me trae el saldo, el vencimiento y el código'`.
  - `'con el módulo apagado dice enabled false'`.
  - `'el historial de a 20, el más nuevo primero'`.
  - `'registrar quién te invitó'`, con cada uno de los rechazos de arriba.
  - Agregar las tres filas a `route_permissions_test.dart`, con protección `'cuenta'`.
- [ ] **Step 2: Run** `dart test test/integration/rewards_me_routes_test.dart test/unit/auth/route_permissions_test.dart`.
  Expected: FAIL.
- [ ] **Step 3: Implement** el servicio y las rutas; registrarlas con `addRoutes` en `server.dart`.
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): las rutas de recompensas del cliente`.

### Task 7: Las rutas del panel

**Files:**
- Modify: `lib/src/rewards/rewards_service.dart`, `lib/src/rewards/rewards_routes.dart`,
  `test/unit/auth/route_permissions_test.dart`, `apps/server/README.md` (la tabla de rutas y el
  dominio), `docs/ARQUITECTURA_Y_ROADMAP.md`
- Test: `test/integration/rewards_admin_routes_test.dart`

**Interfaces:**
- **Configuración:**
  - `GET /rewards/settings` (`rewards.view`);
  - `PATCH /rewards/settings` (`rewards.manage`), con `{enabled, inactivityMonths (null = nunca), vipMultiplierPercent, pointsName}`
    y los rangos de la spec.
- **Reglas:**
  - `GET /rewards/rules` (`rewards.view`);
  - `POST /rewards/rules` y `PATCH /rewards/rules/:id` (`rewards.manage`), con los campos de cada tipo:
    los que no son de su tipo son 400;
  - `DELETE /rewards/rules/:id` (`rewards.manage`): 409 "La regla ya dio puntos: apágala" si tiene
    movimientos.
- **Clientes:**
  - `GET /rewards/customers?search=&page=` (`rewards.view`) → `{items: [{userId, name, email, balance, expiresAt}], total}`;
  - `GET /rewards/customers/:userId` (`rewards.view`) → la cuenta y sus últimos 20 movimientos.
- **Ajustes:** `POST /rewards/customers/:userId/adjustments` (`rewards.manage`), con
  `{points, reason}`.
  - Los puntos van de −100 000 a 100 000, sin 0; el motivo, de 5 a 200 caracteres.
  - 409 "El saldo no puede quedar negativo".
  - Queda en la bitácora: `AuditAction.rewardPointsAdjusted`, con el correo y los puntos.
- **Resumen:** `GET /rewards/summary` (`rewards.view`) → `{earned, redeemed, expired, adjusted}` del mes
  de la tienda.
- **La bitácora** registra también los cambios de configuración y de reglas.

- [ ] **Step 1: Write the failing tests:**
  - una regla de cada tipo, creada y editada;
  - los campos de otro tipo son 400;
  - borrar una regla usada es 409;
  - el ajuste: positivo, negativo, saldo negativo 409 y en la bitácora;
  - la búsqueda de clientes;
  - el resumen del mes;
  - sin permiso, 403;
  - las filas nuevas en `route_permissions_test.dart`.
- [ ] **Step 2: Run** el test y `route_permissions_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y documentar el dominio y sus rutas en `apps/server/README.md` y en
  `docs/ARQUITECTURA_Y_ROADMAP.md`.
- [ ] **Step 4: Run** el test, `route_permissions_test.dart` y
  `dart analyze --fatal-infos lib test`. Expected: PASS y sin problemas.
- [ ] **Step 5: Commit** `feat(server): las recompensas en el panel`.

### Task 8: Datos de ejemplo

**Files:**
- Modify: `lib/src/dev/dev_seed.dart` (`seedDevRewards`, llamada desde `seedDevData`),
  `test/integration/dev_seed_test.dart`, `docs/DEMO.md`

**Interfaces:**
- Produces: `Future<int> seedDevRewards(Session session, {DateTime Function()? now})`. Deja:
  - la configuración encendida, con 12 meses y VIP ×1,5;
  - una regla "10 puntos por cada S/ 100";
  - el hito del primer pedido, con 50 puntos;
  - el referido, con 100 puntos para cada uno.

  Es idempotente, como el resto del seed.

- [ ] **Step 1: Write the failing test** en `dev_seed_test.dart`:
  `'el seed deja las recompensas encendidas con sus reglas'`, que además corre el seed dos veces y
  revisa que no duplique.
- [ ] **Step 2: Run** `dart test test/integration/dev_seed_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y agregar el recorrido de recompensas a `docs/DEMO.md`.
- [ ] **Step 4: Run** el test. Expected: PASS. Correr `dart run bin/seed_dev.dart` contra la base de
  desarrollo.
- [ ] **Step 5: Commit** `feat(server): recompensas de ejemplo en el seed`.

### Task 9: La app: modelos, repositorios y permisos

**Files:**
- Create: `apps/client/lib/rewards/rewards.dart` (los modelos), `rewards_repository.dart` (interfaz y
  HTTP), `rewards_providers.dart`; `apps/client/lib/admin/rewards/admin_rewards.dart`,
  `admin_rewards_repository.dart`, `admin_rewards_providers.dart`
- Modify: `apps/client/lib/session/staff_permission.dart` (`PermissionArea.rewards('Recompensas')` y
  los tres permisos, con su texto), `apps/client/lib/orders/quote.dart` (`pointsEstimate`),
  `apps/client/lib/orders/order.dart` (`pointsEarned`), `apps/client/test/fakes.dart` (los
  repositorios en memoria)
- Test: `apps/client/test/rewards/rewards_repository_test.dart`,
  `apps/client/test/admin/admin_rewards_repository_test.dart`

**Interfaces:**
- Produces:
  - `RewardsMe({bool enabled, String pointsName, int balance, DateTime? expiresAt, String referralCode, bool canSetReferrer, double vipMultiplier})`
    y `RewardEntry({String id, int points, RewardEntryKind kind, String? reason, int? orderNumber, DateTime createdAt})`.
  - `abstract interface class RewardsRepository { Future<RewardsMe> me(); Future<PageList<RewardEntry>> entries({int page}); Future<RewardsMe> setReferrer(String code); }`
  - `rewardsMeProvider` y `rewardEntriesProvider` (como `myOrdersProvider`).
  - `AdminRewardsRepository`:
    - la configuración (`settings`, `saveSettings`);
    - las reglas (`rules`, `createRule`, `updateRule`, `deleteRule`);
    - los clientes (`customers`, `customer`);
    - `adjust` y `summary`.

    Con sus providers.

- [ ] **Step 1: Write the failing tests** del JSON:
  - cada ruta, con su método, su path y su body;
  - el parseo de `expiresAt`;
  - `pointsEstimate` y `pointsEarned`;
  - `StaffPermission.fromKey('rewards.manage')`.
- [ ] **Step 2: Run** `node <run-each2> . test/rewards test/admin/admin_rewards_repository_test.dart`.
  Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** lo mismo y `flutter analyze lib test tool`. Expected: PASS y sin problemas.
- [ ] **Step 5: Commit** `feat(client): los modelos y repositorios de recompensas`.

### Task 10: "Mis recompensas" en la tienda

**Files:**
- Create: `apps/client/lib/features/rewards/my_rewards_screen.dart`,
  `rewards_balance_card.dart`, `reward_entries_list.dart`, `referral_card.dart`
- Modify: `apps/client/lib/router/routes.dart` (`myRewards = '/recompensas'`, en `needsAccount`),
  `router/router.dart`, `features/account/my_account_screen.dart` (el acceso),
  `features/shared/store_menu.dart` (el menú), `features/auth/register_screen.dart` ("Código de
  invitación (opcional)"), `features/cart/cart_screen.dart` (la nota de los puntos),
  `features/orders/my_orders_screen.dart` ("Ganaste N puntos"), `apps/client/README.md`
- Test: `apps/client/test/features/my_rewards_test.dart`

**Interfaces:**
- Consumes: `rewardsMeProvider` y `rewardEntriesProvider` (Task 9).

- [ ] **Step 1: Write the failing tests:**
  - `'muestra el saldo y cuándo vencen'`: "1 250 puntos" y "vencen el 3 de marzo si no compras ni
    canjeas antes".
  - `'el historial con el número de pedido y el motivo de un ajuste'`.
  - `'Copiar el código para invitar'`: `Clipboard`, con su aviso.
  - `'escribir el código de quien te invitó'`, y que el campo se oculte con `canSetReferrer: false`.
  - `'con el módulo apagado no está en el menú ni en Mi cuenta'` (Review Focus 5).
  - `'sin cuenta, /recompensas lleva al ingreso'`.
  - `'el registro manda el código de invitación'`.
  - `'el carrito dice cuántos puntos ganas'`.
  - `'Mis pedidos dice Ganaste 20 puntos en un entregado'`.
  - `'en oscuro, a 320 px y con el texto al 130 %'`: el saldo, una fila del historial y el código.
- [ ] **Step 2: Run** `node <run-each2> . test/features/my_rewards_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, con las piezas del mostrador: el saldo sobre `surfaceAlt` y el historial
  en `ProductRows`. Documentarlo en el README de la app.
- [ ] **Step 4: Run** el test, más `test/features/cart_screen_test.dart`,
  `test/features/checkout_test.dart` y `test/features/my_orders_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): Mis recompensas`.

### Task 11: La sección "Recompensas" del panel

**Files:**
- Create: `apps/client/lib/features/admin/rewards/admin_rewards_screen.dart` (las pestañas con
  `PanelTabs`), `rewards_summary_tab.dart`, `reward_rules_tab.dart`, `reward_rule_form.dart`,
  `reward_customers_tab.dart`, `points_adjust_form.dart`, `reward_settings_tab.dart`
- Modify: `apps/client/lib/router/routes.dart` (`adminRewards = '/admin/recompensas'`, en
  `panelSections` y `_panelPermissions` con los tres permisos), `router/router.dart`,
  `features/admin/admin_shell.dart` (el ícono y el nombre), `features/admin/orders/` (los puntos en el
  detalle), `apps/client/README.md`
- Test: `apps/client/test/admin/admin_rewards_test.dart`

**Interfaces:**
- Consumes: `AdminRewardsRepository` (Task 9).
- **Las pestañas según el permiso:**
  - Resumen y Clientes, con `rewards.view`;
  - Reglas y Configuración, con `rewards.view` para ver y `rewards.manage` para editar;
  - sin `rewards.manage`, los formularios se abren solo para leer.
- **El formulario de regla:** muestra solo los campos del tipo elegido.

- [ ] **Step 1: Write the failing tests:**
  - `'crea una regla de compra'`: "10 puntos por cada S/ 100".
  - `'el formulario cambia sus campos con el tipo'`.
  - `'apagar una regla'`.
  - `'dar y quitar puntos pide motivo'`, y el error del saldo negativo.
  - `'la configuración guarda los meses o nunca'`.
  - `'el resumen del mes'`.
  - `'sin rewards.manage no edita'`.
  - `'sin ningún permiso de recompensas no aparece en el menú'`.
  - `'en oscuro y a 320 px'`.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_rewards_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, con el patrón de Promociones y Clientes VIP: `AdminPage`, `AdminTable`,
  `AdminForm` y `confirmAction`. Documentarlo en el README de la app.
- [ ] **Step 4: Run** el test y `test/admin/admin_shell_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): las recompensas en el panel`.

### Task 12: Cierre del PR 1

**Files:**
- Modify: lo que la revisión encuentre; `docs/ARQUITECTURA_Y_ROADMAP.md` (el estado del módulo)

- [ ] **Step 1: Run** las suites completas:
  - el servidor: `dart test` y `dart analyze --fatal-infos lib test`. Expected: PASS y sin problemas;
  - la app: `node <run-each2> . test` y `flutter analyze lib test tool`. Expected: TOTAL N/N y sin
    problemas.
- [ ] **Step 2: Capturas temporales** (goldens en `test_capturas/`, fuera de git), en claro y oscuro, en
  el teléfono y en escritorio: "Mis recompensas", el carrito con la nota y el panel con sus pestañas.
  Revisarlas.
- [ ] **Step 3: Commit** `docs: el módulo de recompensas, puntos`, si quedó documentación por ajustar.

---

# PR 2: Recompensas — canjes (`feature/recompensas-canjes`)

### Task 13: Modelos de canjes y migración

**Files:**
- Create: `lib/src/rewards/reward_item.spy.yaml`, `reward_item_type.spy.yaml`,
  `reward_voucher.spy.yaml`, `reward_voucher_status.spy.yaml`
- Modify: `reward_point_entry.spy.yaml` (`voucher: RewardVoucher?`), `orders/order.spy.yaml`
  (`rewardDiscountCents: int, default=0`, `rewardVoucherName: String?`),
  `orders/order_item.spy.yaml` (`fromReward: bool, default=false`), `staff/audit_action.spy.yaml`
  (`rewardVoucherCancelled`, `rewardVoucherDelivered`, `rewardItemChanged`)
- Test: `test/integration/rewards_model_test.dart` (se extiende)

**Interfaces:**
- Produces:
  - `RewardItem` (`table: reward_items`), con los campos de la spec.
  - `RewardItemType`: `discountFixed`, `discountPercent`, `freeProduct`, `inStorePrize`.
  - `RewardVoucher` (`table: reward_vouchers`):
    - `code` (índice único), `user`, `item`;
    - la copia: `name`, `type`, `amountCents`, `percent`, `maxDiscountCents`, `minPurchaseCents`,
      `productId`, `quantity`;
    - `pointsSpent`, `status`, `createdAt`, `expiresAt`;
    - `orderId`, `usedAt`, `deliveredByEmail`, `cancelReason`;
    - índices por `userId, status` y por `orderId`.
  - `RewardVoucherStatus`: `available`, `used`, `expired`, `cancelled`.

- [ ] **Step 1:** Crear la rama `git checkout -b feature/recompensas-canjes` sobre
  `feature/recompensas-puntos`.
- [ ] **Step 2: Write the failing tests:**
  - `'el código de un vale es único'`;
  - `'no se borra un premio con vales'` (`Restrict`).
- [ ] **Step 3: Run** el test. Expected: FAIL.
- [ ] **Step 4: Implement** los modelos, `serverpod generate`,
  `serverpod create-migration --tag recompensas-canjes` y aplicarla; revisar con `psql`.
- [ ] **Step 5: Run** el test. Expected: PASS.
- [ ] **Step 6: Commit** `feat(server): los modelos de los canjes`.

### Task 14: Canjear

**Files:**
- Create: `lib/src/rewards/reward_redemptions.dart`
- Modify: `lib/src/rewards/rewards_service.dart`, `rewards_routes.dart`,
  `test/unit/auth/route_permissions_test.dart`
- Test: `test/integration/rewards_redeem_test.dart`

**Interfaces:**
- Consumes: `RewardLedger` (Task 3), `VipStatus` (Task 4).
- Produces:
  - `Future<RewardVoucher> redeem(Session session, User user, UuidValue itemId)`.
  - `GET /rewards/catalog` (`RequireAccount`) → `[{id, name, description, imageUrl, type, pointsCost, missingPoints, soldOut, vipOnly, available}]`.
  - `POST /rewards/catalog/:id/redeem` (`RequireAccount`) → el vale.
  - `GET /rewards/me/vouchers?status=` (`RequireAccount`) → los vales. Los vencidos se marcan
    `expired` al leerlos.
  - `String randomVoucherCode()`: 8 caracteres, con el alfabeto de `referral_code.dart`.
- **Errores, con los textos de la spec:**
  - 409 si no alcanzan los puntos;
  - 409 si el premio se agotó;
  - 409 si se llegó al límite por cliente;
  - 403 "Este premio es solo para clientes VIP";
  - 400 si el premio no está vigente;
  - 409 "Las recompensas no están disponibles", con el módulo apagado;
  - 403 sin el correo confirmado.

- [ ] **Step 1: Write the failing tests:**
  - `'canjear descuenta los puntos, baja el stock y crea el vale con su vigencia'`.
  - `'dos canjes a la vez con saldo para uno: uno pasa y el otro es 409'` (Review Focus 2): dos
    `Future`s con sesiones propias sobre el mismo cliente.
  - `'dos clientes por el último premio: uno se lo lleva'`.
  - `'un saldo vencido no se puede gastar'` (Review Focus 3): el reloj pasado los N meses, 409 y un
    movimiento `expired`.
  - `'el límite por cliente no cuenta los anulados'`.
  - `'solo VIP'`.
  - `'fuera de fechas'`.
  - `'con el módulo apagado no se canjea'` (Review Focus 5).
  - `'el vale vencido se ve vencido'`.
  - `'el catálogo dice cuánto falta'`.
  - Las filas nuevas en `route_permissions_test.dart`.
- [ ] **Step 2: Run** `dart test test/integration/rewards_redeem_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement:**
  - **Los bloqueos:** con `RewardAccount` y `RewardItem` bloqueados en una transacción, siempre primero
    la cuenta y después el premio, para no trabarse.
  - **El movimiento** `redeemed` lleva el `voucher`.
- [ ] **Step 4: Run** el test. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): canjear premios por vales`.

### Task 15: El vale en el pedido

**Files:**
- Create: `lib/src/orders/voucher_benefits.dart`, `lib/src/rewards/db_voucher_benefits.dart`,
  `lib/src/rewards/voucher_discount.dart`
- Modify: `lib/src/orders/orders_service.dart` (`VoucherBenefits` por constructor; `voucherId` en
  `quote` y en `create`), `lib/src/orders/orders_routes.dart` (`voucherId`, `vouchers`,
  `rewardDiscountCents` y `rewardVoucherName`), `lib/src/rewards/rewards_order_events.dart`
  (`cancelled` libera el vale), `lib/server.dart`
- Test: `test/unit/rewards/voucher_discount_test.dart`, `test/integration/rewards_checkout_test.dart`

**Interfaces:**
- Produces, en `orders/voucher_benefits.dart`:
  ```dart
  typedef VoucherOffer = ({UuidValue id, String name, RewardItemType type, int? amountCents, int? percent, int? maxDiscountCents, int? minPurchaseCents, UuidValue? productId, int? quantity, DateTime expiresAt});
  abstract interface class VoucherBenefits {
    Future<List<VoucherOffer>> availableFor(Session session, UuidValue customerId, {Transaction? transaction});
    Future<VoucherOffer> use(Session session, UuidValue voucherId, {required UuidValue customerId, required UuidValue orderId, required Transaction transaction});
  }
  ```
  `NoVoucherBenefits` no da ninguno.
- `int voucherDiscountCents(VoucherOffer voucher, int linesTotalCents)` en `voucher_discount.dart`:
  - fijo: `min(amountCents, total)`;
  - porcentaje: `floor(total × percent / 100)`, con el tope;
  - bajo la compra mínima, 0.
- **El cobro** (spec, "El vale en el pedido"):
  - después de `_pricing.price(...)`, sobre la suma de las líneas;
  - `totalCents` y `discountCents` lo incluyen, y se guardan `rewardDiscountCents` y
    `rewardVoucherName`;
  - `freeProduct` agrega un `OrderItem` con `isGift: true`, `fromReward: true` y su movimiento de
    inventario, si alcanza el stock;
  - la cotización devuelve `vouchers` (`availableFor`, filtrados por compra mínima y stock) y lo
    aplicado.
- **Si se cancela el pedido:** `cancelled` lo devuelve a `available` y le borra el `orderId`. Si ya
  venció, escribe un `refunded` por `pointsSpent` y lo deja `cancelled`.

- [ ] **Step 1: Write the failing tests:**
  - `voucher_discount_test.dart`: el fijo mayor que el total, el porcentaje con tope, bajo el mínimo da 0
    y el redondeo.
  - `'la cotización ofrece los vales que sirven y aplica el elegido'`.
  - `'pedir con un vale lo marca usado y descuenta'`.
  - `'el producto gratis entra como regalo y baja el stock'`.
  - `'sin stock para el producto gratis, el vale no se aplica y sigue disponible'`.
  - `'el vale de otro cliente es 400'`.
  - `'un vale no sirve dos veces'`: dos pedidos a la vez.
  - `'cancelar el pedido devuelve el vale'` (Review Focus 4).
  - `'si ya venció, cancelar devuelve los puntos'` (Review Focus 4).
  - `'con el módulo apagado, un vale ya dado sigue sirviendo'` (Review Focus 5).
  - `'los puntos se calculan sobre lo pagado con el vale'`.
- [ ] **Step 2: Run** `dart test test/unit/rewards/voucher_discount_test.dart test/integration/rewards_checkout_test.dart`.
  Expected: FAIL.
- [ ] **Step 3: Implement.** El vale se bloquea en `use`, dentro de la transacción del pedido, después de
  bloquear los productos: el orden de bloqueo de los pedidos de hoy no cambia.
- [ ] **Step 4: Run** el test y los de pedidos y códigos
  (`orders_routes_test.dart`, `promo_codes_pricing_test.dart`, `promo_codes_races_test.dart`).
  Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el vale en el pedido`.

### Task 16: Catálogo, entregar y anular en el panel

**Files:**
- Create: `lib/src/rewards/reward_item_images.dart` (`Photos` en la carpeta `rewards`, de 800 px, como
  `ProductImages`)
- Modify: `rewards_service.dart`, `rewards_routes.dart`, `test/unit/auth/route_permissions_test.dart`,
  `apps/server/README.md`, `docs/ARQUITECTURA_Y_ROADMAP.md`
- Test: `test/integration/rewards_items_routes_test.dart`

**Interfaces:**
- **El catálogo:**
  - `GET /rewards/items` (`rewards.view`), con los canjeados por premio;
  - `POST /rewards/items` y `PATCH /rewards/items/:id` (`rewards.manage`):
    - con los campos de su tipo;
    - con `imageUrl` como en las categorías (una URL http(s), o la foto subida que ya tiene);
  - `PUT /rewards/items/:id/image` (`rewards.manage`);
  - la foto se sirve en `/images/rewards/:id/:file`, pública.
- **Los vales:**
  - `GET /rewards/vouchers/by-code/:code` (`rewards.deliver`);
  - `POST /rewards/vouchers/:id/deliver` (`rewards.deliver`): solo `inStorePrize` en `available`, y
    queda en la bitácora;
  - `POST /rewards/vouchers/:id/cancel` (`rewards.manage`), con `{reason}`: lo deja `cancelled`,
    devuelve los puntos (`refunded`) y queda en la bitácora.
- **El detalle de un cliente** (Task 7) suma sus vales; **el resumen** suma los vales disponibles y los
  5 premios más canjeados.

- [ ] **Step 1: Write the failing tests:**
  - un premio de cada tipo;
  - los campos de otro tipo son 400;
  - la foto subida y por URL;
  - entregar con el código normalizado (`" k7m2 xq9p "`);
  - entregar un vale de descuento es 400;
  - entregar dos veces es 409;
  - anular devuelve los puntos;
  - los permisos y las filas en `route_permissions_test.dart`.
- [ ] **Step 2: Run** el test. Expected: FAIL.
- [ ] **Step 3: Implement**, y documentar en `apps/server/README.md` y
  `docs/ARQUITECTURA_Y_ROADMAP.md`.
- [ ] **Step 4: Run** el test, `route_permissions_test.dart` y `dart analyze --fatal-infos lib test`.
  Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): el catálogo y los vales en el panel`.

### Task 17: Premios de ejemplo

**Files:**
- Modify: `lib/src/dev/dev_seed.dart` (`seedDevRewards` suma los premios),
  `test/integration/dev_seed_test.dart`, `docs/DEMO.md`

- [ ] **Step 1: Write the failing test:** `'el seed deja tres premios de ejemplo'`:
  - S/ 10 menos por 100 puntos;
  - una mayonesa de 1 kg por 150 puntos;
  - un mandil por 300 puntos, con stock 20.

  Idempotente.
- [ ] **Step 2: Run** el test. Expected: FAIL.
- [ ] **Step 3: Implement**, y sumar el canje al recorrido de `docs/DEMO.md`.
- [ ] **Step 4: Run** el test y `dart run bin/seed_dev.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(server): premios de ejemplo en el seed`.

### Task 18: Canjear y usar el vale en la app

**Files:**
- Modify: `apps/client/lib/rewards/` (`RewardItem`, `RewardVoucher` y los métodos `catalog`, `redeem` y
  `vouchers`), `apps/client/lib/orders/quote.dart` y `order.dart` (`vouchers`, `rewardDiscountCents` y
  `rewardVoucherName`), `lib/orders/http_order_repository.dart` y `lib/cart/checkout_provider.dart`
  (`voucherId`), `features/rewards/my_rewards_screen.dart`, `features/cart/cart_ticket.dart` (la línea
  del vale), `features/cart/cart_screen.dart` ("Usar un vale"), `test/fakes.dart`,
  `apps/client/README.md`
- Create: `features/rewards/reward_catalog.dart`, `features/rewards/my_vouchers.dart`,
  `features/cart/voucher_picker.dart`
- Test: `apps/client/test/features/reward_catalog_test.dart`,
  `apps/client/test/features/voucher_checkout_test.dart`

- [ ] **Step 1: Write the failing tests:**
  - `'el catálogo muestra Canjear o cuánto falta'`, y "Agotado" y "Solo VIP".
  - `'canjear pide confirmar y deja el vale en Mis vales'`.
  - `'el vale disponible muestra su código y Vence en 3 días'`.
  - `'en el carrito, Usar un vale aplica el descuento en su propia línea'`.
  - `'un vale de producto gratis muestra el regalo'`.
  - `'el aviso cuando el vale no sirve'`.
  - `'el pedido manda voucherId'`.
  - `'en oscuro, a 320 px y con el texto al 130 %'`: la tarjeta de un premio, un vale y el ticket con
    vale.
- [ ] **Step 2: Run** `node <run-each2> . test/features/reward_catalog_test.dart test/features/voucher_checkout_test.dart`.
  Expected: FAIL.
- [ ] **Step 3: Implement**, y documentarlo en el README de la app.
- [ ] **Step 4: Run** el test, más `cart_screen_test.dart`, `checkout_test.dart` y
  `cart_ticket_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): canjear premios y usar el vale`.

### Task 19: Catálogo, entregar y anular en el panel de la app

**Files:**
- Create: `features/admin/rewards/reward_items_tab.dart`, `reward_item_form.dart` (la foto con el patrón
  de `category_form.dart`: subir, cámara en Android, URL o quitar), `deliver_voucher_tab.dart`
- Modify: `admin_rewards_screen.dart` (las pestañas Catálogo y Entregar vale),
  `reward_customers_tab.dart` (los vales y "Anular vale"), `features/admin/orders/` (el vale en el
  detalle), `lib/admin/rewards/` (los métodos), `test/fakes.dart`, `apps/client/README.md`
- Test: `apps/client/test/admin/admin_reward_items_test.dart`

- [ ] **Step 1: Write the failing tests:**
  - `'crea un premio de cada tipo'`;
  - `'la foto por URL'`;
  - `'Entregar vale con el código'`;
  - `'un vale de descuento no se entrega en tienda'`;
  - `'anular pide motivo'`;
  - `'Entregar vale solo con rewards.deliver'`;
  - `'el detalle del pedido muestra el vale'`;
  - `'en oscuro y a 320 px'`.
- [ ] **Step 2: Run** `node <run-each2> . test/admin/admin_reward_items_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement**, y documentarlo en el README de la app.
- [ ] **Step 4: Run** el test y `test/admin/admin_rewards_test.dart`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(client): el catálogo y los vales en el panel`.

### Task 20: Cierre del PR 2

- [ ] **Step 1: Run** las suites completas, del servidor y de la app, con sus análisis. Expected: todo en
  verde y sin problemas.
- [ ] **Step 2: Capturas temporales** en claro y oscuro, en el teléfono y en escritorio:
  - el catálogo, Mis vales y el carrito con un vale;
  - el panel con Catálogo y Entregar vale.

  Revisarlas.
- [ ] **Step 3: Commit** `docs: el módulo de recompensas, canjes`, si quedó documentación por ajustar.

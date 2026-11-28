# Módulo de recompensas: especificación

## Qué se busca

El cliente pidió un programa de recompensas del tipo "cada S/ 100 se reclama… canjeable por…". Todo se
configura desde el panel:

- qué acciones dan puntos;
- cuántos puntos da cada una y con qué condiciones;
- qué se puede canjear y cuántos puntos cuesta;
- otras reglas: vencimiento, multiplicador VIP, stock y límites.

La frase del cliente se arma así: una regla de compra de **10 puntos por cada S/ 100** y un premio que
cuesta **10 puntos**. Cada S/ 100 de compra da un canje.

## Decisiones

| Tema | Decisión |
|---|---|
| Qué se canjea | Descuento fijo, descuento por porcentaje, producto gratis y premio en tienda (el tipo personalizable). El envío gratis espera a que la tienda cobre delivery |
| Qué da puntos | Compras (con extras por producto o categoría y campañas), hitos de la cuenta, referidos y puntos que da el personal |
| Vencimiento | Por inactividad: N meses sin ganar ni canjear vencen todo el saldo. N lo elige el panel, o "nunca" |
| Canje | Catálogo y vale: canjear descuenta los puntos y deja un vale con vigencia. Descuento y producto se usan en el carrito; el premio en tienda, mostrando el código |
| Niveles | No. Los VIP pueden tener un multiplicador |
| Arquitectura | Un dominio nuevo `rewards`. El vale se cobra en un paso propio, después de las promociones |
| Entrega | Dos PR encadenados sobre `feature/ajustes-carrito-y-categorias` (#17): primero los puntos, después los canjes |

## Ganar puntos

### La configuración general

`RewardSettings`, una sola fila (como `StoreSettings`):

| Campo | Qué es | Por defecto |
|---|---|---|
| `enabled` | El módulo encendido. Apagado, la tienda no muestra nada y no se ganan ni canjean puntos (el saldo se conserva) | `false` |
| `inactivityMonths` | Meses sin actividad para que venza el saldo; sin valor, nunca vence. De 1 a 60 | `12` |
| `vipMultiplierPercent` | El multiplicador VIP en porcentaje: 150 es ×1,5. De 100 a 500 | `100` |
| `pointsName` | Cómo se llaman los puntos para el cliente, en plural ("puntos Neil's"). Hasta 30 caracteres | `puntos` |

### Las reglas

`RewardRule`. Cada una tiene `name` (hasta 60 caracteres), `active`, `startDate` y `endDate` opcionales
(días de la tienda, como las promociones) y los campos de su `type`:

| `type` | Campos | Cuándo da puntos |
|---|---|---|
| `purchase` | `pointsPerStep` y `stepCents` ("10 puntos por cada S/ 100"), `minPurchaseCents` opcional | Al entregarse el pedido: `floor(total / stepCents) × pointsPerStep`, si el total llega al mínimo |
| `productBonus` | `product`, y `pointsPerUnit` o el par `pointsPerStep`/`stepCents` sobre esas líneas | Igual, por las líneas de ese producto (sin los regalos) |
| `categoryBonus` | `category`, con los mismos modos que `productBonus` | Igual, por las líneas de esa categoría |
| `campaign` | `multiplierPercent` (200 es ×2) y fechas obligatorias | Multiplica los puntos de compra de los pedidos hechos entre esas fechas |
| `milestone` | `milestone` (`signup`, `profileComplete`, `firstOrder`) y `points` | Una sola vez por cliente |
| `referral` | `inviterPoints` e `inviteePoints` | Cuando el invitado recibe su primer pedido |

Un "×2 en lácteos" se arma con un `categoryBonus` del mismo ratio que la compra.

### El cálculo de un pedido

Al pasar a `delivered`, por cada pedido una sola vez:

1. **El total de compra.** Se suman las reglas `purchase` activas que aplican, sobre `totalCents`, que es
   lo pagado: sin los regalos y con los descuentos y el vale ya restados.
2. **Los extras.** Se suman los `productBonus` y `categoryBonus` que aplican, sobre las líneas que no son
   regalo.
3. **La campaña.** Si hay campañas vigentes el día del pedido (`createdAt`, en días de la tienda), se
   aplica la de multiplicador más alto, sin acumular.
4. **El VIP.** Si el cliente es VIP activo al acreditar, se multiplica por `vipMultiplierPercent`.
5. **El redondeo.** Al final, hacia abajo (`floor`). Con 0 puntos no se escribe nada.

Las reglas valen si están activas y vigentes el día del pedido. Los hitos, los referidos y los ajustes
del personal no se multiplican.

### Hitos

- **`signup`:** al crear la cuenta en la plataforma, si la regla está activa en ese momento.
- **`profileComplete`:** la primera vez que la cuenta tiene celular y DNI. La dirección no cuenta: el
  cliente no la guarda en su cuenta (`PATCH /users/me` acepta celular, DNI y términos), sino en cada
  pedido. Se revisa al guardar la cuenta y al abrir "Mis recompensas", así lo reciben también las
  cuentas que ya estaban completas antes del módulo.
- **`firstOrder`:** al entregarse el primer pedido del cliente.

Cada hito se da una sola vez por cliente, aunque después se desactive y se vuelva a activar la regla.

### Referidos

- **El código:** cada cuenta tiene un `referralCode` propio, de 8 caracteres con el alfabeto de los
  códigos de recojo. Se crea con su `RewardAccount`.
- **Cómo se registra:** el invitado escribe el código al crear su cuenta, o en "Mis recompensas" mientras
  no haya hecho ningún pedido.
- **Lo que no vale:** el código propio, cambiar de quien invita después de elegirlo, ni registrarlo con un
  pedido hecho.
- **Cuándo da los puntos:** al entregarse el primer pedido del invitado, a los dos, con la regla
  `referral` activa en ese momento. Un pedido cancelado no cuenta: vale el primero entregado.

### Puntos que da el personal

No es una regla. Desde el panel se elige un cliente y se escriben los puntos (positivos o negativos) y un
motivo obligatorio (de 5 a 200 caracteres). Hay dos límites:

- un ajuste no deja el saldo por debajo de 0;
- de a lo más 100 000 puntos por ajuste.

Queda en el libro de movimientos y en la bitácora (`AuditAction.rewardPointsAdjusted`), con el correo del
cliente.

### Vencimiento

- **La actividad:** cada movimiento que no es un vencimiento actualiza `lastActivityAt`.
- **El vencimiento:** con `inactivityMonths` y un saldo mayor que 0, al llegar `lastActivityAt + N meses`
  se escribe un movimiento `expired` por todo el saldo.
- **Sin tarea programada:** se revisa antes de leer el saldo, de acreditar, de canjear y de ajustar, dentro
  de la misma transacción.
- **Lo que ve el cliente:** "Tus puntos vencen el 3 de marzo si no compras ni canjeas antes".

## El catálogo y los vales

### El catálogo

`RewardItem`:

| Campo | Qué es |
|---|---|
| `name`, `description`, `imageUrl` | El nombre (hasta 60), la descripción (hasta 200, opcional) y la foto: subida, tomada con la cámara en Android o una URL, como las categorías |
| `type` | `discountFixed`, `discountPercent`, `freeProduct` o `inStorePrize` |
| `pointsCost` | De 1 a 1 000 000 |
| `active`, `startDate`, `endDate` | Interruptor y fechas en que se puede canjear |
| `amountCents` | `discountFixed`: cuánto descuenta |
| `percent`, `maxDiscountCents` | `discountPercent`: el porcentaje (de 1 a 100) y el tope opcional |
| `minPurchaseCents` | Los dos descuentos: la compra mínima opcional, medida después de las promociones |
| `product`, `quantity` | `freeProduct`: qué producto y cuántos (de 1 a 20) |
| `stock` | Cuántos vales quedan por dar; sin valor, sin límite |
| `perCustomerLimit` | Cuántos vales vivos de este premio puede tener un cliente: los disponibles y los usados, sin contar los anulados ni los vencidos; sin valor, sin límite |
| `vipOnly` | Solo para clientes VIP activos |
| `voucherValidityDays` | Días de vigencia del vale desde el canje (de 1 a 365) |

### Canjear

`POST /rewards/catalog/:id/redeem` revisa, con la cuenta y el premio bloqueados (`lockMode`), dentro de
una transacción:

- el módulo encendido;
- el cliente con correo confirmado;
- el premio activo y vigente, y para VIP si es `vipOnly`;
- el stock y el límite por cliente;
- el saldo, después de aplicar el vencimiento.

Si todo da, descuenta los puntos (movimiento `redeemed`), baja el stock y crea el `RewardVoucher`.

### El vale

`RewardVoucher` guarda:

- su `code` único, de 8 caracteres;
- el cliente y el premio;
- **una copia del premio** (`name`, `type`, `amountCents`, `percent`, `maxDiscountCents`,
  `minPurchaseCents`, `productId`, `quantity`): editar el premio no cambia los vales ya dados;
- `pointsSpent`, `createdAt` y `expiresAt`;
- su `status`.

| `status` | Cuándo |
|---|---|
| `available` | Recién canjeado; también al cancelarse el pedido que lo usó, si no venció |
| `used` | En un pedido (`order` y `usedAt`) o entregado en tienda (`deliveredBy` y `usedAt`) |
| `expired` | Pasó `expiresAt` sin usarse; se marca al leerlo. Los puntos no vuelven |
| `cancelled` | Lo anuló el personal con motivo (`cancelReason`); los puntos vuelven (`refunded`) |

**Si se cancela el pedido que usó el vale:** vuelve a `available`; si para entonces ya venció, se
devuelven sus puntos (`refunded`) y queda `cancelled`.

### El vale en el pedido

- **La cotización.** `POST /orders/quote` devuelve:
  - `vouchers`: los vales `available` del cliente que sirven para ese carrito;
  - `pointsEstimate`: los puntos que daría, calculados en el servidor.

  Recibe además `voucherId`, opcional.
- **El cobro,** después de las promociones, sobre la suma de las líneas:
  - **`discountFixed`:** `min(amountCents, suma)`;
  - **`discountPercent`:** `floor(suma × percent / 100)`, con el tope.
- **El producto gratis.** `freeProduct` agrega una línea de regalo (`isGift`, `fromReward`) si el producto
  está activo y alcanza el stock, contando lo que ya lleva el carrito. Si no alcanza, la cotización lo
  dice y el vale no se aplica.
- **Al pedir.** `POST /orders` recibe `voucherId`. Dentro de la transacción del pedido, la reserva
  (`VoucherBenefits.use`) vuelve a revisar el vale con la fila bloqueada y lo pasa a `used`. Un vale por
  pedido.
- **Lo que guarda el pedido:** `rewardDiscountCents` (incluido en `discountCents`) y
  `rewardVoucherName`, una copia para el ticket y el panel.

### Entregar un premio en tienda

- **El personal busca el vale:** `GET /rewards/vouchers/by-code/:code`, con el código normalizado como el
  de recojo (mayúsculas y sin espacios). Ve el premio, el cliente y el estado.
- **Lo entrega:** `POST /rewards/vouchers/:id/deliver` lo pasa a `used`, con quién y cuándo. Solo vale
  para `inStorePrize` en estado `available`.

## Las pantallas

### La tienda

- **"Mis recompensas"** (`/recompensas`, con cuenta y con el módulo encendido), desde "Mi cuenta" y desde
  el menú:
  - el saldo y el aviso de vencimiento;
  - el catálogo: filas en el teléfono y tarjetas en escritorio, con la foto, el nombre y el costo. Abajo,
    "Canjear" si alcanza o "Te faltan 120 puntos" si no; y "Agotado" o "Solo VIP" cuando corresponde;
  - "Mis vales": los disponibles con su código y su vencimiento ("Vence en 3 días" desde 3 días antes);
    después, los usados y los vencidos;
  - el historial de movimientos, de a 20, con "Ver más";
  - el código para invitar, con "Copiar", y el campo para escribir el de quien te invitó, mientras se
    pueda.
- **Al canjear,** se pide confirmar ("Canjear Mandil Neil's por 500 puntos").
- **El carrito:**
  - en el ticket, "Usar un vale" abre la lista de los que sirven, y el descuento va en su propia línea
    ("Vale: S/ 10 menos");
  - debajo del total: "Con este pedido ganas unos 45 puntos al recibirlo".
- **Mis pedidos:** en el detalle de un pedido entregado, "Ganaste 45 puntos".
- **Crear la cuenta:** "Código de invitación (opcional)".
- **El aviso push:** "Ganaste 45 puntos con tu pedido N.º 1024", desde `rewards`.

### El panel: la sección "Recompensas"

Con `rewards.view`, en el menú del panel:

| Pestaña | Contenido | Permiso para cambiar |
|---|---|---|
| Resumen | Puntos dados, canjeados y vencidos en el mes; vales disponibles; los 5 premios más canjeados | — |
| Reglas | La lista con su interruptor; el formulario cambia sus campos según el tipo | `rewards.manage` |
| Catálogo | Los premios con stock y canjes; el formulario, con la foto como en categorías | `rewards.manage` |
| Clientes | Buscar por nombre o correo; saldo, historial y vales. "Dar o quitar puntos" y "Anular vale", con motivo | `rewards.manage` |
| Entregar vale | Escribir el código, ver el premio y el cliente, y "Marcar entregado" | `rewards.deliver` |
| Configuración | Encender el módulo, los meses de inactividad, el multiplicador VIP y el nombre de los puntos | `rewards.manage` |

Además, el detalle de un pedido en el panel muestra el vale que usó y los puntos que dio.

### Permisos

Se agregan al enum `Permission`, cada uno con su fila en `route_permissions_test.dart`. El rol
Administrador los recibe solo:

- `rewardsView` (`rewards.view`): ver el resumen, los clientes, sus saldos y sus vales;
- `rewardsDeliver` (`rewards.deliver`): buscar y entregar vales de premios en tienda;
- `rewardsManage` (`rewards.manage`): reglas, catálogo, configuración, ajustes de puntos y anular vales.

## Arquitectura

### El dominio `lib/src/rewards/`

Tiene sus modelos, su servicio y sus rutas. Se conecta con los demás solo por interfaces que llegan por
constructor desde `server.dart`:

| Interfaz | Vive en | La implementa | Para qué |
|---|---|---|---|
| `VoucherBenefits` | `orders/` | `DbVoucherBenefits` | Los vales que sirven para un carrito y usarlos al pedir, en la misma transacción |
| `OrderEvents` | `orders/` | `RewardsOrderEvents` | `delivered` acredita los puntos y devuelve cuántos; `cancelled` libera el vale |
| `AccountEvents` | `users/` | `RewardsAccountEvents` | Crear la cuenta y completarla dan los hitos |

- **Los puntos ganados.** `OrderEvents.delivered` devuelve los puntos acreditados y `OrdersService` los
  guarda en `Order.pointsEarned`. Así pedidos no lee tablas de `rewards`.
- **Las demás dependencias.** `rewards` usa `push/` (infraestructura compartida) para su aviso, y lee los
  VIP por una interfaz, `VipStatus`, que implementa `vip`.

### Modelos nuevos (`.spy.yaml`)

- `RewardSettings`, `RewardRule` (con el enum `RewardRuleType` y el enum `RewardMilestone`);
- `RewardAccount`, una por cliente. Se crea la primera vez que hace falta: al abrir "Mis recompensas",
  al acreditar o al registrar un referido.
  - `user`, único;
  - `balance`;
  - `lastActivityAt`;
  - `referralCode`, único;
  - `referredBy`;
  - `milestonesGranted`, para no repetir hitos;
- `RewardPointEntry`:
  - `user` y `points`;
  - `kind`: `earned`, `redeemed`, `expired`, `adjusted` o `refunded`;
  - `rule`, `orderId`, `voucher`, `staffEmail` y `reason`;
  - `idempotencyKey`, único: `order:<id>`, `milestone:<hito>:<cliente>`, `referral:<invitado>:<rol>`;
  - `createdAt`;
- `RewardItem` (con el enum `RewardItemType`) y `RewardVoucher` (con el enum `RewardVoucherStatus`).

En pedidos se agregan:

- a `Order`: `rewardDiscountCents` (con 0 por defecto), `rewardVoucherName` y `pointsEarned`;
- a `OrderItem`: `fromReward` (con false por defecto).

Una migración por PR.

### Rutas REST

**Del cliente** (con cuenta):

- `GET /rewards/me`: devuelve
  - `enabled`, `pointsName`;
  - `balance` y `expiresAt`;
  - `referralCode`, `canSetReferrer`;
  - `vipMultiplier`.
- `GET /rewards/me/entries?page=`;
- `POST /rewards/me/referrer` (`{code}`);
- `GET /rewards/catalog` (con `missingPoints`, `soldOut` y `vipOnly` por premio);
- `POST /rewards/catalog/:id/redeem`;
- `GET /rewards/me/vouchers?status=`.

**Del panel:**

- `GET` y `PATCH /rewards/settings`: ver y manage;
- `GET` y `POST /rewards/rules`, `PATCH` y `DELETE /rewards/rules/:id`: manage. Borrar solo si no dio
  puntos; si no, se apaga;
- `GET` y `POST /rewards/items`, `PATCH /rewards/items/:id`, `PUT` y `DELETE /rewards/items/:id/image`:
  manage;
- `GET /rewards/customers?search=` y `GET /rewards/customers/:userId`: view;
- `POST /rewards/customers/:userId/adjustments`: manage;
- `POST /rewards/vouchers/:id/cancel`: manage;
- `GET /rewards/vouchers/by-code/:code` y `POST /rewards/vouchers/:id/deliver`: deliver;
- `GET /rewards/summary`: view.

**Cambios en pedidos:**

- `POST /orders/quote` y `POST /orders` reciben `voucherId`;
- la cotización devuelve `vouchers` y `pointsEstimate`;
- el JSON del pedido suma `rewardDiscountCents`, `rewardVoucherName` y `pointsEarned`.

### La app

- `lib/rewards/`: modelos, repositorios (interfaz e implementación HTTP) y providers.
- `lib/features/rewards/`: "Mis recompensas" y sus piezas.
- `lib/features/admin/rewards/`: la sección del panel.
- Las rutas en `router/routes.dart`, y la protección en `route_guard.dart`.

## Errores y casos límite

- **Bloqueos:**
  - canjear, ajustar y acreditar bloquean la `RewardAccount`;
  - canjear también bloquea el `RewardItem`, por el stock;
  - usar un vale al pedir bloquea el `RewardVoucher`.
- **Repetir no duplica.** Un pedido entregado que se procesa dos veces no acredita dos veces: el
  `idempotencyKey` es único, y el segundo intento no hace nada.
- **Los mensajes:**
  - 409 "No te alcanzan los puntos: te faltan 120";
  - 409 "Este premio se agotó";
  - 409 "Ya canjeaste este premio el máximo de veces";
  - 400 si el vale no sirve para el pedido, con el porqué ("Compra mínima S/ 50", "Este vale venció").
- **Con el módulo apagado:**
  - las rutas del cliente responden `enabled: false` y no dejan canjear;
  - los vales ya dados se pueden usar hasta vencer;
  - el panel sigue funcionando.
- **Un producto gratis** dado de baja o sin stock al pedir hace que el vale no se aplique; el vale queda
  disponible.
- **Al borrar un producto o una categoría** que usa una regla o un premio: lo impide la base, con
  `onDelete=Restrict`.

## Tests

- **Servidor, unitarios:**
  - el cálculo: varias compras, extras por unidad y por monto, la campaña más alta, el VIP y el redondeo;
  - el vencimiento por inactividad;
  - el descuento de cada tipo de vale, con los topes.
- **Servidor, integración (PostgreSQL),** por ruta y con su fila de permisos:
  - acreditar una sola vez;
  - los tres hitos;
  - el referido (y sus rechazos);
  - el ajuste, que no deja el saldo negativo;
  - el vencimiento;
  - dos canjes a la vez sin pasar el saldo ni el stock;
  - el límite por cliente;
  - el vale en la cotización y en el pedido;
  - el pedido cancelado devuelve el vale;
  - el vale vencido;
  - entregar y anular.
- **App:**
  - "Mis recompensas", con su catálogo, canje, vales e historial;
  - el código para invitar;
  - el vale en el carrito;
  - "Ganaste N puntos";
  - cada pestaña del panel y sus permisos;
  - cada pieza nueva en claro y oscuro, a 320 y 390 px y con el texto al 130 %.

## Entrega

1. **PR "Recompensas: puntos"** (`feature/recompensas-puntos`):
   - configuración, reglas y libro de movimientos;
   - ganar por compras, hitos y referidos;
   - ajustes del personal y vencimiento;
   - `pointsEstimate` y `pointsEarned`;
   - en la tienda, "Mis recompensas" con el saldo, el historial y el código para invitar;
   - en el panel, Resumen, Reglas, Clientes (con los ajustes) y Configuración.
2. **PR "Recompensas: canjes"** (`feature/recompensas-canjes`):
   - catálogo y vales;
   - el vale en el carrito y en el pedido;
   - Entregar vale y anular;
   - en la tienda, el catálogo y "Mis vales".

Cada PR lleva:

- su migración, aplicada en la base de desarrollo y revisada con `psql`;
- `serverpod generate`;
- la documentación: `docs/ARQUITECTURA_Y_ROADMAP.md`, los README del servidor y de la app, y `DEMO.md`.

El seed suma una configuración encendida, reglas y premios de ejemplo:

- 10 puntos por cada S/ 100;
- el primer pedido da 50 puntos;
- un referido da 100 puntos a cada uno;
- S/ 10 menos por 100 puntos;
- una mayonesa de 1 kg por 150 puntos;
- un mandil por 300 puntos.

## Fuera de alcance

- **El envío gratis:** necesita que la tienda cobre delivery primero.
- **Los niveles** (Bronce, Plata, Oro).
- **Avisos programados:** el recordatorio push antes de vencer y el de vales por vencer. Necesitan una
  tarea programada, y el servidor no tiene ninguna.
- **Devoluciones parciales** de un pedido entregado: no existen en la plataforma.
- **Puntos automáticos por acciones fuera de la app** (reseñas, redes): se dan a mano desde el panel.

## Riesgos

- **El cobro.** El paso del vale se suma al cobro de los pedidos, que ya combina promociones y códigos. Los
  tests de pedidos existentes tienen que seguir en verde, y los nuevos cubren el orden: primero las
  promociones y los códigos, después el vale.
- **Las fechas.** El vencimiento depende de `lastActivityAt` y de los días de la tienda: los tests fijan
  el reloj, como en promociones.
- **El fraude interno.** Los ajustes del personal son lo más delicado: piden `rewards.manage`, motivo y
  quedan en la bitácora.

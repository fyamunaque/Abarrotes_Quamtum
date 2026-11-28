# Direcciones guardadas y envío acordado con la tienda: especificación

Reemplaza a `2026-11-15-direcciones-y-delivery-design.md`, que cobraba el envío solo con la tarifa por
km. El cliente de la tienda pidió que el envío lo ponga un trabajador.

## Qué se busca

- **El cliente guarda sus direcciones,** como en las apps de entregas (Rappi, PedidosYa, Uber Eats), y
  elige una al pedir.
- **El trabajador pone el costo del envío** de cada pedido a domicilio, después de ver la dirección en
  Google Maps y qué tan lejos queda de la tienda.
- **El cliente decide:** acepta ese costo, lo negocia, cancela el pedido o lo pasa a recojo.
- **El administrador edita una tarifa por km,** que sirve como estimado para el cliente y como
  sugerencia para el trabajador.

## Decisiones

| Tema | Decisión |
|---|---|
| Quién pone el envío | El trabajador, en cada pedido a domicilio. La tarifa por km solo estima y sugiere |
| Cómo ve la distancia | "Ver en Maps" abre Google Maps con la ruta de la tienda a la dirección: un enlace, sin clave ni cuenta |
| Lo que ve el cliente antes de pedir | Con ubicación en la dirección, un estimado con la tarifa por km ("lo confirma la tienda"); sin ubicación, "lo calcula la tienda" |
| La respuesta del cliente | Siempre la da, aunque el costo sea igual o menor al estimado, o S/ 0: aceptar, negociar, cancelar o recoger |
| Negociar | El cliente propone un monto (con un comentario opcional), hasta 3 veces; la tienda acepta ese monto o propone otro |
| Sin respuesta | El pedido espera; el panel muestra hace cuánto, y el trabajador puede cancelarlo con un motivo |
| Estados del pedido | El enum no cambia: todo pasa en `pendingConfirmation`, con un estado aparte para el envío. La tienda no confirma sin el envío aceptado |
| Avisos | Push al cliente cuando la tienda propone o acepta su propuesta; la tienda lo ve en el panel |
| Entrega | Dos PR encadenados sobre `feature/recompensas-canjes`: primero las direcciones, después el envío acordado |

## Las direcciones guardadas

### Qué guarda cada una

`CustomerAddress` (dominio `users`):

| Campo | Qué es |
|---|---|
| `kind` | `home` (Casa), `work` (Trabajo) u `other` (Otra) |
| `name` | Solo en `other`, y obligatorio ahí: un nombre propio, hasta 30 caracteres ("Casa de mamá") |
| `line` | La calle y el número, hasta 120 caracteres. Obligatoria |
| `details` | Departamento, piso o interior, hasta 60 caracteres. Opcional |
| `reference` | Cómo encontrarla, hasta 120 caracteres ("Portón verde, frente al parque"). Opcional |
| `latitude`, `longitude` | La ubicación, opcional: las dos juntas o ninguna. Se guarda con "Usar mi ubicación actual", estando ahí |
| `isDefault` | La principal: la que el carrito elige primero. Siempre hay exactamente una si hay alguna |

- **Hasta 10 por cliente.** La 11.ª es 409 "Ya tienes 10 direcciones: borra una para agregar otra".
- **La primera** queda como principal; marcar otra desmarca la anterior; borrar la principal pasa la
  marca a la más nueva.
- **La dirección de antes:** `User.address` (un texto que hoy solo llena el seed) pasa a la libreta
  como "Casa" la primera vez que el cliente abre sus direcciones sin tener ninguna, y queda en null.

### Dónde se usan

- **Mi cuenta › Mis direcciones** (`/mis-direcciones`): la lista con el ícono de su tipo, la
  dirección, el detalle y "Ubicación guardada" o "Sin ubicación". "Agregar dirección" y, en cada una,
  "Editar", "Borrar" y "Marcar como principal".
- **El formulario:** el tipo, el nombre si es Otra, la dirección, el detalle, la referencia y "Usar mi
  ubicación actual". Sin permiso o sin GPS, lo dice ("No pudimos leer tu ubicación: revisa el permiso
  de ubicación") y la dirección se guarda igual.
- **En el carrito, con "Entrega a domicilio":** en lugar del campo de texto, una tarjeta con la
  dirección elegida ("Casa · Av. Arequipa 123, dpto 402") y **Cambiar**, que abre la lista con
  "Agregar dirección". Se elige primero la principal; sin direcciones, el formulario aparece en el
  carrito y la dirección queda guardada.
- **El pedido guarda una copia:** la dirección, el detalle, la referencia, el nombre de su tipo y la
  ubicación. Editarla o borrarla después no cambia los pedidos hechos.

## La configuración del delivery

En el panel, **Tienda** (`store.manage`), una sección "Delivery". Se guarda en `StoreSettings`
(dominio `store`):

| Campo | Qué es |
|---|---|
| `latitude`, `longitude` | La ubicación de la tienda: "Usar la ubicación de este dispositivo" o pegar las coordenadas que da Google Maps (`-12.0853, -77.0346`). Es el origen de "Ver en Maps" y de las distancias |
| `deliveryBaseCents` | La tarifa base, de S/ 0 a S/ 100 |
| `deliveryPerKmCents` | Lo que suma cada km, de S/ 0 a S/ 50 |
| `deliveryRoadFactorPercent` | El ajuste por calles: 130 por defecto (1 km en línea recta cuenta como 1.3), de 100 a 300 |
| `deliveryZoneMeters` | La zona habitual, opcional, de 0.5 a 50 km (en el panel, en km con un decimal). Fuera de ella, el ticket avisa pero deja pedir |
| `freeDeliveryFromCents` | Desde este monto, el estimado es gratis. Opcional |

La sección muestra una vista previa con lo que está en el formulario: "A 3 km: S/ 6.90".

### El estimado

Una función pura (`orders/delivery_estimate.dart`), con la ubicación de la tienda y la de la
dirección:

1. **La distancia:** en línea recta (fórmula del haversine), por `deliveryRoadFactorPercent`.
2. **El estimado:** `deliveryBaseCents` + km × `deliveryPerKmCents`, redondeado hacia arriba a 10
   céntimos.
3. **Gratis** si lo que se paga por los productos (después de promociones y vale) llega a
   `freeDeliveryFromCents`.
4. **Fuera de la zona** si la distancia pasa `deliveryZoneMeters`.

Sin la ubicación de la tienda o de la dirección, o sin tarifa (base y por km en 0), no hay estimado.
El mismo cálculo da la sugerencia del trabajador.

## El envío de un pedido

### Sus estados

`Order.deliveryFeeStatus` (`DeliveryFeeStatus`):

| Estado | Cuándo |
|---|---|
| `notNeeded` | Recojo en tienda, los pedidos de antes y los de una app que manda la dirección en texto |
| `toQuote` | Un pedido a domicilio recién hecho: la tienda tiene que poner el envío |
| `waitingCustomer` | La tienda propuso un costo y espera la respuesta del cliente |
| `customerCountered` | El cliente propuso otro monto y espera la respuesta de la tienda |
| `accepted` | El cliente aceptó la propuesta de la tienda, o la tienda aceptó la del cliente |

El pedido sigue en `pendingConfirmation` mientras el envío no está aceptado. Confirmar un pedido a
domicilio sin el envío aceptado es 400 "El cliente todavía no aceptó el envío".

### El recorrido

1. **El cliente pide** con una dirección guardada (`addressId`). El ticket muestra el estimado
   ("Envío estimado: S/ 6.20 · lo confirma la tienda") o "Envío: lo calcula la tienda al recibir tu
   pedido"; fuera de la zona, "Estás fuera de nuestra zona habitual: la tienda te dirá si llega y
   cuánto cuesta". El total del ticket suma el estimado si lo hay, como "Total estimado". El pedido
   guarda el estimado y queda en `toQuote`; su total todavía no suma envío.
2. **El trabajador propone** desde el detalle del pedido: ve la dirección completa, "Ver en Maps" y,
   si hay estimado, "A 3.2 km · sugerido S/ 6.20". Escribe el costo (de S/ 0 a S/ 200) y toca
   "Enviar al cliente": el envío pasa a `waitingCustomer` y el cliente recibe el aviso "El envío de
   tu pedido N.º 1024 cuesta S/ 6.20: ábrelo para responder". Mientras el cliente no responde, el
   trabajador puede mandar otra propuesta, que reemplaza a la anterior.
3. **El cliente responde** en Mis pedidos, con la propuesta a la vista:
   - **Aceptar:** el envío queda `accepted`, se suma al total (`deliveryFeeCents`) y la tienda ya
     puede confirmar el pedido.
   - **Negociar:** propone un monto menor al de la tienda, con un comentario opcional de hasta 140
     caracteres: el envío pasa a `customerCountered`. Hasta 3 veces por pedido ("Te quedan 2
     propuestas"); después solo puede aceptar, cancelar o recoger.
   - **Cancelar:** el pedido se cancela con el motivo "No aceptaste el envío", y vuelven el stock,
     el vale y los usos de los códigos, como en cualquier cancelación.
   - **Recoger en tienda:** el pedido pasa a recojo (`pickup`), con su código de recojo y sin envío
     (`notNeeded`), y sigue el camino del recojo.
4. **La tienda contesta una contrapropuesta:** "Aceptar S/ 5.00" deja el envío `accepted` con ese
   monto (y el cliente recibe "La tienda aceptó tu propuesta: el envío queda en S/ 5.00"), o propone
   otro costo como en el paso 2. Mientras espera esa respuesta, el cliente también puede cancelar o
   pasar a recojo.

### Sin respuesta

El pedido espera. La lista de pedidos del panel muestra el estado del envío ("Envío por calcular",
"Esperando al cliente hace 25 min", "El cliente propone S/ 5.00"). El trabajador puede cancelar el
pedido como hoy, ahora con un motivo opcional ("El cliente no respondió"), que el cliente ve en Mis
pedidos.

### El historial

Cada propuesta queda en `DeliveryFeeOffer`: quién la hizo (la tienda o el cliente), el monto, el
comentario y la hora. El cliente y el personal ven el ida y vuelta en el detalle del pedido ("Tienda:
S/ 6.20 · Tú: S/ 5.00, 'vivo a 5 cuadras' · Tienda: S/ 5.50").

### Lo que no toca el envío

- **Los puntos de recompensas** se calculan con el total menos el envío.
- **Los vales, los códigos y las promociones** no descuentan el envío.

## Lo que ve cada uno

### El cliente

- **El carrito:** la tarjeta de la dirección y el estimado o "lo calcula la tienda", según el punto 1
  del recorrido.
- **Mis pedidos:** en el pedido, el estado del envío ("La tienda está calculando tu envío", "Envío:
  S/ 6.20 — responde para seguir", "Esperando a la tienda", "Envío: S/ 5.00"), los botones
  **Aceptar**, **Negociar**, **Cancelar pedido** y **Recoger en tienda** cuando le toca, y el
  historial.
- **Mientras el envío no esté aceptado,** el total dice "S/ 64.56 + envío por confirmar".

### El personal

- **La lista de pedidos:** la etiqueta del estado del envío en los pedidos a domicilio.
- **El detalle del pedido** (`orders.view` para ver, `orders.updateStatus` para proponer y aceptar):
  - la dirección con su detalle, su referencia y "Ver en Maps";
  - el estimado y la sugerencia ("A 3.2 km · sugerido S/ 6.20"), si los hay;
  - el campo del costo con "Enviar al cliente", o "Aceptar S/ 5.00" ante una contrapropuesta;
  - el historial;
  - "Confirmar" desactivado, con "Falta que el cliente acepte el envío", hasta que esté aceptado.
- **"Ver en Maps":**
  - con la ubicación de la tienda, la ruta
    `https://www.google.com/maps/dir/?api=1&origin=<tienda>&destination=<dirección>`, donde la
    dirección va como coordenadas si las tiene o como texto;
  - sin la ubicación de la tienda, la búsqueda `https://www.google.com/maps/search/?api=1&query=<dirección>`.

## Arquitectura

### Por dominio

- **`users`:** `CustomerAddress` (con el enum `AddressKind`), `AddressBookService` y sus rutas.
- **`store`:** los campos de delivery de `StoreSettings` en las rutas que ya existen.
- **`orders`:**
  - el estado del envío, `DeliveryFeeOffer` y `DeliveryFeeService` (proponer, aceptar, negociar,
    rechazar);
  - la función pura del estimado;
  - dos interfaces, implementadas en los otros dominios e inyectadas en `server.dart` como los
    vales: `DeliveryAddresses` (la dirección de un cliente, con su dueño revisado; implementada en
    `users`) y `DeliveryRates` (la configuración; implementada en `store`).
- **`rewards`:** los puntos sin el envío.
- **El push:** los dos avisos nuevos van por el notificador de pedidos que ya existe.

### Modelos (`.spy.yaml`)

- **Nuevos:** `CustomerAddress` y `AddressKind` (PR 1); `DeliveryFeeOffer` y `DeliveryFeeStatus`
  (PR 2).
- **`StoreSettings`:** `latitude`, `longitude` (PR 1); `deliveryBaseCents` (0),
  `deliveryPerKmCents` (0), `deliveryRoadFactorPercent` (130), `deliveryZoneMeters`,
  `freeDeliveryFromCents` (PR 2).
- **`Order`:**
  - en el PR 1: `deliveryAddressLabel`, `deliveryDetails`, `deliveryReference`,
    `deliveryLatitude`, `deliveryLongitude`;
  - en el PR 2: `deliveryFeeStatus` (`notNeeded`), `deliveryFeeCents` (0, en el total al
    aceptarse), `deliveryFeeEstimateCents`, `deliveryDistanceMeters` y `cancelReason`.

Una migración por PR.

### Rutas REST

**Las direcciones** (con cuenta): `GET`, `POST /users/me/addresses`; `PATCH` (con `isDefault: true`,
la marca como principal) y `DELETE /users/me/addresses/:id`.

**Los pedidos:**

- `POST /orders/quote` recibe `addressId` (opcional; sin él, la principal) y devuelve `delivery`:
  `{estimate, distanceKm, outsideZone}`, en null lo que no se sabe.
- `POST /orders` recibe `addressId` en lugar de `deliveryAddress`. Una app anterior que manda
  `deliveryAddress` en texto sigue funcionando, con el envío `notNeeded`.
- **Del personal** (`orders.updateStatus`):
  - `POST /orders/:id/delivery-fee` (`{amount}`): proponer;
  - `POST /orders/:id/delivery-fee/accept-counter` (`{offerId}`).
- **Del cliente** (el dueño del pedido):
  - `POST /orders/:id/delivery-fee/accept` (`{offerId}`);
  - `POST /orders/:id/delivery-fee/counter` (`{offerId, amount, comment}`);
  - `POST /orders/:id/delivery-fee/reject` (`{offerId, then: "cancel" | "pickup"}`).
- `PATCH /orders/:id/status` acepta `cancelReason` al cancelar (de 5 a 200 caracteres, opcional).
- El JSON del pedido suma la copia de la dirección, `deliveryFeeStatus`, `deliveryFee`,
  `deliveryFeeEstimate`, `deliveryFeeOffers` (`[{id, fromCustomer, amount, comment, createdAt}]`),
  `counterOffersLeft` y `cancelReason`; el del personal, además, `deliveryLocation` y
  `deliveryDistanceKm`.

**La tienda:** `GET` y `PATCH /store` suman `latitude`, `longitude` y los campos de delivery (montos
en soles, la zona en km).

### La app

- **La ubicación:** detrás de un `LocationRepository` (paquete `geolocator`, Android y web), con una
  versión falsa en los tests; en Android, los permisos `ACCESS_FINE_LOCATION` y
  `ACCESS_COARSE_LOCATION`.
- **Abrir Maps:** detrás de un `ExternalLinks` (paquete `url_launcher`), con una versión falsa que
  guarda el enlace.
- **Las direcciones:** `lib/addresses/` y `lib/features/addresses/`.
- **El envío:** los botones del cliente en el detalle de Mis pedidos; los del personal en el detalle
  del pedido del panel; el historial en un widget que usan los dos.

## Errores y casos límite

- **Una respuesta a una propuesta vieja** (la tienda mandó otra mientras el cliente decidía, o el
  cliente ya respondió en otro teléfono) es 409 "La tienda cambió el costo: revísalo" o "Ya
  respondiste esta propuesta". Toda acción sobre el envío bloquea la fila del pedido.
- **Una acción que no corresponde al estado** (aceptar sin propuesta, negociar sin propuestas
  restantes, proponer en un pedido confirmado o de recojo) es 409 con el porqué.
- **Negociar un monto igual o mayor** al de la tienda es 400 "Propón un monto menor a S/ 6.20".
- **Una dirección borrada o de otro cliente** al pedir es 400 "Esa dirección ya no existe" (la ajena
  se trata como no encontrada).
- **Pasar a recojo** necesita un código de recojo libre, como al pedir con recojo.
- **Cancelar** desde el rechazo usa la misma cancelación de siempre: devuelve el stock, el vale y los
  usos de los códigos, y avisa por push como cualquier cambio de estado.
- **En la web,** el navegador solo da la ubicación en una página con HTTPS (o en `localhost`).

## Tests

- **Servidor, unitarios:** el estimado (redondeo, ajuste por calles, zona, gratis, sin ubicaciones).
- **Servidor, integración:**
  - las direcciones: crear, principal, borrar la principal, el máximo de 10 (también dos altas a la
    vez), la de otro cliente y "Casa" desde `User.address`;
  - el pedido con la dirección guardada y su copia; una app anterior con la dirección en texto;
  - el envío:
    - cada transición y sus 409;
    - las 3 contrapropuestas;
    - la propuesta reemplazada;
    - las respuestas cruzadas;
    - aceptar suma al total;
    - no confirmar sin aceptar;
    - cancelar devuelve el stock y el vale;
    - recoger genera el código;
    - los avisos push;
    - los puntos sin el envío;
  - la Tienda con su configuración y sus validaciones; las filas de permisos.
- **App:**
  - Mis direcciones, con un GPS falso y sin permiso;
  - el carrito con la tarjeta, el estimado, "lo calcula la tienda" y fuera de zona;
  - Mis pedidos con Aceptar, Negociar, Cancelar y Recoger, y el historial;
  - el panel: proponer, aceptar la contrapropuesta, "Ver en Maps" con el enlace correcto, la
    etiqueta en la lista y "Confirmar" desactivado;
  - la Tienda con la sección Delivery y su vista previa;
  - en oscuro, a 320 px y con el texto al 130 %.

## Entrega

Dos PR encadenados sobre `feature/recompensas-canjes`:

1. **`feature/direcciones` — Las direcciones:**
   - la libreta (modelo, rutas, pantallas);
   - "Casa" desde la dirección de antes;
   - el carrito con la dirección guardada;
   - el pedido con su copia;
   - la ubicación de la tienda en el panel;
   - "Ver en Maps" en el detalle del pedido.
2. **`feature/envio-acordado` — El envío acordado:**
   - la tarifa por km y el estimado;
   - el estado del envío y su historial;
   - proponer, aceptar, negociar, cancelar y recoger;
   - los avisos;
   - la regla de confirmación;
   - el motivo de cancelación;
   - los puntos sin el envío.

Cada PR con su migración, sus tests, la documentación (`docs/ARQUITECTURA_Y_ROADMAP.md`, los README
del servidor y de la app y `docs/DEMO.md`) y el seed: el cliente de ejemplo con "Casa" y "Trabajo" con
ubicación, y la tienda con su ubicación y una tarifa de ejemplo (S/ 3.00 + S/ 1.00 por km, zona de 7
km, gratis desde S/ 100).

## Fuera de alcance

- **Un mapa dentro de la app** para marcar la dirección o ver la ruta: necesita un proveedor de mapas.
- **Leer la distancia por calles automáticamente:** necesita un servicio de rutas. La lee el
  trabajador en Maps.
- **Un aviso push al personal** cuando el cliente responde: hoy el push es solo para clientes.
- **Cancelar solo un pedido sin respuesta:** necesita una tarea programada.
- **Que el cliente cancele un pedido por su cuenta,** fuera del rechazo del envío.
- **El envío gratis como premio de recompensas.**

## Riesgos

- **Más pasos antes de confirmar:** cada pedido a domicilio espera dos respuestas (la de la tienda y
  la del cliente). El estimado reduce los rechazos, y el panel muestra qué pedidos esperan.
- **Clientes que no responden** dejan su stock apartado hasta que la tienda los cancela.
- **La ubicación es un dato personal:** se guarda solo en las direcciones del cliente y en la copia
  del pedido, y la ve solo el personal con `orders.view`.

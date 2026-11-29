# Imágenes de los banners con una URL — diseño

## Para qué

Que la imagen de un banner también se pueda poner pegando una URL, como ya se hace con productos,
categorías y premios. La imagen la sirve otro sitio: el servidor no la guarda ni la manda a cada
persona que abre la portada, y no se satura. Subir la imagen sigue funcionando igual.

## Qué cambia

- **Formulario del banner (panel, web y Android):** debajo de cada imagen, su campo para pegar
  la URL: "O pega la URL de la imagen de escritorio (opcional)" y "O pega la URL de la imagen de
  teléfono (opcional)" (cada uno dice cuál es, para que un lector de pantalla no lea dos campos
  iguales). Misma validación que en categorías (`validateImageUrl`: `http(s)`, hasta 2000
  caracteres), y la URL se guarda sin espacios alrededor.
  - La vista previa del marco muestra la URL pegada, para ver al tiro si el enlace no es una
    imagen: si no carga, el marco dice "No se pudo cargar la imagen".
  - Pegar una URL reemplaza la imagen elegida para subir; subir una imagen borra la URL.
  - "Quitar" deja el marco sin imagen y borra la URL.
  - Un banner que ya tiene una URL la muestra en el campo; vaciar el campo quita esa imagen.
  - Una URL de escritorio cuenta como imagen de escritorio: deja activar el banner, y el aviso
    del interruptor pasa a ser "Sube la imagen de escritorio o pega su URL para activarlo".
- **Servidor:** `POST /banners` y `PATCH /banners/:id` aceptan `desktopImage` y `phoneImage`
  opcionales: una URL `http(s)` externa de hasta 2000 caracteres (`InputReader.url`). Si no
  vienen, la imagen queda como está. Quitar una imagen sigue siendo
  `DELETE /banners/:id/image/:variant`, y subirla, `PUT`.
  - Si una URL reemplaza a una imagen subida, el archivo viejo se borra después de guardar.
  - `active: true` en el mismo `PATCH` que pone la URL de escritorio vale.
- **La tienda:** sin cambios. El carrusel ya carga una URL absoluta tal cual
  (`ProductPhoto.resolve`), y si no carga muestra el banner de la marca.
- **Base de datos:** sin migración. `desktopImageUrl` y `phoneImageUrl` ya son texto; solo cambia
  su comentario en `store_banner.spy.yaml` (y `serverpod generate`).

## Fuera de alcance

- Revisar desde el servidor que la URL sea de verdad una imagen, o copiarla: no se descarga nada.
- Pasar a URL las imágenes ya subidas.
- Avisar de enlaces `http://` en la web con HTTPS: es igual que en productos y categorías.

## Enfoques

1. **Las URL van en el body de crear y editar (elegido),** como `imageUrl` en categorías y
   productos. Es un campo más en lo que el formulario ya manda, y el servidor ya sabe validar URL.
2. Una ruta aparte, `PUT /banners/:id/image/:variant` con `{url}` en JSON. Mezcla dos formatos
   en la misma ruta (bytes o JSON) y suma una petición por imagen.
3. Que el servidor descargue la URL y la guarde como si se hubiera subido. Es justo lo contrario
   de lo que se busca: el servidor la seguiría sirviendo.

## Decidido con la persona

- Las dos imágenes aceptan URL, con el mismo patrón de categorías.
- Rama `feature/banners-con-url`, encima de `feature/importar-inventario` (PR #25 de la cadena).

## Queda al implementador

- Los nombres internos del formulario y del repositorio.
- Los textos de error del servidor son los de `InputReader` (`desktopImage debe ser una URL
  http(s)`); para que los campos sean opcionales, `InputReader.url` recibe `required`, como
  `text`.

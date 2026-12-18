# JL Fragrances

Tienda responsive de perfumes con catálogo compartido, panel privado, conversión WebP y compras por WhatsApp (+593 99 325 9309).

## Publicar
1. En Netlify, importar el repositorio `AVJZ30/JL-Fragrances`. El archivo netlify.toml configura public y las funciones automáticamente.
2. En la configuración del sitio, crear la variable de entorno **ADMIN_PASSWORD** con una contraseña única de al menos 12 caracteres; debe estar disponible para Functions. No colocarla en el repositorio.
3. Desplegar (o redesplegar si se cambió la variable). Abrir `/admin/` e ingresar con la contraseña. El catálogo está vacío hasta agregar productos.
4. Las imágenes y los productos se almacenan en Netlify Blobs (sin base de datos externa). Revisar límites y consumo del plan de Netlify.

El cliente no necesita registro. El carrito calcula el subtotal y abre WhatsApp; no realiza pagos ni confirma inventario o envío automáticamente. No hay productos, precios ni stock de ejemplo.

## Uso del administrador
Crear, editar o eliminar productos, indicar nombre, referencia, público, línea (genéricos de 35, 50 o 100 ml o fragancias de inspiración 1:1), tamaño, descripción, precio y promoción opcional. Cada presentación se registra como producto independiente. Los productos anteriores sin línea se mantienen visibles en Todos hasta clasificarlos en el panel. Las fragancias de inspiración no deben presentarse como originales. El precio de oferta debe ser inferior al normal. Las imágenes se reducen a 1400 px y se codifican como WebP. Se aceptan los formatos que pueda decodificar el navegador o Sharp; HEIC y formatos especiales pueden requerir conversión previa. Los archivos no decodificables en el navegador deben pesar menos de 3 MB para intentar conversión en el servidor. Las imágenes animadas se guardan como fotograma estático.

## Desarrollo
`npm install`, `npm test`, `npm run dev` (Netlify CLI). Establecer ADMIN_PASSWORD en el entorno local. La publicación estática sin Functions no permite administrar ni consultar el catálogo.

El administrador usa un token firmado de 8 horas, guardado en sessionStorage, y verificación del lado servidor. Existe un límite de intentos por IP y ventana temporal de 15 minutos (mejor esfuerzo, no un control distribuido atómico). Se recomienda mantenimiento y revisar seguridad antes de operación comercial a gran escala.

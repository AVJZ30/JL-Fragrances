# JL Fragrances

React + Vite + TypeScript, Tailwind CSS, Radix, Lucide y Framer Motion. Catálogo real en el proyecto Supabase `emxokyleepehhxuwtpqa`, almacenamiento WebP, actualización sin recargar y pedidos al WhatsApp +593 99 325 9309.

## Activar el proyecto Supabase (una sola vez)

1. Abre [SQL Editor](https://supabase.com/dashboard/project/emxokyleepehhxuwtpqa/sql/new) de **ese proyecto**.
2. Copia y ejecuta [supabase/setup.sql](supabase/setup.sql). Crea únicamente las tablas `jl_products`, `jl_admins`, el bucket `jl-perfumes`, sus políticas RLS y la publicación Realtime. No borra tablas ni productos existentes.
3. Ve a **Authentication → Users → Add user**, crea la cuenta josue@gmail.com con una contraseña segura, y confirma el correo. En el editor SQL ejecuta [supabase/authorize-admin.sql](supabase/authorize-admin.sql) (ya configurado para josue@gmail.com). Solo los usuarios de `jl_admins` pueden editar o cargar fotos; no hay registro público en el panel.
4. Abre `/admin/` en el sitio y entra con ese correo y contraseña.

La clave publishable ya está configurada en `shared/supabase.mjs`. Nunca coloques una clave secret/service_role en frontend. Los visitantes solo pueden consultar el catálogo público. Los productos e imágenes se guardan en Supabase; el frontend escucha Realtime y verifica cambios cada 15 segundos como respaldo mientras la pestaña está activa.

**Estado de activación:** el proyecto indicado no está autorizado en el conector utilizado durante el desarrollo; ejecuta los SQL como propietario. El código no crea tablas por sí mismo usando la clave pública.

## Limpieza opcional

Si quieres eliminar las tablas anteriores del esquema public, revisa primero [supabase/reset-public-tables.sql](supabase/reset-public-tables.sql). Tiene un interruptor seguro desactivado por defecto. No toca Auth, Storage ni extensiones. Elimina archivos y buckets antiguos desde el panel de Storage, no mediante SQL. Tras limpiar, ejecuta setup.sql y authorize-admin.sql.

## Publicación en Netlify

Importa o redespliega `AVJZ30/JL-Fragrances`. `netlify.toml` compila y publica `dist`. La función `product-image` verifica la sesión y autorización del administrador, convierte las imágenes con Sharp a WebP (máximo 1400 px), y sube al bucket. El navegador intenta comprimir primero; archivos que no puede decodificar pueden pasar al servidor si pesan hasta 3 MB. Algunas variantes de HEIC o formatos no soportados requieren conversión previa; nunca se almacena la versión sin convertir.

El administrador ya no utiliza ADMIN_PASSWORD de Netlify para la nueva base. El antiguo endpoint y sus datos de Netlify Blobs permanecen separados para no eliminar información preexistente; no se migran automáticamente. Si había productos en la base anterior, expórtalos/impórtalos con sus imágenes antes de retirar el sistema anterior.

## Desarrollo local

Node.js 22.12+ y npm.

```sh
npm install
npm run dev
npm run build
npm test
```

Vite muestra 12 perfumes de demostración; para ver datos reales añade `?live=1`. Para probar el panel completo y la función de imágenes en local, ejecuta `npm run netlify`. La versión publicada muestra solo productos reales; la opción `?demo=1` muestra datos ficticios sin pedidos reales.

La tienda permite crear categorías propias y registrar presentaciones libres, precios, ofertas y notas olfativas opcionales. El pago y la entrega se confirman por WhatsApp.

Foto editorial: https://images.unsplash.com/photo-1718466044521-d38654f3ba0a; imágenes de demo generadas e ilustrativas, no son fotos del inventario.

## Categorías administrables y asesor Gemini

Si la base ya fue configurada antes de esta actualización, ejecutar [supabase/catalog-categories.sql](supabase/catalog-categories.sql) una sola vez. No borra productos. No se crean categorías predeterminadas: se gestionan desde **/admin/** y se asignan a cada producto. Eliminar una categoría deja sus productos sin categoría. El catálogo y la portada se sincronizan con los cambios de las tablas.

Para activar «Pregúntale a la IA», configura **GEMINI_API_KEY** en Netlify (scope Functions) desde Google AI Studio. Opcionalmente configura **GEMINI_MODEL** (por defecto gemini-3.5-flash-lite). No guardes una clave de Gemini en el frontend ni GitHub. La función `perfume-advisor` consulta el catálogo real y envía las consultas a Google; tiene limitación básica por IP en memoria, no un límite distribuido persistente; revisar cuotas del proyecto antes de habilitarla públicamente. Sin clave, el chat informa que todavía no está habilitado.

## Ventas y estadísticas
Ejecutar [supabase/sales.sql](supabase/sales.sql) una sola vez para instalaciones existentes. El panel permite registrar y corregir ventas con precio real cobrado, cantidad, fecha y costo unitario opcional. Los registros conservan nombre y precio aunque el producto se edite o elimine. Solo los administradores autorizados pueden leer o cambiar las ventas. El gráfico muestra ingresos por semana del mes actual o por mes del año seleccionado, con fechas de Ecuador; la ganancia bruta solo se calcula cuando se conoce el costo de todas las ventas del período. No es utilidad neta y no descuenta otros gastos. No se registra una venta automáticamente cuando se abre WhatsApp.
El chat guarda las últimas 100 intervenciones en el navegador del usuario (no se sincroniza entre dispositivos); se envía contexto reciente a Gemini, con catálogo actualizado, formato de listas y negritas, y reintento manual ante problemas. El usuario puede borrar la conversación.

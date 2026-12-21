# Operación y publicación

## Estado de entrega

El [juego público](https://www.roblox.com/games/98129017778200/) se publicó desde el proyecto compartido en Studio. Creator Hub confirmó el lanzamiento y la recepción del cuestionario de clasificación. Open Cloud devolvió PUBLIC. La ficha de lanzamiento indica madurez mínima y edades 16+. La ampliación de audiencia depende de los [requisitos de Roblox](https://create.roblox.com/docs/production/publishing/publish-games-and-places).

El lugar compartido es 98129017778200 y su universo es 10791487270. Usa las ofertas de este universo solo en él. Los ensayos locales de Studio mantienen los pagos desactivados.

## Guardado individual en Studio

En este PC se instaló tools/MiningClansLocal.lua en %LOCALAPPDATA%/Roblox/Plugins. Para instalarlo en otro equipo, cierra Studio, ejecuta ` .\tools\install-local.ps1 ` desde la carpeta y vuelve a abrir Studio. El complemento comprueba la marca MiningClansLocalV1 de ServerStorage y se limita al servidor local de prueba. Utiliza [Plugin.GetSetting y SetSetting](https://create.roblox.com/docs/reference/engine/classes/Plugin) y verifica cada escritura leyendo la copia. No se conecta a un servicio externo.

El perfil normal se guarda con la clave MiningClansV1Play seguida del identificador del jugador. La copia anterior añade Previous. La prueba de persistencia usa Check. El archivo del lugar y el ZIP no incluyen tu partida. Evita abrir dos partidas individuales a la vez con la misma cuenta. Las pruebas sin complemento, los usuarios ficticios con identificador negativo y las copias de carga y multijugador son temporales. Los registros auxiliares de jefes e intercambios se simulan en memoria en local. El límite local es de 750 000 bytes antes de codificar. Los datos locales no se transfieren automáticamente al publicar.

## Preparar el entorno

1. Desde **MiningClans_Actual.rbxl**, usa Archivo → Publicar en Roblox como y crea una experiencia privada de ensayo separada. Revisa el propietario y evita sobrescribir otro lugar. Mantén un solo lugar y empieza las pruebas con ocho jugadores como máximo. Ocho es el número de minas, no un límite automático de población.
2. Para ensayar persistencia en Studio, solo en una copia de ese entorno, habilita el acceso de Studio a servicios de API en Seguridad y cambia useTestStore a true en Profiles. Vuelve a compilar la copia. Studio usa el prefijo TEST_ y los servidores publicados usan LIVE_ dentro de cada universo. No habilites Studio contra datos de usuarios reales. Consulta [Data stores](https://create.roblox.com/docs/cloud-services/data-stores).
3. Repite el recorrido dos veces, verifica que se conservan equipo, fichas, inventario, récords y misiones, que no se conserva la geometría y que una segunda carga activa rechaza el acceso. Revisa la salida de servidor y los presupuestos.
4. Para las actualizaciones, abre el lugar compartido de producción y contrasta el ID con el de esta guía antes de publicar. Comprueba los permisos, los productos y la ficha pública. Mantén las pruebas de fallo y los datos de ensayo fuera de producción. Conserva una versión del lugar y una copia de configuración por lanzamiento.

## Compras y restricciones

La configuración de src/shared/Config.luau contiene los IDs de las ofertas comprobadas en Creator Hub. Usa MarketplaceService para mostrar precios reales y solicitar la compra. Los siguientes son los precios base en Robux al configurar las ofertas.

| Ofertas | Precios base |
| --- | --- |
| VIP, grupo, mochila doble, tres acompañantes | 399, 299, 199, 249 |
| Corona, alas, mejor equipo, estela | 49, 79, 99, 49 |
| Lumi, dragón amatista, fénix, titán | 29, 99, 199, 499 |
| 500, 5000, 50 000, 500 000 y 5 000 000 monedas | 5, 15, 49, 149, 449 |
| 2, 10 y 30 fichas | 9, 35, 89 |
| 25, 100 y 400 gemas | 19, 59, 179 |
| Velocidad por 15 minutos | 25 |

Solo Commerce asigna ProcessReceipt. Verifica el comprador y la oferta, persiste derecho e identificador juntos y devuelve PurchaseGranted tras la escritura. Los fallos devuelven NotProcessedYet. Se reconsultan los pases en servidor al comprar. Las mascotas directas son deterministas. Si la colección se llena durante el pago, se guarda un crédito recuperable en la sección de mascotas de Tienda → Robux. El saldo adquirido conserva su procedencia en intercambios. Los huevos con azar requieren fichas ganadas si la política de la cuenta impide usar las compradas. La estela es un pase permanente.

El chat conserva la interfaz y el filtrado de Roblox, con un prefijo VIP verificado. No hay nombres de mina personalizados ni canal de texto alternativo. Consulta [reglas de chat](https://create.roblox.com/docs/chat/guidelines) y [TextChatService](https://create.roblox.com/docs/chat/in-experience-text-chat).

## Datos, respaldo y restauración

- Miners_v2 usa la clave de usuario en texto, esquema versión 2 y un bloqueo de 180 s adquirido mediante UpdateAsync. Se renueva cada 45–65 s. Hay reintentos, guardado de salida y plazo de cierre de 25 s. Un token ajeno o vencido bloquea el escritor. Un fallo de carga nunca autoriza crear un perfil encima del existente.
- Las últimas 200 operaciones económicas ordinarias se conservan con el perfil. Compras, ventas, equipo, mascotas, recompensas reclamadas y ajustes solicitan escritura antes de devolver éxito. La extracción ordinaria espera al autoguardado. Un cierre brusco puede perder cambios pendientes. Las entregas críticas usan escritura antes del acuse. Los recibos y entregas no se purgan. Supervisa el tamaño serializado y migra a un registro particionado antes de acercarte al límite de DataStore. No borres IDs pendientes.
- BossJournal_v1 guarda el reparto y BossMail_v1 los envíos por destinatario. El perfil deduplica por aparición. Un fallo previo a la primera escritura del reparto todavía puede perder el evento si se cierra el servidor. La recuperación reintenta cada 20 s por perfil y cada 90 s para el registro compartido. En producción mide la contención de la clave compartida.
- Antes de un cambio de esquema conserva una copia de seguridad y un inventario de versiones de los almacenes implicados. Para restaurar, retira primero el tráfico de la versión dañada, espera el cierre de sesión y conserva una copia del registro actual. Inspecciona versiones anteriores con ListVersionsAsync y GetVersionAsync en una herramienta autorizada de servidor. Ensaya la migración en el universo de pruebas. Reconcilia recibos, entregas y reservas posteriores a la copia. Escribe mediante UpdateAsync si sigue siendo la versión esperada y no hay bloqueo vigente. Verifica recarga, saldo y unicidad de GUID antes de reabrir. No restaures un solo lado de un intercambio.
- Vigila MC.Load, MC.Open, MC.FirstSale, MC.SaveFailed, MC.Store, MC.RewardsPending, MC.ReceiptPending y MC.Rejected en salida. No se guarda chat. La instrumentación es local, sin panel de analítica ni medición longitudinal de abandono.

## Intercambios

Se admite una oferta por jugador en el mismo servidor. Cada lado puede ofrecer una mascota, monedas, fichas, gemas, un pico, una mochila, minerales, un aspecto de equipo o cargas de velocidad. Se excluyen equipo inicial, objetos equipados, mascotas bloqueadas, pases, Robux y progreso personal. La titularidad y los límites se comprueban en servidor. Las cuentas reales necesitan el permiso IsPaidItemTradingAllowed de Roblox. La prueba local en memoria simula este permiso. Cada cambio anula ambas aceptaciones. Para confirmar hay que revisar las ofertas durante cinco segundos.

Trade_v1 guarda la oferta Prepared. Se guardan primero ambas reservas, luego la decisión Committed o Cancelled. Un compromiso nunca se revierte. Cada perfil procesa una sola vez el débito y el crédito al reconciliar. Mientras falte una decisión legible, no se puede usar el artículo reservado. La recuperación funciona incluso con la interfaz apagada.

Quedan por ensayar los cortes de DataStore en un universo de pruebas con dos cuentas reales. No se han completado compras de pago durante la validación.

## Escalado

Primero mide memoria, fotogramas, latencia y tráfico sostenido. Si ocho espacios dejan de ser viables, separa hub y minas en lugares dentro del mismo universo. Usa TeleportService en servidor y tickets de un solo uso con caducidad, sesión, destinatario y capacidad revalidados en destino. Ante fallo, libera la plaza y ofrece regreso seguro. No transportes saldos en datos de teletransporte.

# Operación y publicación

## Estado de entrega

La entrega es local. No se ha publicado una experiencia, cambiado permisos de cuenta ni creado ofertas en Creator Hub. Studio usa un perfil local con el complemento y desactiva compras. No hacen falta claves para jugar en local.

## Guardado individual en Studio

En este PC se instaló tools/MiningClansLocal.lua en %LOCALAPPDATA%/Roblox/Plugins. Para instalarlo en otro equipo, cierra Studio, ejecuta ` .\tools\install-local.ps1 ` desde la carpeta y vuelve a abrir Studio. El complemento comprueba la marca MiningClansLocalV1 de ServerStorage y se limita al servidor local de prueba. Utiliza [Plugin.GetSetting y SetSetting](https://create.roblox.com/docs/reference/engine/classes/Plugin) y verifica cada escritura leyendo la copia. No se conecta a un servicio externo.

El perfil normal se guarda con la clave MiningClansV1Play seguida del identificador del jugador. La copia anterior añade Previous. La prueba de persistencia usa Check. El archivo del lugar y el ZIP no incluyen tu partida. Evita abrir dos partidas individuales a la vez con la misma cuenta. Las pruebas sin complemento, los usuarios ficticios con identificador negativo y las copias de carga y multijugador son temporales. Los registros auxiliares de jefes e intercambios se simulan en memoria en local. El límite local es de 750 000 bytes antes de codificar. Los datos locales no se transfieren automáticamente al publicar.

## Preparar el entorno

1. Desde **MiningClans_Actual.rbxl**, usa Archivo → Publicar en Roblox como y crea una experiencia privada de ensayo separada. Revisa el propietario y evita sobrescribir otro lugar. Mantén un solo lugar y empieza las pruebas con ocho jugadores como máximo. Ocho es el número de minas, no un límite automático de población.
2. Para ensayar persistencia en Studio, solo en una copia de ese entorno, habilita el acceso de Studio a servicios de API en Seguridad y cambia useTestStore a true en Profiles. Vuelve a compilar la copia. Studio usa el prefijo TEST_ y los servidores publicados usan LIVE_ dentro de cada universo. No habilites Studio contra datos de usuarios reales. Consulta [Data stores](https://create.roblox.com/docs/cloud-services/data-stores).
3. Repite el recorrido dos veces, verifica que se conservan equipo, fichas, inventario, récords y misiones, que no se conserva la geometría y que una segunda carga activa rechaza el acceso. Revisa la salida de servidor y los presupuestos.
4. En un universo de producción distinto, prepara los recursos de portada, audiencia, cuestionarios, permisos, dispositivos, idioma y límites. Publica primero en privado y habilita acceso público solo después de validar los pendientes de [PRUEBAS](PRUEBAS.md). Conserva una versión del lugar y una copia de configuración por lanzamiento.

## Compras y restricciones

En Creator Hub elige la experiencia correcta. En Monetización crea pases permanentes y productos de desarrollador, copia el identificador de cada oferta y reemplaza el cero correspondiente en src/shared/Config.luau. Mantén una configuración distinta para cada universo. Revisa [monetización](https://create.roblox.com/docs/production/monetization), [productos](https://create.roblox.com/docs/production/monetization/developer-products) y [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService). Los importes de diseño son orientativos. En el juego se consulta GetProductInfoAsync y se ocultan IDs ausentes u ofertas sin precio.

| Campo | Función | Orientación en R$ |
| --- | --- | --- |
| passes.VIP | Acceso alternativo a Cósmica, etiqueta, apariencia, luz y acompañante | 399 |
| passes.Party | +25 % de daño para grupo activo, sin acumular | 299 |
| passes.Capacity | Doble capacidad con límite técnico | 199 |
| passes.ExtraPets | Seis espacios equipados | 249 |
| products.Coins500, Coins5000, Coins50000, Coins500000, Coins5000000 | Paquetes de 500 a 5 000 000 de monedas | Precio de Creator Hub |
| products.Trail | Desbloqueo cosmético fijo y permanente | 49 |
| products.Speed | Crédito para activar velocidad de pico ×2 durante 15 min, acumulable en tiempo hasta 60 min | 25 |
| products.ServerBoost | Reservado y deshabilitado incluso si se coloca un ID | 149 |

Las cantidades de recarga son propuestas de configuración. Registra cada paquete con un identificador distinto e inmutable. El importe en Robux se obtiene de Roblox al mostrar una oferta activa. En Studio solo se presentan tarjetas inactivas de ejemplo. Ningún fallo de saldo abre por sí mismo el diálogo de pago. La compra del equipo debe confirmarse por separado. Los recibos repetidos se deduplican por PurchaseId. Las monedas consumen primero el saldo ganado. Desbloquear una mina con saldo comprado no concede fichas de huevo y el renacimiento reinicia todo el saldo de monedas. Los huevos solo admiten fichas obtenidas en el juego. La venta exige presencia en el puesto incluso con VIP.

La estela es permanente. Evita venderla externamente de forma repetida. Antes de activar ofertas revisa su texto, propiedad, precio, límites, pago cancelado, recibo duplicado y reconexión. Studio no ejecuta ventas. El adaptador de pruebas de recibos está en tests/commerce.luau. No habilites el impulso global hasta disponer de una activación durable e idempotente por evento y servidor.

Solo Commerce asigna ProcessReceipt. Verifica el comprador y la oferta, persiste derecho e identificador juntos y devuelve PurchaseGranted tras la escritura. Los fallos devuelven NotProcessedYet. Se reconsultan los pases en servidor al comprar. Ante error de comprobación no se concede el beneficio. La vía de huevos solo acepta fichas de objetivos. No existe conversión desde Robux ni venta de probabilidades. Si cambia esta separación, detén la oferta hasta evaluar [objetos aleatorios de pago](https://create.roblox.com/docs/production/monetization/paid-random-items) y [PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService).

El chat conserva la interfaz y el filtrado de Roblox, con un prefijo VIP verificado. No hay nombres de mina personalizados ni canal de texto alternativo. Consulta [reglas de chat](https://create.roblox.com/docs/chat/guidelines) y [TextChatService](https://create.roblox.com/docs/chat/in-experience-text-chat).

## Datos, respaldo y restauración

- Miners_v2 usa la clave de usuario en texto, esquema versión 2 y un bloqueo de 180 s adquirido mediante UpdateAsync. Se renueva cada 45–65 s. Hay reintentos, guardado de salida y plazo de cierre de 25 s. Un token ajeno o vencido bloquea el escritor. Un fallo de carga nunca autoriza crear un perfil encima del existente.
- Las últimas 200 operaciones económicas ordinarias se conservan con el perfil. Compras, ventas, equipo, mascotas, recompensas reclamadas y ajustes solicitan escritura antes de devolver éxito. La extracción ordinaria espera al autoguardado. Un cierre brusco puede perder cambios pendientes. Las entregas críticas usan escritura antes del acuse. Los recibos y entregas no se purgan. Supervisa el tamaño serializado y migra a un registro particionado antes de acercarte al límite de DataStore. No borres IDs pendientes.
- BossJournal_v1 guarda el reparto y BossMail_v1 los envíos por destinatario. El perfil deduplica por aparición. Un fallo previo a la primera escritura del reparto todavía puede perder el evento si se cierra el servidor. La recuperación reintenta cada 20 s por perfil y cada 90 s para el registro compartido. En producción mide la contención de la clave compartida.
- Antes de un cambio de esquema conserva una copia de seguridad y un inventario de versiones de los almacenes implicados. Para restaurar, retira primero el tráfico de la versión dañada, espera el cierre de sesión y conserva una copia del registro actual. Inspecciona versiones anteriores con ListVersionsAsync y GetVersionAsync en una herramienta autorizada de servidor. Ensaya la migración en el universo de pruebas. Reconcilia recibos, entregas y reservas posteriores a la copia. Escribe mediante UpdateAsync si sigue siendo la versión esperada y no hay bloqueo vigente. Verifica recarga, saldo y unicidad de GUID antes de reabrir. No restaures un solo lado de un intercambio.
- Vigila MC.Load, MC.Open, MC.FirstSale, MC.SaveFailed, MC.Store, MC.RewardsPending, MC.ReceiptPending y MC.Rejected en salida. No se guarda chat. La instrumentación es local, sin panel de analítica ni medición longitudinal de abandono.

## Intercambio experimental

flags.trade se entrega en false. El código contempla una mascota ganada por lado, en el mismo servidor. Requiere elegibilidad positiva para ambos usuarios y rechaza mascotas equipadas, bloqueadas, vinculadas o reservadas. Cada modificación cambia la versión y reinicia las aceptaciones. La segunda confirmación requiere cinco segundos.

Trade_v1 guarda la oferta Prepared. Se guardan primero ambas reservas, luego la decisión Committed o Cancelled. Un compromiso nunca se revierte. Cada perfil procesa una sola vez el débito y el crédito al reconciliar. Mientras falte una decisión legible, no se puede usar el artículo reservado. La recuperación funciona incluso con la interfaz apagada.

No basta con cambiar la bandera. Comprueba los campos de política vigentes en la cuenta y región de prueba, mantén el rechazo por defecto si faltan, valida los seis cortes en DataStore real, dos perfiles conectados y desconexiones en ambos lados. Solo después activa la bandera en una copia privada y repite el ensayo. No se ha acreditado operación comercial en vivo.

## Escalado

Primero mide memoria, fotogramas, latencia y tráfico sostenido. Si ocho espacios dejan de ser viables, separa hub y minas en lugares dentro del mismo universo. Usa TeleportService en servidor y tickets de un solo uso con caducidad, sesión, destinatario y capacidad revalidados en destino. Ante fallo, libera la plaza y ofrece regreso seguro. No transportes saldos en datos de teletransporte.


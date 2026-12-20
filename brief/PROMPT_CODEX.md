# Encargo para Codex — Mining Clans & Pets

## 1. Objetivo y método

Construye una experiencia completa de Roblox en Luau llamada provisionalmente Mining Clans & Pets. Es un simulador incremental de minería con hub social compartido, minas que cada jugador inicia de forma independiente y cooperación opcional. Funciona en PC, móvil y mando. Entrega proyecto editable, sistemas integrados, pruebas y documentación de puesta en marcha.

Inspecciona el repositorio y sus instrucciones. Si está vacío, crea una estructura reproducible con Rojo. Implementa por fases verificables y continúa hasta integrar el alcance. Mantén un registro en docs/PROGRESO.md. Documenta las funciones que necesiten IDs, publicación o permisos de Roblox. Si faltan, desactiva de forma segura la compra real y explica cómo habilitarla.

Las imágenes de Referencias y los vídeos de Videos son orientación artística. Los vídeos nuevos son animáticas de concepto realizadas con imágenes, sin captura de Roblox Studio. Desarrolla identidad propia y adapta las composiciones a las limitaciones de Roblox. Las cifras son valores iniciales configurables que requieren pruebas de balance.

## 2. Pilares y primeros minutos

- Minar tiene respuesta inmediata mediante animación, sonido breve, partículas y barra de vida.
- El hub es público, con portales y estaciones. Cada persona puede iniciar su expedición sin formar equipo.
- La cooperación es voluntaria. Se pueden visitar minas públicas, aceptar invitaciones o jugar en privado.
- Colección de mascotas, equipo y objetivos ofrecen progresión a corto y largo plazo.
- El contenido gratuito permite completar todas las minas. Evita avisos de compra insistentes, cuentas atrás engañosas y pérdidas por ausentarse.

Tutorial omitible y reabrible desde ajustes
1. Cargar perfil y aparecer en el hub con pico de madera y saco de 50.
2. Señalar el portal de Piedra. Al pulsar Iniciar mina, crear la instancia propia y entrar.
3. Enseñar a apuntar y mantener pulsado para picar. Primera roca alcanzable en segundos.
4. Al llenar el saco, ofrecer vender en el puesto o volver al hub. Vender entrega monedas según el mineral guardado.
5. Comprar pico de hierro o huevo básico. Mostrar coste y efecto antes de confirmar.
6. Enseñar la invitación como opción.

## 3. Hub y minas personales

### Hub compartido

Diseña una plaza legible con aparición segura, estación de venta, tienda de equipo, incubadoras, máquina de fusión, tablón de expediciones, terminal de grupo y cuatro portales temáticos. Señales con icono y texto, caminos despejados, iluminación cálida y referencias de orientación. En cada portal mostrar requisitos y mejor profundidad. Abrir una pantalla con Iniciar mi mina, Unirme y Volver.

### Ciclo de una expedición

El servidor mantiene MineSession con GUID, propietario UserId, tipo, semilla, fecha, estado, permisos, miembros, bloques modificados, contribuciones y punto de entrada. Estados Creating, Active, Closing y Closed. Limitar a una expedición activa por propietario inicialmente. Reservar capacidad antes de generar.

- Al iniciar, validar perfil cargado, requisitos, límite de sesiones y enfriamiento. Reservar un espacio aislado dentro del servidor y generar la zona. Un portal visual compartido se resuelve a una sesión concreta mediante el servidor.
- Las minas de distintos propietarios son independientes aunque compartan semilla. Nadie puede modificar bloques, ver datos privados ni reclamar recompensas ajenas.
- Visibilidad configurable entre privada, amigos autorizados o pública. Valor inicial privada. Los invitados aceptan explícitamente. La lista pública muestra tipo, ocupación y permisos, sin exponer datos innecesarios.
- El propietario puede entrar solo, invitar hasta tres personas, revocar acceso o cerrar. Validar cada entrada y acción en el servidor. Un visitante no adquiere propiedad por entrar.
- Si alguien está en otra mina, confirmar el cambio, conservar su carga y salir de la anterior antes de entrar. Rechazar si la sesión destino ya cerró o está llena.
- Al abandonar voluntariamente, volver al hub y conservar carga. Vender en estación autorizada o mediante beneficio de autoventa.
- Si el propietario se desconecta, cerrar tras un periodo de gracia configurable de 60 s. Durante ese periodo impedir nuevas invitaciones y permitir reconexión autenticada si la sesión sigue viva. Si no vuelve, devolver visitantes al hub sin perder recursos concedidos. Si se cierra manualmente, avisar y confirmar.
- Si faltan espacios, informar y ofrecer esperar o entrar en una sesión pública existente. No reutilizar un espacio hasta limpiar todas sus referencias.
- El progreso permanente incluye desbloqueos, récord de profundidad y recursos. Los bloques vivos de una expedición son temporales y se regeneran al crear una nueva. Explicar esta regla.
- El propietario puede tener una mina activa mientras visita el hub. Cerrar por inactividad tras 5 minutos vacía, con aviso y cancelación al volver. No cerrar una mina con visitantes activos por ese motivo.

### Aislamiento y escalado

Primera versión con un lugar de Roblox y espacios físicos separados, barreras contra cruce, entradas controladas por servidor y streaming cuando resulte útil. El servidor determina pertenencia y valida límites incluso si un cliente se teletransporta ilegalmente. StreamingEnabled no es un control de acceso. Reutilizar un pool limitado de espacios. Probar concurrencia hasta el máximo configurado y medir memoria. Si las mediciones lo exigen, documentar una migración futura a lugares reservados con TeleportService, tickets validados en servidor y tratamiento de fallos. No exigir servidores privados de pago para jugar solo.

## 4. Grupos y cooperación

Una party social de hasta 4 tiene ID efímero, líder, miembros, invitaciones pendientes y caducidad de 30 s. Crear, invitar, aceptar, rechazar, salir, expulsar y transferir liderazgo. El líder puede disolver. Si se desconecta, elegir al miembro conectado más antiguo. Bloquear invitaciones duplicadas, a uno mismo, a miembros existentes o a grupos llenos. Permitir desactivar invitaciones.

Party y sesión son conceptos separados. Estar en party no concede acceso a una mina privada sin permiso del propietario. El líder puede solicitar desplazamiento conjunto, pero cada miembro confirma y se revalidan cupos y permisos. Si alguien rechaza o falla, mantenerlo en su ubicación y mostrar el resultado individual. No duplicar miembros al reintentar.

Bonificación por participantes activos cercanos en la misma sesión y estrato durante los últimos 10 s.

| Mineros activos | Multiplicador de daño y venta |
| --- | --- |
| 1 | 1,00 |
| 2 | 1,25 |
| 3 | 1,50 |
| 4 | 2,00 |

Contar solo miembros de la misma party dentro de 25 studs y con acciones válidas recientes. Sin bonificación por personajes inactivos o invitados a distancia. Aplicar el multiplicador una sola vez. Un pase de grupo añade 25% de daño al grupo si el propietario está presente y activo, máximo un beneficio por party. Mostrar la causa de cada bonus.

### Nodos gigantes y cofres jefe

Los bloques normales pertenecen a la sesión. Al romperlos, repartir su mineral entre contribuyentes elegibles proporcionalmente al daño efectivo, con cantidades enteras. La UI comunica que los bloques son compartidos dentro de la mina. Repartir residuos por orden estable. Si solo golpea uno recibe todo. No premiar a espectadores.

Los jefes tienen vida común y tabla de daño por UserId. Daño efectivo limitado a vida restante, cierre de recompensa exactamente una vez por aparición. Recompensa base proporcional más 25% de bonificación para contribuyentes activos, con presupuesto máximo configurable. Umbral inicial del 1% o mínimo absoluto ajustado al jefe, comunicado en UI. Si una mochila está llena, depositar el exceso en un buzón de recuperación limitado y persistente o impedir el golpe con aviso si está lleno. Guardar recompensas antes de anunciar éxito. Al desconectarse un contribuyente elegible, conservar un registro pendiente de entrega idempotente. Probar recuperación ante fallo de guardado.

## 5. Minería y generación

Cuadrícula 3D con bloques de 4 studs. La profundidad de diseño se expresa en metros de juego, con conversión configurable y consistente a studs. Crear cámaras transitables y rutas conectadas, escaleras o ascensor de retorno y paredes que impidan caer fuera del mapa. Generar por chunks, por ejemplo 8×8×8, mediante semilla estable y coordenadas. El servidor decide tipo, vida y regeneración. Solo crear geometría expuesta y vecinos necesarios. Reservar espacio de aparición y corredores. La regeneración inicial es de 45 s después de romperse, evitando materializar bloques dentro de personajes. Si hay ocupación, aplazar.

Flujo de golpe
1. Cliente detecta objetivo visible y envía ID de bloque y sesión mediante RemoteEvent.
2. Servidor verifica esquema, límites, perfil, sesión activa, permiso, personaje vivo, distancia máxima de 18 studs, línea de visión mediante raycast y frecuencia permitida.
3. El servidor calcula daño desde equipo y mascotas, modificadores y crítico. Nunca acepta daño, moneda o posición suministrados como autoridad por el cliente.
4. Aplicar daño atómicamente en el estado de sesión. Registrar contribución efectiva, resolver una sola rotura, asignar recompensas y programar regeneración.
5. Replicar cambios relevantes a miembros de esa sesión. Cliente anima efectos locales y corrige predicción con respuesta del servidor.

Entrada mantenida para todos con ritmo máximo inicial de 2 golpes/s, modificado por equipo dentro de un límite global configurable. Toques y mando equivalentes. Combos con ventana de 2 s y máximo x1,20; se reinician al cambiar de sesión. Críticos iniciales 5% de x2, calculados en servidor. No convertir el clic rápido en requisito.

Las mascotas atacan automáticamente objetivos válidos dentro de 12 studs cada 2 s mientras su dueño está minando activamente. Cada mascota tiene un único temporizador lógico administrado por servidor. Buscar objetivos de forma limitada y reutilizar consultas. Aplicar daño y reglas de contribución habituales. Si no hay objetivo, esperar. Detener al salir, morir o llenar carga sin autoventa. La animación de seguimiento es local y no requiere física replicada por mascota.

## 6. Minas y recursos

| Mina | Acceso inicial | Estratos de profundidad | Jefe | Identidad |
| --- | --- | --- | --- | --- |
| Piedra | Gratis | 0–50 Piedra, 50–100 Carbón, 100–150 Hierro, 150–200 Oro | Cofre Dorado, 100.000 HP | Madera, roca gris, luz cálida |
| Amatista | 50.000 monedas | 200–300 Cristal Azul, 300–400 Cuarzo, 400–500 Amatista | Geoda Madre, 500.000 HP | Cristales violetas, puentes |
| Magma | 500.000 monedas | 500–600 Basalto, 600–700 Obsidiana, 700–800 Rubí | Núcleo Volcánico, 2.000.000 HP | Lava decorativa, brasas |
| Cósmica | 5.000.000 monedas o VIP | 800–1.000 Meteorito, 1.000–1.200 Diamante, 1.200–1.400 Antimateria | Cofre Ancestral, 10.000.000 HP | Nebulosa, roca estelar |

Intervalos cerrados por abajo y abiertos por arriba. La profundidad es una propiedad del estrato global, sin obligación de excavar minas anteriores. Cada mina empieza en su cota inicial y tiene acceso progresivo a sus estratos mediante estaciones interiores. Desbloquear por precio de forma permanente y validar en servidor. VIP permite acceso alternativo a Cósmica. Si falla verificación, devolver al hub si no hay desbloqueo comprado.

Definir en MineConfig tablas de pesos, HP, valor de venta y unidades por bloque. Como base por estrato, usar HP 5, 15, 40, 100 y valores 2, 5, 12, 30 monedas por unidad en Piedra. Multiplicar HP y valor por 10, 100 y 1000 para Amatista, Magma y Cósmica respectivamente. Ajustar según pruebas de tiempo real. Distribuir 70% recurso base, 25% secundario y 5% veta rara donde exista catálogo suficiente. Semilla y pesos determinan el resultado sin que el cliente elija. Los jefes aparecen cada 15 min de sesión activa, con un máximo de uno por mina. No acumular jefes mientras está vacía. Mostrar tiempo aproximado y permitir derrotarlo en solitario a un ritmo razonable tras balance.

## 7. Economía y equipo

Separar monedas de venta, gemas de recompensas y renacimiento y Robux solo mediante compra oficial. No representar un saldo de Robux propio. No permitir valores negativos, NaN, infinito ni desbordamientos. Usar enteros y límites explícitos. Las fuentes y sumideros figuran en una tabla de balance versionada.

### Picos

| Pico | Daño base | Coste monedas |
| --- | --- | --- |
| Madera | 1 | Gratis |
| Hierro | 5 | 500 |
| Oro | 25 | 3.500 |
| Amatista | 120 | 20.000 |
| Magma | 600 | 120.000 |
| Diamante Estelar | 3.000 | 750.000 |
| Materia Oscura | 15.000 | 3.500.000 |

Cada pico posee ID, nombre, coste, daño, velocidad y aspecto. Velocidades iniciales 1,0–1,5 golpes/s, sujetas al límite de servidor. Comprar una sola vez y equipar explícitamente. El pico VIP es una apariencia del mejor pico poseído con iguales estadísticas.

### Mochilas

| Mochila | Capacidad en unidades | Coste monedas |
| --- | --- | --- |
| Saco | 50 | Gratis |
| Cuero | 250 | 1.000 |
| Metal | 1.000 | 8.000 |
| Amatista | 5.000 | 45.000 |
| Magma | 25.000 | 200.000 |
| Cósmica | 100.000 | 1.000.000 |

El pase de capacidad ampliada añade una comodidad configurada con límite técnico explícito. Mantener el inventario como mapa de mineral a cantidad. La UI indica ocupación total. Al llenarse, detener la concesión y ofrecer venta o regreso. Nunca borrar recursos al cambiar de mochila. Si la nueva capacidad es inferior a la carga, impedir equiparla hasta vender.

### Venta

En el puesto, validar distancia, estado del perfil y solicitud con identificador de operación. Calcular valor a partir del inventario y precios de servidor. Aplicar multiplicadores vigentes y vaciar solo la cantidad vendida en la misma operación lógica. Reintentos no duplican monedas. Mostrar desglose. La autoventa opcional ejecuta la misma operación cuando se llena, con límite de frecuencia. Un botón de retorno gratuito evita bloquear al jugador.

## 8. Mascotas, huevos y fusión

Mascotas cúbicas con siluetas originales, ojos expresivos y detalles simples. Modelos visuales sin colisión. Cada ejemplar tiene GUID generado por servidor, especie, variante y fecha de obtención. Las estadísticas se derivan de configuración. Inventario inicial máximo 50 y 3 equipadas. El pase de tres espacios adicionales permite hasta 6. Equipar mejor ordena por poder, con desempate estable por GUID. Permitir bloquear ejemplares para evitar fusiones accidentales.

### Huevos con fichas obtenidas jugando

| Huevo | Coste | Resultados con probabilidad y poder |
| --- | --- | --- |
| Básico | 1 ficha | Perro Minero 60% / 10, Gato Minero 25% / 15, Topo 12% / 35, Golem Piedra 3% / 80 |
| Amatista | 5 fichas | Murciélago 55% / 120, Araña 30% / 180, Golem Cristal 12% / 380, Dragón Amatista 3% / 950 |
| Magma | 15 fichas | Slime 50% / 700, Perro Fuego 35% / 1.500, Golem Magma 12% / 3.500, Fénix 3% / 9.000 |
| Cósmico | 30 fichas | Dragón Estelar 50% / 25.000, Golem Galáctico 35% / 40.000, Taladro 12% / 65.000, Titán 3% / 100.000 |

La vía de huevos utiliza exclusivamente moneda ganada jugando que nunca se puede comprar o convertir desde Robux. No vender moneda aleatoria ni beneficios de suerte de pago en el alcance inicial. Antes de abrir, mostrar cada resultado y probabilidad. El servidor comprueba saldo, espacio y acceso, descuenta y concede en una sola mutación del perfil. Evitar doble apertura por reintento con ID de operación. Si se añaden compras que afecten a recompensas aleatorias, revisar la política vigente de Roblox y aplicar PolicyService, probabilidades reales y restricciones por usuario antes de habilitarlo. Ante fallo de política, deshabilitar la función afectada.

### Fusión determinista

Tres ejemplares de la misma especie y variante Normal producen uno Dorado con poder x2. Tres Dorados producen uno Arcoíris x4. Tres Arcoíris producen uno Vacío x8. Los multiplicadores son respecto al poder base. Sin azar. La pantalla permite seleccionar tres IDs distintos y muestra resultado y coste de monedas configurable. Proteger ejemplares bloqueados o equipados, o pedir desequiparlos antes. Servidor valida todos los IDs y consume y concede conjuntamente. Si el inventario está lleno, la fusión sigue siendo posible porque reduce la cantidad neta. Confirmación clara antes de consumir. Índice de colección registra especies y variantes descubiertas sin depender de conservar el ejemplar.

### Presentación y acceso

Animación breve de apertura con opción de saltar. No repetir compras al saltar. Listado con filtros, orden, búsqueda local y detalle. Mostrar cupos, poder, estado equipado y bloqueo. En móviles, panel de detalle a pantalla completa. Las mascotas siguen al jugador suavemente en cliente, sin bloquear movimiento ni tapar la cámara.

## 9. Renacimiento, misiones y objetivos

Al alcanzar la profundidad máxima desbloqueada y un umbral de monedas configurable, permitir renacer desde el hub. Pantalla con lista exacta de lo que se reinicia y se conserva. Inicialmente exigir 100.000 monedas para el primer renacimiento, multiplicar coste por 3 en cada ciclo. Reiniciar monedas y desbloqueos de equipo comprado con monedas, conservar pico de madera, gemas, mascotas, pases, colección, récords y cosmética. Conservar acceso a minas ya desbloqueadas. Recompensa inicial 100 gemas y bonus aditivo sobre la base por renacimiento, fórmula 1 + 0,25 × renacimientos con límite configurable. No borrar carga sin ofrecer venta previa. Validar todo en servidor y confirmar una sola vez.

Árbol de talentos con nodos de daño, capacidad y valor, coste creciente en gemas, niveles máximos y dependencias explícitas. Incluir vista previa, requisitos y confirmación.

Misiones diarias de minar 50 bloques, vender 100 unidades y ayudar en un jefe. Rotación por fecha UTC del servidor, progreso guardado, recompensa fija, reclamación idempotente. Ajustar objetivos a nivel. Misiones semanales opcionales después de estabilizar las diarias. Logros de primera venta, primera fusión y primera mina nueva. Mostrar barra de progreso y permitir jugar sin completar tareas diarias.

Eventos de servidor de duración visible, como veta brillante y expedición de jefe. Programación server-side y configuración con fecha real. No prometer disponibilidad permanente de eventos temporales ni mostrar urgencia falsa. Desactivar eventos si no hay jugadores activos.

## 10. Monetización con Robux

Usar MarketplaceService y las ventanas oficiales. Crear productos y pases en Creator Hub y colocar sus IDs reales en configuración. Valores de precio orientativos, obtenidos desde Roblox para mostrar el precio aplicable. Nunca aceptar del cliente la confirmación de pago. No bloquear la progresión esencial por pago.

| Pase permanente | Precio orientativo | Beneficio |
| --- | --- | --- |
| VIP | 399 R$ | Acceso alternativo a Cósmica, título y aura, mascota cosmética, autoventa opcional |
| Grupo | 299 R$ | +25% daño a miembros activos cercanos, sin acumular |
| Capacidad extra | 199 R$ | Capacidad ampliada configurable |
| +3 mascotas | 249 R$ | Máximo 6 equipadas |
| Autoventa | 99 R$ | Venta automática al llenar, también incluida en VIP |

La pulsación mantenida es gratuita. Si se ofrece una comodidad de minería automática, limitarla a objetivo válido, jugador presente y controles visibles para detener. No permitir ingresos fuera de sesión. Dejarla desactivada hasta verificar balance.

Productos repetibles iniciales
- Cosmético fijo o estela de duración indicada.
- Impulso de venta de servidor x2 durante 15 minutos, sin acumular. Si ya existe, ampliar según regla publicada y límite de duración.
- Pociones de velocidad con duración explícita y sin afectar probabilidades de huevos.

No vender huevos aleatorios ni suerte mediante Robux en la primera versión. Las ofertas son voluntarias, sin ventanas repetidas ni precios inventados. La tienda permite cerrar fácilmente.

Implementación
1. Comprobar pases con UserOwnsGamePassAsync en servidor mediante pcall y caché de sesión. Actualizar tras eventos oficiales de compra y volver a verificar. Un error no concede beneficios nuevos.
2. Un único manejador ProcessReceipt para productos. Validar ProductId, PlayerId y PurchaseId. Si el jugador o perfil no está listo, devolver NotProcessedYet. Registrar el ID de recibo y la concesión en la misma actualización persistente del perfil. Solo devolver PurchaseGranted tras confirmar persistencia. Reintentos del mismo recibo no conceden dos veces. Nunca otorgar por PromptProductPurchaseFinished.
3. No ejecutar efectos externos dentro de callbacks UpdateAsync. Serializar mutaciones con el sistema de perfiles y reconciliar la memoria con el registro confirmado. Si el guardado falla, mantener NotProcessedYet y registrar el error.
4. Los impulsos globales necesitan entrega durable e idempotente del derecho adquirido. Registrar primero un crédito persistente. Activar con un identificador de evento y un mecanismo de reintento, sin consumir el crédito dos veces. Si no se implementa una entrega fiable, mantener ese producto deshabilitado y ofrecer un producto fijo persistente.
5. Configurar precios e IDs por entorno. Un ID ausente oculta la oferta. En Studio usar un adaptador de pruebas identificado y nunca simular compras en producción.

### Separación de moneda y azar

Las fichas de incubación se obtienen exclusivamente mediante objetivos gratuitos de dificultad creciente. Configura las misiones y sus recompensas según el tramo de progreso. Las fichas no se venden, no se convierten ni se multiplican con beneficios de pago. La tabla de la sección 8 conserva probabilidades y estadísticas. Si se introduce cualquier vía de pago directa o indirecta hacia azar, revisar las normas vigentes y deshabilitarla hasta completar la integración de PolicyService, incluidas probabilidades reales y restricciones aplicables. No incluir ventajas de suerte pagadas.

## 11. Chat y comunidad

Usar TextChatService y su interfaz estándar como base. Mostrar etiqueta VIP mediante formato de mensajes y atributos verificados en servidor. No modificar permisos de comunicación ni eludir restricciones de privacidad o filtrado. Si se ofrece canal de grupo, añadir y retirar TextSources según pertenencia real y respetar los permisos de Roblox. El chat no es requisito para jugar. No implementar mensajería paralela por RemoteEvents.

Los nombres de mina personalizados son opcionales. Si se habilitan, filtrar en servidor antes de mostrarlos a otros, limitar longitud y permitir como máximo una edición por minuto por jugador. Ante fallo de filtrado usar nombre predeterminado. Las invitaciones usan botones e identificadores, con notificaciones del sistema. Los textos de jugadores nunca se interpretan como código ni RichText sin escapar.

## 12. Intercambios

Implementar intercambio de mascotas como fase posterior al núcleo, bajo bandera de funcionalidad desactivada hasta superar pruebas. Los minerales y monedas quedan vinculados a la cuenta. La colección se obtiene jugando. Entregar implementación, pruebas de recuperación y documentación de activación.

Para habilitarlo en una versión posterior, comprobar restricciones de Roblox y elegibilidad de ambos usuarios, incluida la procedencia de artículos pagados. Prohibir intercambiar artículos vinculados a cuenta, equipados o bloqueados. Ambos ven los IDs y atributos exactos, aceptan una oferta versionada y confirman de nuevo tras una pausa de revisión. Cualquier cambio invalida ambas aceptaciones. Validar inventarios y límites al confirmar.

DataStore no ofrece transacciones atómicas entre dos perfiles. Diseñar un registro durable de operación con ID único, reservas de artículos, estados y recuperación idempotente tras caída. Bloquear usos concurrentes mientras estén reservados. Registrar la decisión de compromiso antes de entregar, aplicar débitos y créditos una sola vez por perfil y reconciliar al reconectar. No liberar reservas comprometidas como si se hubiera cancelado. Si no puede demostrarse la conservación de objetos ante fallos en cada paso, mantener la función deshabilitada. No permitir intercambios entre servidores en la primera implementación.

## 13. Arquitectura del proyecto

Estructura sugerida para Rojo
- default.project.json con mapeo de servicios.
- src/server con ServerMain, ProfileService propio o biblioteca auditada, MineService, MiningService, PartyService, EconomyService, PetService, MonetizationService, PolicyAdapter y TelemetryService.
- src/shared con tipos Luau, identificadores, configuración de minas, equipo, huevos, catálogo y contratos de red.
- src/client con ClientMain, controladores de entrada, interfaz, efectos, cámara, mascotas y chat.
- tests con pruebas unitarias de lógica pura y escenarios de integración.
- docs con arquitectura, configuración de productos, balance, pruebas, publicación y progreso.

Separar configuración compartida visible de lógica y secretos exclusivos de servidor. Si una tabla debe ser secreta para seguridad, guardarla en servidor. Usar tipos Luau strict en módulos donde sea viable. Inicialización explícita con dependencias, sin ciclos. Desconectar conexiones al cerrar sesiones y destruir instancias temporales.

### Perfil persistente

Esquema orientativo con versionado y migraciones
- schemaVersion, coins, gems, incubationTickets, rebirths.
- ownedPickaxes, equippedPickaxe, ownedBackpacks, equippedBackpack.
- minerals por ID, recoveryInbox con límite y operaciones identificables.
- pets por GUID con speciesId, variant, locked y origen; equippedPetIds.
- unlockedMines, deepestReached, discoveredCollection.
- talents, quests con fecha UTC, claimedRewards, settings, cosmetics.
- receiptLedger, appliedOperationIds y créditos de productos.
- metadatos de sesión con propietario de bloqueo, vencimiento y versión.

Validar y normalizar al cargar. Migraciones deterministas sin borrar datos desconocidos. Si la carga falla, mostrar error y reintentar o expulsar con mensaje claro. Nunca guardar un perfil vacío encima de uno existente.

### Guardado y concurrencia

Usar DataStoreService solo en servidor. Adquirir bloqueo mediante UpdateAsync con token único de servidor y vencimiento renovable. Rechazar un segundo propietario mientras el bloqueo siga vigente. Si se pierde el bloqueo, detener mutaciones y finalizar sesión de forma segura. Guardar periódicamente con dispersión temporal y al salir. BindToClose con plazo limitado y reintentos acotados. Respetar presupuestos y aplicar backoff con jitter.

Serializar operaciones de cada perfil en una cola. El callback UpdateAsync no puede ceder ni producir efectos externos. Confirmar token dentro de cada escritura. Guardar datos y recibos junto con el estado del perfil para evitar doble concesión. Definir estrategia de retención de recibos compatible con reintentos y límites de tamaño. No eliminar recibos pendientes. Un fallo de guardado deja el estado marcado y visible en diagnóstico. Las recompensas críticas requieren confirmación durable antes del acuse.

Los cambios entre perfiles no son atómicos. Para recompensas compartidas, generar identificador estable por aparición y destinatario y registrar una entrega recuperable. Registrar el reparto de forma durable antes de concederlo si se requiere recuperación tras caída del servidor. Cada perfil deduplica el ID al aplicar. Si la persistencia no está disponible, mantener la entrega pendiente y no mostrarla como confirmada. Documentar las limitaciones y probar reinicios.

### Red y seguridad

Definir contratos explícitos de RemoteEvents para solicitudes de minado, compra interna, equipamiento, fusión, invitación, entrada, venta y ajustes. El servidor obtiene al jugador del evento. Validar tipos, tamaño, rango, pertenencia, estado y frecuencia. Rechazar números no finitos, tablas inesperadas, IDs inexistentes y acciones repetidas. Aplicar límites por jugador y por acción con tolerancia moderada a latencia.

Enviar snapshots privados y deltas versionados al propietario. Para estado público, enviar solo datos necesarios de la sesión. Solicitar snapshot al detectar una versión perdida. No replicar perfiles completos ni aceptar saldos desde el cliente. No usar remotos para ejecutar código o elegir instancias arbitrarias. Las decisiones de física y distancia deben incorporar validación de movimiento razonable y límites de zona.

### Rendimiento

Generar solo chunks cercanos a jugadores autorizados y caras expuestas. Limitar bloques activos, frecuencia de regeneración y partículas por cliente. Aplicar pooling cuando beneficie. Usar consultas espaciales acotadas para mascotas y objetivos. Evitar bucles por bloque en cada frame. Destruir conexiones, temporizadores y referencias al cerrar una mina. Evaluar StreamingEnabled con teletransportes y carga de entorno. Medir tiempos de servidor, memoria, tráfico y FPS en móvil; registrar resultados y límites efectivos.

## 14. Interfaz y dirección artística

Identidad de minería fantástica con geometría low-poly, siluetas claras, piedra mate, cristales saturados y luz cálida de faroles. Piedra gris y ámbar, Amatista violeta y cian, Magma rojo y naranja, Cósmica índigo y turquesa. Reservar brillo intenso para recompensas y objetivos. Crear modelos propios mediante piezas o meshes autorizados. No depender de recursos externos de procedencia desconocida.

HUD
- Monedas, gemas, fichas y nivel o renacimientos con formato legible.
- Barra de mochila con cantidad actual y máxima.
- Objetivo seleccionado, vida, distancia y respuesta de golpe.
- Acceso a equipo, mascotas, expediciones, misiones y ajustes.
- Botón Volver al hub siempre accesible dentro de una mina.
- Indicador discreto de conexión y guardado pendiente.

Pantallas
- Expediciones con crear, reanudar, visitar y administrar permisos.
- Tienda con pestañas de equipo, cosméticos, pases y consumibles. Mostrar precio real consultado y estado de propiedad.
- Mascotas con cuadrícula, filtros, bloqueo, equipar mejor y desequipar todas.
- Fusión con tres huecos, vista previa, coste y confirmación.
- Incubadora con todas las probabilidades, coste en fichas y confirmación.
- Grupo con cuatro plazas, líder, invitaciones y salida.
- Renacimiento con resumen de consecuencias.
- Ajustes de sonido, efectos reducidos, invitaciones y tutorial.

Diseño adaptable con escalado y restricciones de tamaño, zonas seguras de pantalla, navegación de mando y foco visible. Evitar texto diminuto. Usar iconos con etiquetas, contraste suficiente y señales que no dependan del color. Soportar español e inglés mediante claves de localización. Animaciones breves, opción de reducir movimiento, volumen ajustable y ninguna luz estroboscópica.

## 15. Ideas originales y extensiones

Implementar después del núcleo estable, con interruptores de configuración
- Vetas resonantes. Tres golpes válidos dentro de una ventana activan una grieta visible. Recompensa fija al romper, con reglas de reparto habituales.
- Expedición de cartografía. Descubrir cámaras conectadas completa un mapa local de la sesión y concede un logro fijo. Evitar revelar espacios privados ajenos.
- Ascensor de estratos. Estaciones activadas al alcanzar profundidad permiten volver a cotas visitadas dentro de la sesión.
- Galería del hub. Exposición optativa de mascotas descubiertas y récords propios, con información pública mínima.
- Proyecto comunitario. Objetivo de servidor basado en bloques minados que desbloquea una celebración cosmética temporal para todos. Límite por acción validada y sin ventaja comprada.
- Veta migratoria. Evento de aparición anunciada en una mina activa, con duración visible y acceso gratuito para sus miembros.

Cada extensión necesita interfaz, validación de servidor, persistencia si corresponde, pruebas y mecanismo de apagado. Priorizar estabilidad del núcleo antes de añadir contenido.

## 16. Pruebas y aceptación

Pruebas unitarias
- Suma de probabilidades por huevo igual a 100 y selección correcta en fronteras.
- Fórmulas de daño, críticos, multiplicadores y límites numéricos.
- Venta, capacidad, fusión, renacimiento y compras internas sin saldo negativo.
- Migraciones repetibles y deduplicación de operaciones.

Pruebas multijugador en Studio con varios clientes
- Dos jugadores crean minas distintas y no pueden alterar bloques ajenos.
- Un jugador juega solo mientras otros cooperan en otra mina.
- Invitación aceptada, rechazada, caducada y con sesión llena.
- Entrada pública, privada y de amigos con permisos verificados.
- Salida, muerte, reconexión del dueño y cierre de sesión con visitantes.
- Dos golpes simultáneos sobre el último HP producen una sola rotura.
- Reparto proporcional, mochila llena y jefe con participante desconectado.
- Líder de party desconectado y bonificaciones por actividad real.
- Intentos de remotos con IDs falsos, spam, distancia excesiva y valores no finitos.
- Compra cancelada, recibo repetido, perfil no cargado y guardado fallido.
- Pase comprado, error de consulta y oferta sin ID configurado.
- Fusión con IDs repetidos, mascota equipada o bloqueada.
- Chat con permisos restringidos y fallo de filtrado de nombres personalizados.
- Interfaz en pantalla pequeña, mando y efectos reducidos.

Pruebas de carga y balance
- Simular ocupación máxima configurada del servidor y sesiones concurrentes.
- Medir memoria antes y después de abrir y cerrar minas repetidamente.
- Registrar FPS en dispositivo móvil de referencia, tiempos de servidor y tráfico.
- Medir tiempo hasta primera venta, primer pico y primera mina nueva.
- Ajustar costes y HP para que ningún jefe o desbloqueo exija compra.
- Verificar que recompensas de pago no aumenten fichas de azar ni probabilidades.

## 17. Entrega y publicación

1. Crear primero un recorrido vertical completo con hub, mina personal, minado, venta y guardado.
2. Integrar permisos de visita y party con pruebas de concurrencia.
3. Añadir catálogo, mascotas, fusión, progresión y misiones.
4. Integrar compras oficiales con adaptadores de prueba y configuración segura.
5. Completar chat, accesibilidad, optimización y pruebas de regresión.
6. Incorporar extensiones cuando el núcleo cumpla los criterios anteriores.
7. Entregar instrucciones de instalación de Rojo, conexión con Studio, ejecución de pruebas y publicación.
8. Documentar creación de pases y productos, IDs necesarios, permisos de API y entorno de pruebas separado. No incluir secretos ni IDs ficticios como si fueran reales.
9. Entregar lista de recursos pendientes de producción, licencias y sustituciones visuales. Si una herramienta no permite generar un modelo, construir una alternativa procedural editable.
10. Informar qué se ejecutó realmente, resultados, limitaciones y tareas manuales pendientes. No afirmar que se probó en Roblox Studio sin haberlo ejecutado.

## 18. Fuentes técnicas a verificar antes de publicar

- https://create.roblox.com/docs/production/monetization
- https://create.roblox.com/docs/production/monetization/developer-products
- https://create.roblox.com/docs/production/monetization/paid-random-items
- https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/chat/guidelines
- https://create.roblox.com/docs/chat/in-experience-text-chat

Consulta la documentación oficial vigente al implementar APIs y políticas. Si una API cambió, adapta la implementación y documenta el cambio.

## 19. Reglas de integración y casos límite

### Acciones e interfaz

Cada solicitud presenta estado pendiente, resultado confirmado o error recuperable. Deshabilitar el botón mientras se procesa y permitir reintentar con el mismo identificador de operación. Nunca confiar en que deshabilitar el botón impida solicitudes duplicadas. Los mensajes de error incluyen causa útil, por ejemplo mochila llena, sesión cerrada o saldo insuficiente, y una acción posible.

Las entradas de minería usan acciones semánticas mediante el sistema de entrada de Roblox. Asignación sugerida para PC clic mantenido y tecla de interacción, móvil botón grande contextual, mando gatillo y botón contextual. Evitar capturar entradas cuando un menú o campo de texto tiene foco. Cancelar minería al soltar, abrir un modal, perder foco, morir o cambiar de sesión. Restaurar controles al cerrar el modal.

Los portales usan interacción explícita y confirmación de servidor. Si una persona llega mientras el portal está ocupado, mostrar estado y no teletransportar repetidamente por contacto. Durante carga mostrar una pantalla cancelable hasta que el servidor confirme entrada. Un timeout devuelve al punto seguro y libera la reserva.

### Progresión de profundidad

Cada estrato dispone de una cámara de entrada y un ascensor. Inicialmente solo está disponible el primer estrato de la mina elegida. Alcanzar la salida del estrato actual mediante un objetivo de 25 bloques válidos minados en ese estrato y una interacción en la estación desbloquea el siguiente para esa sesión y registra el mejor avance del jugador. Para visitantes, el desbloqueo del espacio depende del avance de la sesión y el registro personal requiere participación. Los desbloqueos personales de estaciones se guardan por mina y permiten empezar una nueva sesión desde una estación ya visitada. Solo seleccionar estaciones autorizadas por servidor. La última estación habilita el objetivo de renacimiento cuando se cumplan los demás requisitos.

### Balance y fuentes de recursos

Configurar unidades por bloque inicialmente 1 en Piedra, 2 en Amatista, 3 en Magma y 4 en Cósmica. La rareza es una categoría visual con valor y HP configurados por recurso. Definir tres variantes de veta por estrato y sus nombres, sin solapar IDs. Si solo existe un mineral para un estrato, usar peso 100 hasta disponer de variantes. Determinar las estadísticas de cada variante en una única tabla. Las fichas de incubación se conceden por objetivos fijos gratuitos, por ejemplo primera venta, 50 bloques, primera mina y jefes. No permitir que un multiplicador comprado afecte estas condiciones ni su cantidad.

Las gemas provienen de renacimiento y misiones definidas. Talentos iniciales Fuerza (+5% de daño por nivel), Carga (+5% de capacidad por nivel) y Tasación (+5% de valor por nivel). Máximo 5 niveles cada uno, costes 25, 50, 100, 200 y 400 gemas. Requerir Fuerza 1 para abrir Tasación. Aplicar capacidad con redondeo hacia abajo y preservar carga existente al recalcular. Los bonus aditivos de talentos se calculan sobre la base. Los bonus de party se registran al conceder recursos mediante un crédito de venta separado para evitar perderlos al volver al hub. Aplicarlos una sola vez. Definir orden de multiplicación, límites y redondeo en una función pura probada.

El pase VIP incluye autoventa y el pase independiente la habilita también. Un usuario con ambos no recibe doble venta. El pase de capacidad ampliada duplica la capacidad de la mochila equipada con límite técnico. Las compras de duración temporal se registran como créditos consumibles de activación explícita. El reloj comienza al activar y usa tiempo del servidor. Para pociones iguales ampliar duración hasta un máximo de 60 minutos, sin multiplicar magnitud. La UI informa tiempo restante y vencimiento.

### Productos y derechos

Crear un catálogo de ejemplo con IDs vacíos para VIP, Party, Capacity, ExtraPets y AutoSell. Productos de ejemplo con ID vacío para una estela cosmética fija, una poción de velocidad x2 de 15 minutos y un crédito de impulso de servidor x2 de venta durante 15 minutos. Precios iniciales orientativos 49, 25 y 149 R$ respectivamente. El crédito de servidor puede quedar deshabilitado hasta que se pruebe la entrega durable. Registrar su alcance y momento de activación. Un impulso de servidor solo afecta a jugadores presentes en ese servidor mientras dure. Si ya hay otro activo, ofrecer activar el crédito más tarde. Mostrar tiempo y ámbito antes de comprar. No prometer recuperar un evento de servidor tras cierre si no existe implementación para ello.

### Permisos y privacidad

Matriz de acceso de mina
- Propietario puede entrar, administrar, invitar y cerrar.
- Invitado autorizado puede entrar y minar hasta revocación.
- Visitante público puede entrar si hay cupo y la mina sigue pública.
- Un miembro de party sin permiso no puede entrar en una mina privada.
- Revocar acceso expulsa al hub, cancela sus golpes y conserva recursos confirmados.
- Cambiar de pública a privada solicita confirmación sobre visitantes actuales y los expulsa si el dueño confirma. La ocupación se reserva y valida en servidor para evitar sobreventa de plazas.

Un usuario solo puede estar físicamente en una sesión a la vez. Puede poseer una y visitar otra. Al cambiar de sesión, invalidar objetivos, cancelar ataques pendientes y limpiar suscripciones. Unirse por lista y por invitación usa el mismo servicio de autorización. Si el propietario cambia de permisos durante una invitación, revalidar al aceptar. Bloquear solicitudes de invitación repetidas y respetar preferencias del receptor.

### Operación y observabilidad

Registrar eventos técnicos con identificadores de sesión y códigos de error, sin almacenar chat ni datos personales innecesarios. Medir carga de perfil, fallos de guardado, recibos pendientes, duración de generación, sesiones activas y solicitudes rechazadas. Las métricas de diseño incluyen tiempo hasta primera venta y abandono del tutorial, con agregación y herramientas oficiales cuando proceda. No recopilar datos sensibles.

Usar flags de configuración para extensiones y productos. Incluir comandos de depuración exclusivamente de Studio o autorizados en servidor, sin remotos administrativos expuestos a jugadores. Para pruebas crear adaptadores de reloj, azar y almacenamiento que permitan simular fallos y reintentos. Mantener el comportamiento de producción separado de los dobles de prueba.

### Criterio final de entrega

Ejecutar pruebas disponibles de análisis y lógica. Si Roblox Studio no está disponible en el entorno de Codex, entregar instrucciones precisas de prueba manual y marcar ese resultado como pendiente. Cada fase debe dejar el proyecto arrancable. No entregar botones sin implementación ni beneficios ficticios. El informe final enumera archivos, pruebas ejecutadas, resultados, configuración manual necesaria y limitaciones conocidas.

## 20. Contratos y ejemplos verificables

Nombres de red sugeridos. Todos reciben al Player autenticado por Roblox como primer argumento del servidor. Los identificadores son opacos y se validan contra el estado actual.

| Solicitud | Datos permitidos | Respuesta |
| --- | --- | --- |
| CreateMine | mineTypeId, requestId | sessionId o código de error |
| JoinMine | sessionId, requestId | estado de entrada |
| LeaveMine | sessionId | confirmación de salida |
| SetMineAccess | sessionId, accessMode | nueva política |
| MineHit | sessionId, blockId, sequence | vida y resultado del golpe |
| SellInventory | requestId | importe confirmado y saldo |
| BuyEquipment | itemId, requestId | propiedad y saldo |
| EquipPet | petId, equipped | lista de equipadas |
| HatchEgg | eggId, requestId | resultado concedido |
| FusePets | tres petIds, requestId | nuevo petId |
| PartyInvite | targetUserId | invitación con vencimiento |
| RespondInvite | inviteId, accepted | estado actual |
| Rebirth | requestId, confirmToken | perfil actualizado |

Los nombres son propuestas de implementación. Añadir contratos para permisos, cierre, liderazgo, ajustes y reclamaciones. Los códigos de error son enumeraciones estables como SessionFull, AccessDenied, BackpackFull y ProfileUnavailable. Mantener el identificador de operación durante reintentos de una misma intención. Limitar tamaño y vida de la caché de respuestas según el riesgo. Para operaciones económicas durables, deduplicar también en el perfil.

### Ejemplos de cálculo

- Un bloque con 100 HP recibe 80 de A y 50 de B. El daño efectivo es 80 y 20. Con un presupuesto de 10 unidades, corresponden 8 y 2 antes de cualquier bonificación de valor. Un tercer golpe posterior no concede recursos.
- Una mascota de poder base 80 tiene poder 160 en Dorado, 320 en Arcoíris y 640 en Vacío.
- Una venta de 10 unidades de valor base 5 y 4 unidades de valor base 12 produce 98 monedas antes de bonus. Con un único factor x1,25 aplicado a todo el lote, el resultado es 122 monedas si se redondea hacia abajo al final.
- Una party de cuatro con solo dos miembros activos cerca recibe x1,25 para esos dos. El resto mantiene x1 salvo que cumpla las condiciones.

Definir el orden de cálculo de daño como base de pico más poder de mascotas aplicable al ataque, con ataques de mascota calculados por separado. Multiplicar por talentos, renacimiento, party y poción activa en ese orden. Aplicar crítico al final y redondear una vez. Evitar que la potencia de todas las mascotas se sume también a cada golpe automático individual. Cada ataque de mascota usa solo el poder de esa mascota.

### Arte y montaje

Construir primero una plaza funcional con cuatro arcos reconocibles y estaciones accesibles por interacción. Crear variantes de roca y cristales mediante materiales y geometría reutilizable. Las piezas decorativas no deben participar en las consultas de minería. Agrupar recursos por etiquetas o identificadores estables. Las colisiones y áreas de interacción pertenecen al servidor. Usar sonidos autorizados con configuración de ID y alternativa silenciosa. Los efectos de impacto deben poder reducirse o desactivarse.

El diseño visual de las referencias muestra textos y cifras de ejemplo. Adaptar sus jerarquías y colores a una interfaz real, con estados de carga, error y vacío. Preparar una maqueta de HUD y pantallas para 16:9 y móvil vertical u horizontal según la orientación admitida. Evitar que ventanas tapen controles táctiles o la barra de chat.

### Recuperación y límites

Probar caída entre aceptación de compra y respuesta al cliente, repetición de recibos, salida durante guardado y bloqueo de perfil vencido. Una operación interrumpida debe poder distinguir pendiente, confirmada y rechazada. Los saldos mostrados proceden del servidor. Los datos de prueba se guardan en un entorno separado. Mantener copias de seguridad y un procedimiento documentado de restauración y revisión de versiones.

Para intercambios, implementar y probar reservas y registro durable en la fase correspondiente. Si una operación queda en estado incierto, suspender el uso de los artículos reservados hasta reconciliar. Mostrar estado pendiente a ambos usuarios. No compensar automáticamente una operación ya comprometida. Incluir pruebas de caída en cada transición y verificación del total de artículos únicos antes y después.

### Plan de trabajo para Codex

Al empezar, crea una lista de tareas trazable con estos apartados. Ejecuta las tareas en orden de dependencias, ejecuta las pruebas disponibles tras cada fase y corrige fallos. No detengas el trabajo tras entregar solo el esqueleto. Si una integración externa requiere acceso humano, termina el resto y enumera exactamente los pasos pendientes.

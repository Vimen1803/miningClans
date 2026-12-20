# Mining Clans & Pets · Edición Valle

**Entrega local del 20 de diciembre de 2026** · Abre **MiningClans_Actual.rbxl** con Roblox Studio. Usa F5 en modo Probar. La carpeta .bin contiene lugares de prueba que pueden generar saldos ficticios y reiniciar escenarios. Para tu perfil habitual utiliza el archivo de la raíz y espera a que indique **Guardado local** antes de detener la partida.

## Pantallas y referencias

Se revisaron el índice y las 27 imágenes del archivo Interfaces_Roblox_Referencias.zip. Las 25 propuestas principales orientan las vistas y las dos alternativas aportan los paneles compactos. Se conservaron los cupos, precios, probabilidades, filtros de acceso y recompensas del juego. La navegación corresponde a 29 vistas de menú, junto al HUD y los elementos del mundo.

| Referencias | Pantallas y controles incluidos |
| --- | --- |
| 01, 02, 17, 19, 22, 23 y las dos alternativas | Plaza, HUD, minería, resistencia de la veta, salud del jefe y contribución individual, chat de Roblox con VIP, guía de cuatro pasos, mando y controles táctiles. |
| 03–05, 24 | Mis minas, ficha del portal, mi expedición, exploración por tipo de permiso y ascensor. La categoría Amigos muestra minas con ese modo de acceso. El servidor comprueba la amistad antes de admitir a un visitante. |
| 06, 07, 11, 21, 25 | Mochila, venta física, tienda de equipo con pestañas de picos y mochilas, aspectos, VIP y productos con Robux y recarga de monedas. Se muestra la diferencia de saldo y la alternativa de seguir jugando. |
| 08–10, 20 | Mascotas, detalle, colección por variante, fusión con vista previa, incubadora, probabilidades y revelación animada. |
| 12, 18, 19 | Grupo e invitaciones, galería pública voluntaria e intercambio con ofertas, revisión y confirmación. La opción de intercambio indica su estado mientras el servicio está desactivado. |
| 13–16, 22 | Misiones diarias, semanales, renacimiento, talentos, ajustes, ayuda, menú general y confirmación contextual. |

## Acciones nuevas

- **Ascensor** camina a la estación y abre la ventana. También se activa con L o arriba en la cruceta. El número es el progreso común de rotura de bloques. Hacen falta 25 en la planta y participación personal para continuar. El servidor vuelve a validar la cercanía, el acceso y el progreso. Los estratos ya abiertos están disponibles para viajar.
- **Plaza** devuelve al mercado. Con carga, **Ir a vender** camina al comprador situado bajo la moneda gigante. El puesto de los picos cruzados sirve para comprar. La tienda del HUD funciona en cualquier lugar. Los otros seis edificios son la incubadora, el taller de fusión, el grupo, la cartografía, el renacimiento y la galería.
- **Ingresos de mascotas**. Todas las mascotas que posees generan monedas en línea, incluso al estar quieto, salvo las reservadas para un intercambio. El ingreso por minuto es la raíz del poder base redondeada hacia arriba, multiplicada por tres por cada nivel de variante y por tres al equipar. La fusión conserva los ingresos base de las tres copias. Lumi normal produce 6 por minuto y 18 equipada. El HUD muestra 0,1 y 0,3 monedas/s. El servidor acumula fracciones durante la sesión. Los ingresos quedan guardados en el saldo ordinario. No se genera dinero durante la desconexión ni se contabiliza como ventas o fichas.
- **Minerales**. Las 14 familias usan colores, materiales y patrones distintos de cristales, placas, barras o grupos. El servidor añade grietas en cuatro etapas y desprende piezas de la veta. El cliente dibuja los fragmentos breves sin colisión. Reducir efectos mantiene las grietas y elimina los fragmentos en vuelo.
- **Controles**. Tab o R1 abre el menú general. M o Y abre Minas. B cierra la ventana. RT, pulsación de ratón o el botón táctil permiten picar. Q o L1 activa el pulso. Al iniciar un desplazamiento asistido se puede cancelar con movimiento manual.

## Recursos y componentes

El módulo Kit comparte botones, tarjetas, barras, pestañas y animaciones. Interface gestiona ventanas, reintentos y confirmaciones. Hud contiene las barras e indicadores. Icons dibuja originales con geometría local y Effects utiliza ViewportFrame para los modelos. Las capturas de referencia no se cargan en el juego. El chat utiliza [TextChatService y su configuración oficial](https://create.roblox.com/docs/reference/engine/classes/ChatWindowConfiguration). Los personajes de prueba sin miniatura usan el icono de grupo.

El arte provisional reemplazable comprende los pictogramas de las cuatro puertas, VIP, grupo y ascensor, los carteles y los modelos de vista previa. Para sustituirlo por arte pintado se necesitan iconos transparentes independientes de cada objeto, un retrato por especie y variante y cuatro ilustraciones de las entradas de mina con permisos de uso en la experiencia. Los componentes actuales se generan sin subir imágenes ni requerir recursos privados.

## Evidencia y límites de las pruebas

- [Registro de Studio](Studio-Valle.log.txt) y [resultado de las diez suites locales](Validacion.txt). Se verificaron compilación, análisis de lógica compartida, catálogo, límites de saldo y las 68 variantes. El ensayo de balance histórico cubre la ruta minera. El impacto a largo plazo de las rentas requiere medir partidas reales.
- Se jugaron tramos con ratón en PC y perfil temporal. Se revisó la llegada al valle, la guía y su omisión, los controles de tienda, la selección de mina, las tarjetas de misión con sus dos iconos, el pico, la vida de las vetas, el detalle de Lumi equipada y sin equipar y la caminata al ascensor. Se corrigieron los márgenes del chat y los postes que interferían con la visibilidad de las vetas.
- El recorrido automatizado confirmó la apertura de los menús, redirección por saldo, rechazo de golpes laterales y lejanos, grietas, rotura, rechazo de ventas remotas y ruta física al puesto. El comprador pagó 24 monedas. Se verificaron incubación, mascota, ingreso al permanecer quieto, ascensor, 13 salas, jefe y entrega única. Las pruebas aceleran los requisitos de plantas y jefe.
- La prueba de interfaz abrió 29 vistas en cada tamaño simulado de 1280 × 660, 390 × 786 y 805 × 339. Ejecutó 557 llamadas a funciones de botones, con repeticiones y datos sintéticos, y ensayó ocho respuestas de error. Las llamadas comprueban que el control ejecuta su función y que las páginas destino existen. Esta cifra incluye controles repetidos y estados alternativos. La prueba no verifica físicamente cada combinación de clic, toque y mando.
- En la prueba separada de guardado se detuvo y reinició el modo Probar. Se recuperaron los saldos exactos, equipo, mascotas, fichas, bloqueos, colección, carga y ajustes. El ingreso periódico se pausó en esa prueba para comparar importes exactos. La acumulación se probó en el recorrido y por separado en Luau.
- Dos clientes de Studio superaron las cuatro pruebas de acceso, invitaciones, pulso compartido, rotura cooperativa, revocación y cierre. El ensayo sintético con ocho instancias y 32 salas registró 2 614 objetos iniciales en Workspace, 14 798 con las salas abiertas y 2 614 al cerrar. Los últimos ajustes de iconos, teclas y caras laterales se revisaron mediante compilación y pruebas de interfaz sobre la revisión final.
- **Pendiente**. Probar móvil y mando físicos, navegación y legibilidad en pantallas con recortes, carga con muchos jugadores y rendimiento prolongado, así como publicación privada con DataStore y productos configurados. La ampliación física del valle no modifica el límite de jugadores del servidor ni las ocho expediciones disponibles. No se publicaron cambios ni se realizaron cargos. Los [productos de Roblox](https://create.roblox.com/docs/production/monetization/developer-products) permanecen sin identificadores. Intercambios e impulso global siguen apagados en el juego normal.

Para repetir las comprobaciones consulta [Pruebas](PRUEBAS.md). La copia anterior a este rediseño está en Copias/Antes-de-Interfaces.zip, separada del ZIP actualizado.

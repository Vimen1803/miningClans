# Validación de Mining Clans & Pets · Lumi

**Actualización**. La validación más reciente del valle y las interfaces se encuentra en [INTERFACES.md](INTERFACES.md). El resto de esta página conserva el registro de la versión previa.

**20 de diciembre de 2026 · Roblox Studio en Windows.** La entrega local es MiningClans_Valle.rbxl. Para cambiar desde una versión anterior, activa el ascensor si ya llegaste a 25/25, espera **Guardado local**, detén la partida y abre el archivo nuevo. Las galerías se regeneran. Evita ejecutar dos partidas individuales que escriban el mismo perfil.

## Partidas con ratón

- En una partida individual entré en Piedra, extraje cuarzo rosa con el pico de madera y comprobé la carga y la ficha después de volver a abrir. Subí a la plaza, fui al puesto amarillo y vendí por 12 monedas. Con las dos fichas abrí el huevo rosa, equipé a Lumi y comprobé que seguía en la colección al reiniciar. Volví a la mina con Lumi y abrí allí la tienda y la mochila.
- Tras los cambios de tienda y alcance usé una copia de las fuentes finales sin la marca de guardado local, para aislarla de la partida abierta. Con saldo cero seleccioné el pico de hierro y vi **Te faltan 500 monedas**, cinco paquetes ilustrados y los botones **Volver** y **Ganar en las minas**. La segunda opción abrió Expediciones. Entré en Piedra y pulsé vetas a ambos lados de la vía. El personaje caminó hasta el bloque y lo golpeó de frente. El cuarzo de la derecha conservaba 7 de 8 puntos al volver a seleccionarlo.

## Pruebas automatizadas

| Área | Resultado y entorno |
| --- | --- |
| Catálogo y progresión | 9 suites locales superadas. Se comprobaron 7 picos, 6 mochilas, 4 minas, 40 entradas de mineral, 5 huevos, 68 variantes de 17 especies, inventario de 50, fusión, renacimiento, aspectos, contratos y traducciones. |
| Minería y tiendas | En Studio el servidor rechazó golpes laterales y lejanos. Se comprobaron las dos vetas rosas, el acceso a compras bajo tierra y el desvío por saldo insuficiente. Vender desde la mina o a distancia en la plaza mantuvo la carga intacta. El puesto abonó 24 monedas en la última prueba automatizada. |
| Expedición | Se probaron la incubación de Lumi, fichas y colección, asistencia de mascota, ascensor, salida, 13 cámaras y entrega única del jefe en un recorrido acelerado. |
| Guardado | Un perfil de diagnóstico separado conservó exactamente 924 300 monedas, 100 gemas y 12 fichas al detener y volver a jugar. Se verificaron también mascotas, equipo, carga, colección, recompensas, aspectos, ajustes y registros de operaciones. Esas cifras pertenecen a la prueba. |
| Cooperativo | El primer arranque sin clientes agotó el tiempo de espera. Con dos clientes locales conectados pasaron las cuatro pruebas del servidor sobre acceso, invitaciones, pulso, bonificación por rotura compartida, duplicados, revocación, sucesión y limpieza. |
| Comercio | Las simulaciones de cinco paquetes cubrieron recibos repetidos, reintentos, límite de saldo y separación de fichas. Se ensayaron seis puntos de recuperación del intercambio. |
| Carga | Con 8 instancias y 32 salas simuladas, los descendientes de Workspace pasaron de 1 729 a 3 681, luego a 9 513 y regresaron a 1 729 al cerrar. La memoria medida en Studio pasó de 2 470 a 2 536 MB al final de esta prueba breve. Falta medir sesiones largas. |

Los recorridos y baterías se ejecutaron sobre revisiones sucesivas. Los ajustes finales de la pulsación se comprobaron con ratón. Consulta [salida de Luau](Validacion.txt), [registro de Studio](Studio-Lumi.log.txt) y [procedimiento para repetir las pruebas](PRUEBAS.md).

## Límites

- Studio muestra las recargas en vista previa. Abrir la pantalla no genera cargos. La entrega conserva los identificadores de los [productos](https://create.roblox.com/docs/production/monetization/developer-products) a cero. No se han probado pagos reales ni publicado el juego.
- El complemento de este equipo conserva el perfil individual fuera del archivo del juego. En modo temporal el progreso se pierde al salir. Falta validar [DataStore](https://create.roblox.com/docs/cloud-services/data-stores) en una experiencia de prueba publicada.
- El intercambio y el impulso global siguen apagados. Quedan pendientes las pruebas con móvil y mando físicos, las de varios servidores y las de capacidad sostenida. Consulta [operación y recuperación](OPERACION.md).

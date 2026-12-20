# Seguimiento de Mining Clans & Pets

Entrega local del 20 de diciembre de 2026. La especificación original está en brief/PROMPT_CODEX.md en la carpeta de trabajo. El ZIP de entrega contiene el juego, las fuentes y las pruebas.

| Fase | Entrega | Verificación |
| --- | --- | --- |
| 1 · Núcleo | Plaza editable, inventario, expedición propia, golpe, venta y perfiles | Compilación, lógica pura y primera entrada en Studio |
| 2 · Cooperación | Sesiones aisladas, permisos, grupos, reparto y buzón | Acceso y repetición en Luau. Servidor de Studio con dos clientes locales |
| 3 · Progresión | Catálogo, huevos, fusión, equipo, estaciones, misiones, talentos y renacimiento | Pruebas de lógica y recorrido de cliente |
| 4 · Comercio | Pases y recibos, cosmética fija, crédito de velocidad | Simulación de recibo repetido y fallo. IDs a cero, venta real apagada |
| 5 · Interfaz | HUD, menús, entradas, chat estándar, español e inglés | Inspección en PC y recorrido por menús. Móvil y mando físicos pendientes |
| 6 · Opciones | Resonancia, mapa, galería, fiesta, veta temporal y ascensor. Intercambio experimental apagado | Seis puntos de recuperación simulados. Falta ensayo externo de operaciones distribuidas |
| 7 · Regresión | Diez suites locales, un cliente con servidor, dos clientes de Studio, carga simulada | [Resultados y límites](PRUEBAS.md) |
| 8 · Entrega | MiningClans_Valle.rbxl, código Rojo, modelo editable, scripts de pruebas y manuales | Recorrido manual en una copia de la versión final con perfil temporal, sin pruebas inyectadas |

## Decisiones de implementación

Las fases iniciales utilizaron una interfaz provisional para el recorrido básico. Las pantallas completas se integraron después de los servicios. Las pruebas se hicieron sobre compilaciones sucesivas y las tres copias de diagnóstico. El mundo es procedural. Las cámaras usan capas expuestas y viajes en ascensor en lugar de un terreno continuo. La cartografía registra plantas visitadas mediante contribución, la galería es un panel estadístico y el objetivo comunitario cambia la mochila. Las misiones diarias y los contratos semanales se ajustan a las minas abiertas al iniciar el periodo. La fiesta temporal se representa mediante cambio de color. La minería automática de pago, los nombres personalizados y los canales de chat específicos de grupo no están activos.

La capacidad real del servidor, el equilibrio a largo plazo y la persistencia en producción aún necesitan validación. El impulso global y los intercambios están apagados. No se han publicado lugares ni creado productos. Revisa [operación](OPERACION.md) antes de usar datos reales.


Consulta [Validación de la entrega](VALIDACION_FINAL.md) para el rediseño, Lumi, las dos tiendas y el guardado local.

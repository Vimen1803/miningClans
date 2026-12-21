# Plaza compartida, intercambios y recompensas

La referencia actual es MiningClans_Actual.rbxl. Los informes Lumi, Valle y los registros de versiones anteriores pueden mencionar el pulso, accesos al ascensor desde la interfaz, el antiguo tutorial o el daño de mascotas. Esos sistemas han cambiado.

## Recorrido

- **Plaza y HUD**. Ocho puestos, cuatro portales y ocho miradores. La guía de cinco pasos se completa con la primera mascota. Los mensajes de error aprovechan el título de la ventana o el indicador de estado. Los recursos y la tasa de mascotas aparecen arriba a la derecha.
- **Minas**. Menú, selección, portal, permisos, visitas y miradores. Los permisos se comprueban en el servidor. Desde la terraza se puede ver la primera planta sin entrar. El ascensor físico permite volver a la plaza y viajar a los pisos abiertos. Cada descenso exige 25 roturas y participación propia.
- **Comercio**. Mochila, venta en el puesto de la plaza, picos, mochilas, aspectos, VIP y productos. El saldo insuficiente lleva a la pestaña Robux con la diferencia y una vía gratuita. Los huevos aleatorios sujetos a restricciones requieren fichas ganadas. Hay 16 productos y 8 pases en el universo compartido. Los precios se consultan en Roblox. Los picos muestran daño por segundo con talentos, renacimientos y velocidad activa, antes de críticos, combo y grupo.
- **Mascotas**. Equipo, detalle, colección, incubadora, probabilidades, revelación y fusión. Una mascota equipada triplica su ingreso. El servidor acumula las fracciones cada segundo. Tres Lumi normales sin equipar producen 18 monedas por minuto en total. Una Lumi dorada produce 24 sin equipar y 72 equipada. El pase VIP duplica el ingreso y la velocidad de pico y amplía el equipo base de tres a cuatro mascotas.
- **Progreso y juego social**. Misiones, talentos, renacimiento, galería, grupo, invitaciones, chat de Roblox, ayuda, ajustes y confirmaciones. Cada operación intercambia una oferta por otra. Se permite ofrecer mascotas compradas si ambas cuentas cumplen la política de Roblox. El calendario de siete días se reinicia al día siguiente del séptimo o tras faltar un día UTC. VIP permite un segundo premio sin avanzar otra casilla.
- **Ventanas**. Tienda, Mascotas, Mochila y Minas llegan al borde superior de la pantalla. La cabecera respeta los botones de Roblox y muestra la tasa de ingresos. Las listas se desplazan bajo las pestañas fijas. La flecha vuelve a la pantalla anterior, la X cierra todo. Ajustes, Grupo y las confirmaciones son ventanas centradas.
- **Accesos**. Racha tiene su propio botón y un aviso de premio disponible. Minas → Miradores muestra los puestos ocupados. Las mascotas se ordenan por potencia. Las tarjetas grandes se distribuyen en dos a cuatro columnas y Fusión conserva la selección visible. Los tres botones + abren la misma lista de Robux con el recurso elegido en primer lugar.
- **Visitas**. Las minas públicas y de amigos son visibles en el directorio. La invitación de visita permite observar. Los golpes, el reparto del jefe y la bonificación requieren pertenecer al grupo propietario y tener la mina desbloqueada.
- **Jefes**. Cada mina activa genera un huevo cada 15 minutos sin jefe. El premio requiere un 1 % de daño. Se reparten 400 unidades de mineral prisma por daño y se suma un 25 % de la parte individual por actividad durante los últimos diez segundos. El exceso pasa a recuperación y se vende en el puesto. Las fichas y gemas se otorgan a cada participante que alcanza el mínimo.

| Mina | Vida | Fichas | Gemas |
| --- | ---: | ---: | ---: |
| Piedra | 300 | 3 | 10 |
| Amatista | 6 000 | 6 | 20 |
| Magma | 60 000 | 9 | 30 |
| Cósmica | 300 000 | 12 | 40 |

## Comprobaciones

- Compilación, análisis, diez suites de Luau, simulación de 80 recorridos, construcción Rojo y comprobación del ZIP.
- Pruebas aisladas de Studio con perfil temporal. Incluyen 16 salas, ocho sesiones simultáneas simuladas, acceso y revocación, golpes, cuarzo, grietas, venta, ascensor, incubación, tasas, jefe y recuperación de perfil. La prueba de escritura obsoleta provoca un MC.SaveFailed esperado. El ensayo del jefe acelera la aparición y prepara el daño.
- Interfaz con tres tamaños simulados. Las pruebas invocan funciones de botones con compras y solicitudes simuladas. Se comprueba también el cierre anticipado de la animación.
- Recorrido manual con controles de jugador en Studio desde la plaza hasta el cuarzo, el ascensor, el puesto de venta y la eclosión de Lumi.
- La revisión de interfaz en Studio cubrió 30 vistas en tres tamaños, 540 llamadas simuladas a botones y la última fila de Fusión con 50 mascotas. Se comprobó el borde superior y la vuelta a la posición anterior en la experiencia compartida. En una revisión anterior se ejecutaron dos sesiones con dos clientes locales. Se probó el cambio de oferta, el canje de una mascota comprada simulada por monedas, la separación de minas, el modo visitante, el ascensor, el jefe y la recompensa de ambos. Los clientes locales usan perfiles en memoria. La prueba del intercambio simula que ambas cuentas cumplen la política.
- Pendiente de validación en dispositivos físicos, filtrado del chat y políticas de dos cuentas reales, persistencia entre servidores de producción y transacciones reales. No se gastaron Robux.

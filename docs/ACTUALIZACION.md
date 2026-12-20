# Valle y huevos minerales

La referencia actual es MiningClans_Actual.rbxl. Los informes Lumi, Valle y los registros de versiones anteriores pueden mencionar el pulso, accesos al ascensor desde la interfaz, el antiguo tutorial o el daño de mascotas. Esos sistemas han cambiado.

## Recorrido

- **Plaza y HUD**. Ocho puestos, cuatro portales y ocho miradores. La guía de cinco pasos se completa con la primera mascota. Los mensajes de error aprovechan el título de la ventana o el indicador de estado. Los recursos y la tasa de mascotas aparecen arriba a la derecha.
- **Minas**. Menú, selección, portal, permisos, visitas y miradores. Los permisos se comprueban en el servidor. Desde la terraza se puede ver la primera planta sin entrar. El ascensor físico permite volver a la plaza y viajar a los pisos abiertos. Cada descenso exige 25 roturas y participación propia.
- **Comercio**. Mochila, venta en el puesto de la plaza, picos, mochilas, aspectos, VIP y productos. El saldo insuficiente lleva a la pestaña Robux con la diferencia y una vía gratuita. Los huevos aleatorios sujetos a restricciones requieren fichas ganadas. Los identificadores comerciales están a cero y la compra está desactivada.
- **Mascotas**. Equipo, detalle, colección, incubadora, probabilidades, revelación y fusión. Una mascota equipada triplica su ingreso. El servidor acumula las fracciones cada segundo. Tres Lumi normales sin equipar producen 18 monedas por minuto en total. Una Lumi dorada produce 24 sin equipar y 72 equipada. El pase VIP duplicaría el ingreso y la velocidad de pico y ampliaría el equipo base de tres a cuatro mascotas.
- **Progreso y juego social**. Misiones, talentos, renacimiento, galería, grupo, invitaciones, chat de Roblox, ayuda, ajustes y confirmaciones. Los intercambios siguen sujetos a la opción de configuración desactivada en producción.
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
- Pendiente de validación en dispositivos físicos con mando y pantalla táctil, dos cuentas simultáneas en esta versión, persistencia entre servidores reales y compras reales con identificadores de la experiencia. Los pases de corona, alas y equipamiento automático requieren productos publicados y configurados.

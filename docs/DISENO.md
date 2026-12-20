# Diseño y balance · Lumi

## Flujo y límites de confianza

ServerMain compone módulos sin dependencias cíclicas. Profiles adquiere el perfil antes de admitir operaciones. El servidor obtiene siempre al Player del evento. Los clientes envían Action con nombre, identificador de solicitud y hasta cuatro cadenas cortas. El servidor valida número de argumentos, alfabeto, catálogo, pertenencia y permisos. Los límites son 24 mensajes por segundo por usuario, un intervalo de 160 ms en la mayoría de acciones y cadencia de pico aparte. La comprobación de desplazamiento es heurística.

Update devuelve al propietario full o delta numerado, result con la misma operación, notice o social. Si falta una versión, el cliente pide sync. Solo se anuncian a los miembros de la planta los impactos. La lista muestra al propietario, tipo, política y ocupación. Los nombres proceden de cuentas de Roblox. El chat usa TextChatService. No hay chat paralelo ni texto libre publicado por el juego.

| Área | Operaciones |
| --- | --- |
| Expedición | create, join, cancel, manage, lift, hub |
| Cooperación | team, invite, reply, trade |
| Extracción | pulse, hit con sesión, nodo y secuencia creciente |
| Inventario | sell, buy, equip, pet, hatch, fuse |
| Cuenta | save, weekly, style, claim, rebirth, talent, setting, activate, sync |

Sessions reserva hasta ocho espacios separados 640 studs. El servidor valida posición, vida, proximidad, pertenencia y línea de visión. El dueño conserva una plaza de las cuatro. La política inicial es privada. Un invitado necesita además acceso al tipo de mina. El servidor de partida mantiene las sesiones durante 60 s al desconectar el dueño y 300 s si se quedan vacías. La reconexión solo reanuda en ese mismo servidor. Al cerrar se destruyen instancia, nodos y referencias. El grupo no concede permisos privados.

World genera galerías bajo demanda con dos paredes de bloques de 4 studs y una segunda capa oculta hasta exponerla. Cada estrato se modela como una cámara compacta separada en altura, con 4 studs por metro de diferencia de cota. Hay 32 nodos iniciales por planta y hasta 64 normales. Se conservan las cámaras visitadas hasta el cierre. La semilla y el índice de planta determinan la secuencia de minerales. Regeneración a los 45 s, aplazada si hay un personaje cerca. El ascensor exige 25 roturas y participación personal para registrar la salida. Los récords no abren permisos de otra cuenta.

## Economía

Catálogo detallado en src/shared/Config.luau. Las fichas son de juego y no se venden. No hay saldo de Robux interno.

| Recurso | Fuentes | Destinos |
| --- | --- | --- |
| Monedas | Puesto físico de la plaza y paquetes de monedas configurados | Picos, mochilas, minas, fusión y renacimiento |
| Fichas | Primera expedición y venta, primera mina pagada con monedas ganadas, cada 50 bloques, diarias, semanales y jefe | Huevos de 1, 2, 5, 15 y 30 |
| Gemas | 100 por renacimiento, 10 por diaria o mapa terminado y 35 por contrato semanal | Fuerza, Carga y Tasación de 25 a 400 por nivel y cuatro aspectos cosméticos |

El pico y cada mascota atacan por separado. El golpe aplica potencia, Fuerza, renacimientos, grupo, pase de grupo, combo y crítico. El redondeo hacia abajo ocurre al final. La poción duplica la frecuencia de pico, hasta tres golpes por segundo. El grupo cercano activo en la misma planta durante los últimos 10 segundos aporta ×1, ×1,25, ×1,50 o ×2. El pase suma un factor de daño de 1,25 solo una vez con al menos dos participantes. La venta conserva el exceso por grupo en centésimas. Tasación se aplica después y el total se trunca una vez.

Cada estrato tiene variantes normal, pura y prisma con pesos 70/25/5, vida ×1/2/3 y valor ×1/3/7. Los recursos por rotura son 1/2/3/4 según mina. La grieta resonante añade una unidad fija tras tres golpes en cuatro segundos. El reparto usa restos mayores y desempate por identificador estable. Cada jefe aparece tras 900 s de ocupación sin otro jefe. Reparte 400 unidades base y hasta 100 adicionales entre participantes activos. Umbral del 1 % o 5.000 × índice de mina, el menor. Los excesos pasan a recuperación hasta un millón y se venden junto a la carga.

## Opciones y recursos

- Cambia flags en Config. resonance activa grietas. atlas otorga 10 gemas la primera vez que se contribuye en todas las plantas de la misma expedición. gallery comparte voluntariamente número de descubrimientos y profundidad. community activa color de mochila durante un minuto cada 250 bloques del servidor. migration crea una veta temporal de 90 s cada cinco minutos del reloj UTC en minas ocupadas. El ascensor es parte del recorrido base.
- La plaza, galerías, arcos, equipo y compañeros son geometría procedural original. El audio de contacto usa un sonido incluido en Roblox. No se distribuye ninguna grabación. Las referencias aportadas se usaron para orientar el diseño y no se cargan en el juego. No se importaron modelos de la tienda.
- Los compañeros utilizan una base cúbica con detalles de especie. La animación local de pico y mochila sigue al dueño. La fiesta, los compañeros y el aspecto del equipo se dibujan localmente. La galería comunica estadísticas resumidas.
- Para producción quedan como mejoras artísticas una biblioteca sonora propia con permisos verificados, iconos e ilustraciones de portada, animaciones de avatar con rig y siluetas adicionales por variante. Las herramientas de compilación quedan fuera del paquete y se obtienen de sus proyectos originales.


## Cambios de la edición Lumi

Las dos paredes de entrada a Piedra contienen una veta de cuarzo rosa de 8 puntos de vida y 12 monedas por unidad. Se añaden al catálogo de 13 minerales con tres calidades cada uno. El quinto huevo concede a Lumi de cuarzo rosa con poder 28 por dos fichas, sin alterar los sorteos anteriores. Cuatro variantes por especie dan 68 entradas. El inventario admite 50 mascotas.

El cliente centra el personaje y mueve el pico. El servidor exige que el objetivo sea visible, que el jugador mire hacia él y que la distancia a la superficie desde la altura del hombro no supere 4,1 studs. El umbral de selección de 18 studs solo sirve para iniciar el acercamiento. Las mascotas conservan su propio radio de 12 studs. El pulso señala hasta cuatro vetas a 30 studs durante ocho segundos. La espera es de 30 segundos y se comparte la señal con miembros del grupo a 25 studs de la misma planta.

La tienda usa tarjetas en columnas, con contornos de color y modelos 3D locales. El puesto amarillo es el único comprador de minerales y comprueba la distancia de 11 studs. La mochila permite ver la cotización desde cualquier planta. Los contratos semanales cambian el lunes UTC y conceden 35 gemas y 3 fichas por objetivo. Las gemas pueden gastarse en aspectos de 10, 20, 35 o 50, sin modificar la potencia.

Las referencias de navegación incluyen el [inventario de Pet Simulator 99](https://www.biggames.io/post/pet-simulator-99-update-99) y las imágenes del paquete. Los dibujos son propios y se generan con elementos de interfaz y [ViewportFrame](https://create.roblox.com/docs/ui/viewport-frames).

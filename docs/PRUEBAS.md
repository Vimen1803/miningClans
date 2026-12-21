# Validación

El resumen actual está en [Actualización](ACTUALIZACION.md). Los comandos regeneran los archivos de prueba en la carpeta local ignorada .bin. Cierra cada sesión antes de iniciar otra.

## Reproducción

1. Ejecuta `.\tools\check.ps1`. Compila Luau, analiza los módulos compartidos y de lógica pura, ejecuta las diez suites y produce MiningClans_Actual.rbxl. El analizador CLI independiente carece de los tipos del motor. El análisis estático del proyecto completo con tipos de Roblox queda pendiente.
2. Ejecuta `python tools/qa.py`, abre **.bin/Pruebas.rbxl** en Studio y pulsa F5 en modo Probar. Abre Salida y busca MC.PASS. La copia ejecuta pruebas de servidor y de cliente. Incluye inyección de datos, desplazamientos y comprobaciones de rechazo deliberado. MC.SaveFailed durante la prueba del escritor obsoleto es esperado. Detén con Mayús+F5.
3. Ejecuta `python tools/multi.py`. Abre **.bin/Multijugador.rbxl**, inicia Servidor y clientes con F7 y conecta dos clientes. Si el contador empieza en cero, pulsa el monitor con +, elige 2 y Añadir. Busca cuatro líneas MC.MULTI PASS en el servidor. Cierra la simulación con el control rojo de finalización. Los ensayos llaman a los servicios del servidor con los dos Player conectados. No automatizan dos personas pulsando botones.
4. Con el complemento de guardado local instalado, ejecuta `python tools/savecheck.py`. Abre **.bin/Guardar.rbxl** en Studio, pulsa F5 y espera a MC.CHECK PASS snapshot written and read back. Detén, abre el mismo archivo sin regenerar y vuelve a probar. El servidor y el cliente deben indicar que se recuperó la instantánea. Esta prueba usa el espacio Check y datos sintéticos.
5. Ejecuta `python tools/ui.py`, abre **.bin/Interfaz.rbxl** y pulsa F5. Busca las líneas MC.UI PASS. Este lugar usa datos sintéticos, redirige las acciones a funciones locales y simula tres tamaños de interfaz. Los pagos siguen apagados.
6. Usa exclusivamente **MiningClans_Actual.rbxl** para jugar y publicar. Los generadores de diagnóstico crean copias aisladas y requieren los ejecutables locales indicados en README.

## Resultados de la primera versión

| Prueba | Resultado |
| --- | --- |
| Funciones puras | Pasan daño, precio, límites, reparto, fronteras de probabilidad, saldo, compra, migraciones, deduplicación, acceso, fusión, renacimiento, entrega, recibos y traducción de catálogo |
| Intercambios | Pasan seis cortes simulados desde preparación hasta aplicación en ambos perfiles, con doble repetición. Se conserva cada ID. No se usó DataStore real |
| Cliente individual | Menús, creación y reanudación, extracción, venta de dos unidades por cuatro monedas, guardado en memoria, huevo y equipamiento correctos |
| Pruebas aceleradas | Registro de salida a 200 m, generación de las 13 cámaras, entrega única de jefe, segundo bloqueo rechazado, recarga y escritor obsoleto rechazado |
| Dos clientes de Studio | Aislamiento, acceso privado, rechazo, caducidad y aceptación, golpe compartido, factor 1,25, rotura única, revocación, sucesión y cierre correctos |
| Servidor simulado | Ocho propietarios, novena creación rechazada, 32 cámaras de Piedra, ocupación completa, gracia y tres ciclos de apertura y cierre. Workspace volvió de 9.205 a 1.421 descendientes |

En la muestra inicial, Stats informó 2.404,2 MB al inicio, 2.492,0 MB con ocho minas, 2.508,0 MB con 32 cámaras y 2.529,4 MB justo después del cierre. Son cifras del proceso de Studio durante el arranque. La diferencia de 125,2 MB requiere un ensayo prolongado y no permite concluir que la memoria se estabilice. Con dos clientes, las dos generaciones medidas tardaron 157 y 182 ms. En la prueba individual hubo una lectura puntual de 0,81 Kbps enviados y 0,55 recibidos al guardar. No es una medición de red sostenida.

En el recorrido acelerado de un cliente, la primera venta llegó a los 14 s desde la conexión. El servidor de prueba movió al personaje junto al puesto. El simulador de balance de 80 recorridos estimó 20 s hasta la primera venta, 307 s hasta Hierro y 4.168 s hasta poder comprar Amatista. Supone 14 s por ida a venta, 0,6 s de transición por nodo, uso de mascotas básicas y daño medio continuo. No mide destreza ni tiempos reales de personas. El ritmo de la segunda mina requiere pruebas de juego.

## Lanzamiento público

Se compararon los scripts compartidos con el commit 72240c3. Studio confirmó la publicación y Roblox confirmó acceso público. La ficha mostró el botón Jugar habilitado. El PC de ensayo pidió descargar Roblox Player, por lo que quedó pendiente la conexión al servidor público. No se realizaron compras ni se gastaron Robux.

MarketplaceService informó de los 16 productos y 8 pases en venta con los precios de la guía de operación. Pasaron los ensayos de recibos e intercambios simulados. Se revisó la tienda en el emulador de Studio con iPhone 13 en horizontal y vertical e iPad Air de quinta generación.

## Validaciones pendientes

- Cronometrar recorridos completos sin atajos hasta las cuatro minas y cada jefe, con y sin mascotas. Revisar la frecuencia de venta y la dificultad de jefe con equipo del tramo.
- Probar táctil en un teléfono real, mando físico y otros tamaños de pantalla. Medir FPS, uso de memoria, red sostenida, chat restringido y navegación de foco. La [maqueta](HUD.html) sirve para revisar distribución, no acredita funcionamiento en móvil.
- Probar amigos reales, cambio de permisos durante consulta, muerte, reentrada del dueño en 60 s y cierre a cinco minutos. Repetir con cuatro clientes cooperando y máxima población por servidor.
- Forzar cortes de almacenamiento, vencimiento de bloqueo y cierre durante guardado en una experiencia de prueba separada. Repetir recibos y entregas de jefe después de reiniciar un servidor. Verificar los extractos persistentes. Continuar con pases, cancelación oficial, políticas y permisos de cuenta según OPERACION.

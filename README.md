# Mining Clans & Pets

[Jugar a Mining Clans Simulator en Roblox](https://www.roblox.com/games/98129017778200/). En el lanzamiento, la ficha pública indica madurez mínima y edades 16+. La disponibilidad depende de la cuenta y la región.

Abre **MiningClans_Actual.rbxl** en Roblox Studio y pulsa **F5** en modo **Probar**. El mapa se puede editar en Workspace → Plaza. En este PC está instalado el complemento de guardado local. En una prueba individual, **Guardado local** indica que el último cambio se escribió en el perfil del equipo. Usa solo una partida individual por cuenta a la vez. Antes de detener, espera ese estado o usa **Ajustes → Guardar ahora**. Si aparece **Studio · temporal**, el progreso de esa sesión no persistirá. Consulta [operación](docs/OPERACION.md) para otros equipos.

## Plaza compartida

La [guía de la actualización](docs/ACTUALIZACION.md) resume las 30 vistas y las pruebas. La plaza reúne a los jugadores de un servidor. A un lado están los puestos y al otro, cuatro túneles que abren Piedra, Amatista, Magma y Cósmica. La fuente marca el centro.

## Primer recorrido

1. Abre **Minas → Piedra → Iniciar mi mina**. También puedes cruzar el umbral del túnel de piedra o activarlo con E o X.
2. Pulsa una veta visible a menos de 18 studs para acercarte y golpearla de frente. Mantén pulsado para repetir. En mando usa RT y en pantalla táctil el botón del pico con la mira central. En la primera planta hay dos vetas de cuarzo rosa cerca de la entrada.
3. **Mochila** muestra la carga y el valor. Sigue las vías al ascensor, elige **Volver a la plaza** y después pulsa **Ir a vender** para caminar hasta el puesto de toldo azul y el aro amarillo. También puedes ir a pie y pulsar E. Solo allí funciona **Vender todo**. Puedes vender sin llenar el saco.
4. La primera expedición y la primera venta conceden una ficha cada una. En **Mascotas → Incubadora** elige Piedra por una o Cuarzo rosa por dos para obtener a Lumi. Revisa las probabilidades, confirma y pulsa **Equipar mejor**. Las mascotas siguen al jugador en la plaza y buscan minerales en la mina. Producen monedas aunque estés quieto y no llenan la mochila. Lumi produce 6 por minuto en el inventario y 18 equipada. El HUD muestra 0,1 y 0,3 monedas/s respectivamente. El servidor acumula fracciones durante la sesión.
5. **Tienda** está disponible también dentro de la mina. Con 500 monedas compra Hierro y pulsa **Equipar**. Si faltan monedas aparecen las recargas y la opción de ganar monedas jugando. Los tres botones + abren directamente sus paquetes en la tienda. Las compras requieren el cliente de Roblox y están desactivadas dentro de Studio.
6. Reanuda tu galería desde **Minas**. Camina hasta el ascensor y pulsa E, X o el control táctil para elegir entre cuatro pisos y la plaza. El contador mide las roturas de la planta. Con 25 roturas y participación propia se habilita el descenso o la salida final. Los bloques son temporales. Las estaciones y récords se guardan en el perfil.
7. Empiezas en privado. Usa **Minas → Administrar** para invitar espectadores y **Grupo** para formar equipo. Solo el dueño y su grupo pueden picar en la mina. Para intercambiar, elige Grupo → Intercambios y revisa ambas ofertas. El botón **Racha** abre los premios diarios. **Misiones** incluye contratos semanales, tareas diarias y talentos. Consulta [la validación](docs/ACTUALIZACION.md) para distinguir la partida normal de las pruebas aceleradas.

## Navegación

Consulta el [catálogo de la tienda](docs/TIENDA.md) para ver los iconos, los precios base y los identificadores de los 24 artículos.

Usa la flecha para regresar a la vista anterior o pulsa B en el mando. La X cierra el menú completo. Desplázate por las listas con la rueda o deslizando el dedo. En **Tienda → Robux** aparecen las tres monedas, las mascotas garantizadas, el VIP y los extras en una sola lista. Los botones **+** ponen el recurso elegido al principio.

## Mascotas y jefes

La guía termina al obtener la primera mascota. Hay fichas de iniciación por 5, 15 y 25 bloques y otra por cada múltiplo de 50. Al fusionar tres mascotas idénticas obtienes una de la variante siguiente que genera lo mismo que cuatro de la anterior. La confirmación indica el coste y la vista previa compara los ingresos.

Los jefes son huevos de mineral. Alcanza el 1 % del daño para participar en el reparto. Consulta [premios y validación](docs/ACTUALIZACION.md). En **Minas → Miradores** puedes caminar a las terrazas de las minas activas y observar la primera planta sin entrar.

## Entorno editable

- El archivo de juego abre directamente y no requiere complementos. Conserva una copia aparte si vas a editar dentro de Studio. La compilación reemplaza MiningClans_Actual.rbxl.
- **src/server** contiene los servicios de autoridad. **src/client** reúne interfaz, entradas y efectos. **src/shared** incluye configuración y funciones numéricas.
- **world/Plaza.rbxmx** es el modelo editable. El generador reproducible es **tools/plaza.py**. Ejecutarlo sobrescribe ese modelo.
- [Fases y resultados](docs/PROGRESO.md) · [Pruebas](docs/PRUEBAS.md) · [Publicación y recuperación](docs/OPERACION.md) · [Arquitectura y balance](docs/DISENO.md) · [Esquema histórico del HUD](docs/HUD.html).

## Compilar o sincronizar

Desde PowerShell en la carpeta del proyecto ejecuta `.\tools\check.ps1`. Las utilidades ya están en .bin en este equipo. En otro PC extrae las distribuciones Windows x64 de [Rojo 7.8.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.1) y [Luau 0.751](https://github.com/luau-lang/luau/releases/tag/0.751) en .bin. [StyLua 2.7](https://github.com/JohnnyMorganz/StyLua/releases/tag/v2.7.0) es opcional.

Para trabajar con [Rojo](https://rojo.space/docs/v7/), cierra la copia jugable, instala el complemento de Studio con el primer comando y deja el segundo en ejecución. En una copia de desarrollo, abre Plugins → Rojo → Connect en localhost, puerto 34872. Revisa el árbol de cambios antes de sincronizar. El flujo de Rojo toma los archivos como origen. Detén el servidor con Ctrl+C.

```powershell
.\.bin\rojo.exe plugin install
.\.bin\rojo.exe serve
```

Para compilar sin conectar Studio usa `.\.bin\rojo.exe build -o MiningClans_Actual.rbxl`. Para los generadores y pruebas de Studio hace falta Python 3. Se probó con Python 3.13. El ZIP de entrega excluye herramientas binarias, diagnósticos generados y referencias originales. No se necesitan para jugar.

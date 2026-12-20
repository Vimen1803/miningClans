# Mining Clans & Pets

Abre **MiningClans_Actual.rbxl** en Roblox Studio y pulsa **F5** en modo **Probar**. El mapa se puede editar en Workspace â†’ Plaza. En este PC estÃ¡ instalado el complemento de guardado local. En una prueba individual, **Guardado local** indica que el Ãºltimo cambio se escribiÃ³ en el perfil del equipo. Usa solo una partida individual por cuenta a la vez. Antes de detener, espera ese estado o usa **Ajustes â†’ Guardar ahora**. Si aparece **Studio Â· temporal**, el progreso de esa sesiÃ³n no persistirÃ¡. Consulta [operaciÃ³n](docs/OPERACION.md) para otros equipos.

## EdiciÃ³n Valle

Las [29 vistas, pruebas y lÃ­mites](docs/INTERFACES.md) estÃ¡n documentadas. El mercado ocupa un valle con ocho edificios. Busca la moneda gigante para vender y los picos cruzados para comprar equipo. El botÃ³n de tienda sigue disponible en todas partes.

## Primer recorrido

1. Abre **Minas â†’ Piedra â†’ Iniciar mi mina**. El portal Ã¡mbar tambiÃ©n funciona con E o X.
2. Pulsa una veta visible a menos de 18 studs para acercarte y golpearla de frente. MantÃ©n pulsado para repetir. En mando usa RT y en pantalla tÃ¡ctil el botÃ³n del pico con la mira central. Usa Q, L1 o **Pulso** para seÃ±alar hasta cuatro vetas. En la primera planta hay dos vetas de cuarzo rosa cerca de la entrada.
3. **Mochila** muestra la carga y el valor. Pulsa **Plaza** y despuÃ©s **Ir a vender** para caminar hasta el puesto de la moneda gigante y el aro amarillo. TambiÃ©n puedes ir a pie y pulsar E. Solo allÃ­ funciona **Vender todo**. Puedes vender sin llenar el saco.
4. La primera expediciÃ³n y la primera venta conceden una ficha cada una. En **Mascotas â†’ Incubadora** elige Piedra por una o Cuarzo rosa por dos para obtener a Lumi. Revisa las probabilidades, confirma y pulsa **Equipar mejor**. Las mascotas ayudan mientras picas y producen monedas aunque estÃ©s quieto. Lumi produce 6 por minuto en el inventario y 18 equipada. El HUD muestra 0,1 y 0,3 monedas/s respectivamente. El servidor acumula fracciones durante la sesiÃ³n.
5. **Tienda** estÃ¡ disponible tambiÃ©n dentro de la mina. Con 500 monedas compra Hierro y pulsa **Equipar**. Si faltan monedas aparecen las recargas y la opciÃ³n de ganar monedas jugando. Los pagos con Robux estÃ¡n desactivados en esta entrega.
6. Reanuda tu galerÃ­a desde **Minas**. Pulsa **Ascensor**, L o la cruceta hacia arriba para caminar hasta Ã©l y abrir la selecciÃ³n de estratos. El contador mide las roturas de la planta. Con 25 roturas y participaciÃ³n propia se habilita el descenso o la salida final. Los bloques son temporales. Las estaciones y rÃ©cords se guardan en el perfil.
7. Empiezas en privado. Usa **Minas â†’ Administrar** para dar acceso y **Grupo** para formar equipo. **Misiones** incluye contratos semanales, tareas diarias y talentos. Consulta [la validaciÃ³n](docs/VALIDACION_FINAL.md) para distinguir la partida normal de las pruebas aceleradas.

## Entorno editable

- El archivo de juego abre directamente y no requiere complementos. Conserva una copia aparte si vas a editar dentro de Studio. La compilaciÃ³n reemplaza MiningClans_Actual.rbxl.
- **src/server** contiene los servicios de autoridad. **src/client** reÃºne interfaz, entradas y efectos. **src/shared** incluye configuraciÃ³n y funciones numÃ©ricas.
- **world/Plaza.rbxmx** es el modelo editable. El generador reproducible es **tools/plaza.py**. Ejecutarlo sobrescribe ese modelo.
- [Fases y resultados](docs/PROGRESO.md) Â· [Pruebas](docs/PRUEBAS.md) Â· [PublicaciÃ³n y recuperaciÃ³n](docs/OPERACION.md) Â· [Arquitectura y balance](docs/DISENO.md) Â· [Esquema histÃ³rico del HUD](docs/HUD.html).

## Compilar o sincronizar

Desde PowerShell en la carpeta del proyecto ejecuta `.\tools\check.ps1`. Las utilidades ya estÃ¡n en .bin en este equipo. En otro PC extrae las distribuciones Windows x64 de [Rojo 7.8.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.1) y [Luau 0.751](https://github.com/luau-lang/luau/releases/tag/0.751) en .bin. [StyLua 2.7](https://github.com/JohnnyMorganz/StyLua/releases/tag/v2.7.0) es opcional.

Para trabajar con [Rojo](https://rojo.space/docs/v7/), cierra la copia jugable, instala el complemento de Studio con el primer comando y deja el segundo en ejecuciÃ³n. En una copia de desarrollo, abre Plugins â†’ Rojo â†’ Connect en localhost, puerto 34872. Revisa el Ã¡rbol de cambios antes de sincronizar. El flujo de Rojo toma los archivos como origen. DetÃ©n el servidor con Ctrl+C.

```powershell
.\.bin\rojo.exe plugin install
.\.bin\rojo.exe serve
```

Para compilar sin conectar Studio usa `.\.bin\rojo.exe build -o MiningClans_Actual.rbxl`. Para los generadores y pruebas de Studio hace falta Python 3. Se probÃ³ con Python 3.13. El ZIP de entrega excluye herramientas binarias, diagnÃ³sticos generados y referencias originales. No se necesitan para jugar.


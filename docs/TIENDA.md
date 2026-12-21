# Tienda de Mining Clans Simulator

El [catálogo de Creator Hub](https://create.roblox.com/dashboard/creations/experiences/10791487270/monetization/shop?tab=item-catalog) tiene 8 pases permanentes y 16 productos de desarrollador registrados. Los pases se compran una vez. Los productos admiten compras repetidas.

Cada oferta tiene su propio icono de 512 × 512 píxeles. La [ficha del juego](https://www.roblox.com/es/games/98129017778200/Mining-Clans-Simulator#store) mostró los ocho pases con imagen durante la comprobación. Roblox [decide qué productos adicionales aparecen en la ficha](https://create.roblox.com/docs/production/monetization/shop). El estado «Registrado» permite que los muestre. La lista visible puede variar.

## Catálogo publicado

Los precios base reflejan la configuración de Roblox al subir los iconos. Consulta la oferta en Roblox para ver el precio vigente.

| Icono | Oferta | Tipo | ID de venta | ID de imagen | Precio base en Robux |
| --- | --- | --- | ---: | ---: | ---: |
| <img src="../assets/shop/VIP.png" width="56" alt=""> | VIP minero | Pase | 2130095266 | 84525305785203 | 399 |
| <img src="../assets/shop/Party.png" width="56" alt=""> | Grupo minero | Pase | 2130263744 | 75103764112883 | 299 |
| <img src="../assets/shop/Capacity.png" width="56" alt=""> | Mochila doble | Pase | 2130425488 | 130790512795969 | 199 |
| <img src="../assets/shop/ExtraPets.png" width="56" alt=""> | Tres acompañantes | Pase | 2129733533 | 86812171078157 | 249 |
| <img src="../assets/shop/PetCrown.png" width="56" alt=""> | Corona solar | Pase | 2130491672 | 91037512656454 | 49 |
| <img src="../assets/shop/PetWings.png" width="56" alt=""> | Alas de hielo | Pase | 2130131676 | 81743386980896 | 79 |
| <img src="../assets/shop/AutoBest.png" width="56" alt=""> | Mejor equipo | Pase | 2132717454 | 80282677515963 | 99 |
| <img src="../assets/shop/Trail.png" width="56" alt=""> | Estela minera | Pase | 2130281768 | 133465133454417 | 49 |
| <img src="../assets/shop/PetLumi.png" width="56" alt=""> | Lumi de cuarzo rosa | Producto | 3749135977 | 118091118344555 | 29 |
| <img src="../assets/shop/PetDragon.png" width="56" alt=""> | Dragón amatista | Producto | 3749136012 | 79880323983145 | 99 |
| <img src="../assets/shop/PetPhoenix.png" width="56" alt=""> | Fénix | Producto | 3749136015 | 128686905033353 | 199 |
| <img src="../assets/shop/PetTitan.png" width="56" alt=""> | Titán | Producto | 3749136020 | 137078507425220 | 499 |
| <img src="../assets/shop/Speed.png" width="56" alt=""> | Pico veloz | Producto | 3749136030 | 122227279588341 | 25 |
| <img src="../assets/shop/Coins500.png" width="56" alt=""> | 500 monedas | Producto | 3749136038 | 92533905896161 | 5 |
| <img src="../assets/shop/Coins5000.png" width="56" alt=""> | 5000 monedas | Producto | 3749136041 | 88866466982097 | 15 |
| <img src="../assets/shop/Coins50000.png" width="56" alt=""> | 50.000 monedas | Producto | 3749136052 | 131139118188175 | 49 |
| <img src="../assets/shop/Coins500000.png" width="56" alt=""> | 500.000 monedas | Producto | 3749136059 | 98157877738923 | 149 |
| <img src="../assets/shop/Coins5000000.png" width="56" alt=""> | 5.000.000 monedas | Producto | 3749136066 | 129172050328211 | 449 |
| <img src="../assets/shop/Tickets2.png" width="56" alt=""> | 2 fichas | Producto | 3749136073 | 121475583228488 | 9 |
| <img src="../assets/shop/Tickets10.png" width="56" alt=""> | 10 fichas | Producto | 3749136086 | 121443135719436 | 35 |
| <img src="../assets/shop/Tickets30.png" width="56" alt=""> | 30 fichas | Producto | 3749136096 | 117982730269242 | 89 |
| <img src="../assets/shop/Gems25.png" width="56" alt=""> | 25 gemas | Producto | 3749136105 | 136577891622192 | 19 |
| <img src="../assets/shop/Gems100.png" width="56" alt=""> | 100 gemas | Producto | 3749136112 | 106071065752221 | 59 |
| <img src="../assets/shop/Gems400.png" width="56" alt=""> | 400 gemas | Producto | 3749136128 | 139384556422453 | 179 |

## Mantenimiento

Desde la raíz del repositorio, instala las dependencias locales y genera las imágenes.

```sh
npm install --prefix .bin/shop-art --no-fund --no-audit @fontsource/fredoka@5.3.1 @resvg/resvg-js@2.6.2 opentype.js@1.3.4
node tools/shop-icons.cjs
```

El generador guarda los PNG en `assets/shop` y la vista previa circular en `.bin/ShopPreview.png`. Usa la clave de cada oferta de `src/shared/Config.luau` para identificar su archivo. Para sustituir un icono, abre el pase o producto existente en Creator Hub, comprueba el ID de venta, sube el PNG y actualiza aquí el ID de imagen.

Después de publicar, revisa **Monetización → Tienda → Catálogo de objetos**. Ante un aviso de entrega de compras, consulta el [informe de recibos de Roblox](https://create.roblox.com/docs/production/monetization/developer-products#enable-external-sales) y comprueba el manejo de `ProcessReceipt` en `src/server/Commerce.luau`.
